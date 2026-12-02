local OffBeat = _G.OffBeat
local PI = OffBeat:NewModule("PowerInfusion", "AceEvent-3.0")

-- Power Infusion target, picked between pulls (profile.powerInfusion):
--
--   powerInfusion = { spellId = 10060, macro = "OB PI" }
--
-- After every pull (in a raid, boss pulls only: trash damage says nothing
-- about who to buff on the boss) and on a ready check, OffBeat reads
-- Blizzard's damage meter (C_DamageMeter: other players' numbers are only
-- readable out of combat), weighs each DPS by how often top priests Power
-- Infusion that spec when it's in the group (SPEC_WEIGHTS below, from the
-- logs), and rewrites the macro to
--
--   /cast [@mouseover,help,nodead][@Name,help,nodead][] Power Infusion
--
-- so mouseover still overrides it. Macros can't change in combat, so the
-- pick holds for the whole pull. /ob pi shows the pick, /ob pi <name>
-- locks one (an assignment), /ob pi auto goes back to picking.

-- How often top priests Power Infuse a spec when one is in the group: PIs
-- on that spec per PI cast with it present, from the top 40 heroic
-- Discipline and Holy parses per Venomous Abyss boss (raid) and the top 40
-- timed runs per Season 2 dungeon (dungeon; Warcraft Logs, Nov 2026), and
-- what that player presses with it (cast within 4s of receiving it, raid).
-- Specs not listed (or seen too rarely) get DEFAULT_WEIGHT (about the
-- middle of the table). A candidate's
-- score is their share of the top damage times the square root of the
-- weight, so a spec picked 10x as often counts ~3x, not enough to beat a
-- player doing twice the damage.
--
-- 3,647 raid and 15,592 M+ Power Infusions; about half of them (53% raid,
-- 50% M+) go on the priest themselves, which this leaves to you. Shadow
-- has its own and Augmentation buffs others, so both are almost never
-- picked. M+ rates are higher (three DPS to choose from); where a spec is
-- too rare in the runs, its raid rate x DUNGEON_SCALE (the typical ratio)
-- stands in. withName: the cooldown that player presses with it most.
local DEFAULT_WEIGHT = { raid = 0.06, dungeon = 0.25 }
local DUNGEON_SCALE = 4.5
local SPEC_WEIGHTS = {
    [62]   = { raid = 0.091, dungeon = 0.267, withName = "Arcane Surge / Touch of the Magi" }, -- Arcane Mage (50% / 50%)
    [63]   = { withName = "Combustion" },                                -- Fire Mage (too rare in the logs)
    [64]   = { raid = 0.048 },                                           -- Frost Mage
    [70]   = { raid = 0.096, dungeon = 0.465, withName = "Avenging Wrath" },  -- Retribution (62%)
    [71]   = { raid = 0.028, dungeon = 0.079, withName = "Avatar" },          -- Arms (58%)
    [72]   = { raid = 0.021, dungeon = 0.154 },                               -- Fury
    [102]  = { raid = 0.097, dungeon = 0.589, withName = "Incarnation" },     -- Balance (42%)
    [103]  = { raid = 0.042, dungeon = 0.084, withName = "Berserk" },         -- Feral (86%)
    [251]  = { raid = 0.025, dungeon = 0.183, withName = "Empower Rune Weapon / Pillar of Frost" }, -- Frost DK
    [252]  = { raid = 0.032, dungeon = 0.463, withName = "Dark Transformation" }, -- Unholy
    [253]  = { raid = 0.043, dungeon = 0.113, withName = "Bestial Wrath" },   -- Beast Mastery (56%)
    [254]  = { raid = 0.238, withName = "Trueshot" },                         -- Marksmanship (83%)
    [255]  = { raid = 0.019 },                                                -- Survival
    [258]  = { raid = 0.001, dungeon = 0.001 },                               -- Shadow (has its own)
    [259]  = { raid = 0.098, dungeon = 0.406, withName = "Deathmark" },       -- Assassination (51%)
    [260]  = { raid = 0.005 },                                                -- Outlaw (0 of 100)
    [261]  = { raid = 0.103, dungeon = 0.090, withName = "Shadow Dance" },    -- Subtlety (70%)
    [262]  = { raid = 0.110, dungeon = 0.693, withName = "Ascendance" },      -- Elemental (54%)
    [263]  = { raid = 0.167, dungeon = 0.889, withName = "Doom Winds / Ascendance" }, -- Enhancement (78%)
    [265]  = { raid = 0.130, dungeon = 1.000, withName = "Summon Darkglare" }, -- Affliction (67%)
    [266]  = { raid = 0.116, dungeon = 0.675, withName = "Summon Demonic Tyrant" }, -- Demonology (55%)
    [267]  = { raid = 0.007 },                                                -- Destruction
    [269]  = { raid = 0.068, dungeon = 0.138, withName = "Zenith" },          -- Windwalker (45%)
    [577]  = { raid = 0.025, dungeon = 0.163, withName = "Eye Beam" },        -- Havoc (64%)
    [1467] = { raid = 0.106, dungeon = 0.440, withName = "Dragonrage" },      -- Devastation (63%)
    [1473] = { raid = 0.006, dungeon = 0.038 },                               -- Augmentation
    [1480] = { raid = 0.023, dungeon = 0.141 },                               -- Devourer
}

local IsSecret = function(v) return OffBeat.Conditions.IsSecret(v) end

local state = {
    pick = nil,      -- { name, specId, why }
    locked = nil,    -- name set with /ob pi <name>
    dps = {},        -- name -> recent damage per second (smoothed over pulls)
    specs = {},      -- name -> specId (from the meter's spec icon)
}
PI.state = state

local bossPull = false   -- this combat had an ENCOUNTER_START

-- Spec icon (what the meter gives) -> specId, built once.
local iconToSpec
local function SpecFromIcon(icon)
    if not iconToSpec then
        iconToSpec = {}
        local nClasses = GetNumClasses and GetNumClasses() or 13
        for classIndex = 1, nClasses do
            local _, _, classID = GetClassInfo(classIndex)
            if classID then
                local n = GetNumSpecializationsForClassID and GetNumSpecializationsForClassID(classID) or 0
                for i = 1, n do
                    local specId, _, _, specIcon, role = GetSpecializationInfoForClassID(classID, i)
                    if specId and specIcon then iconToSpec[specIcon] = { id = specId, role = role } end
                end
            end
        end
    end
    return iconToSpec[icon]
end

-- 12.1.7 made the meter's spec icon secret even out of combat. Then the
-- group role says whether they're DPS, and the inspect cache (0 when
-- nobody has inspected them) or the last spec seen gives the spec.
local function SourceSpec(src)
    local icon = src.specIconID
    if not IsSecret(icon) then return SpecFromIcon(icon) end
    local ok, role = pcall(UnitGroupRolesAssigned, src.name)
    if not ok or IsSecret(role) or role ~= "DAMAGER" then return nil end
    local okSpec, specId = pcall(GetInspectSpecialization, src.name)
    local known = okSpec and not IsSecret(specId) and type(specId) == "number" and specId > 0
    return { id = known and specId or state.specs[src.name], role = role }
end

local function SpecName(specId)
    if not specId or not GetSpecializationInfoByID then return nil end
    local _, name, _, _, _, classFile = GetSpecializationInfoByID(specId)
    local className = classFile and LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[classFile]
    if name and className then return name .. " " .. className end
    return name
end

local function InGroupByName(name)
    if not name or name == "" then return false end
    local ok, inGroup = pcall(function() return UnitInRaid(name) or UnitInParty(name) end)
    return ok and inGroup and true or false
end

--- Read the last pull from the damage meter into state.dps / state.specs.
--- Out of combat only; anything secret is skipped.
local function ReadMeter()
    if not (C_DamageMeter and C_DamageMeter.GetCombatSessionFromType and Enum and Enum.DamageMeterSessionType) then
        return false
    end
    if InCombatLockdown() then return false end
    local ok, session = pcall(C_DamageMeter.GetCombatSessionFromType,
        Enum.DamageMeterSessionType.Current, Enum.DamageMeterType.DamageDone)
    if not ok or type(session) ~= "table" or IsSecret(session.combatSources) then return false end
    local dur = session.durationSeconds
    if IsSecret(dur) or type(dur) ~= "number" or dur < 10 then return false end -- skip tiny pulls
    local read = false
    for _, src in ipairs(session.combatSources or {}) do
        local name, total, isMe = src.name, src.totalAmount, src.isLocalPlayer
        if not isMe and type(name) == "string" and not IsSecret(name)
            and type(total) == "number" and not IsSecret(total) then
            local spec = SourceSpec(src)
            if spec and spec.role == "DAMAGER" then
                local dps = total / dur
                local prev = state.dps[name]
                -- smooth over pulls: the last pull counts most
                state.dps[name] = prev and (prev * 0.4 + dps * 0.6) or dps
                state.specs[name] = spec.id
                read = true
            end
        end
    end
    return read
end

-- Raid or M+ weights: the content mode (/ob mode), else a raid group means
-- raid, a party means M+.
local function Content()
    local mode = OffBeat.ContentMode and OffBeat:ContentMode()
    if mode == "raid" or mode == "dungeon" then return mode end
    return IsInRaid() and "raid" or "dungeon"
end

local function Weight(specId)
    local content = Content()
    local w = specId and SPEC_WEIGHTS[specId]
    local v = w and w[content]
    if not v and w and content == "dungeon" and w.raid then v = math.min(1, w.raid * DUNGEON_SCALE) end
    return v or DEFAULT_WEIGHT[content]
end

--- The best target right now: { name, specId, why } or nil.
function PI:Choose()
    if state.locked then
        if InGroupByName(state.locked) then
            return { name = state.locked, specId = state.specs[state.locked], why = "locked with /ob pi" }
        end
    end
    local best, bestScore, maxDps = nil, 0, 0
    for name, dps in pairs(state.dps) do
        if InGroupByName(name) and dps > maxDps then maxDps = dps end
    end
    if maxDps <= 0 then return nil end
    local ranked = {}
    for name, dps in pairs(state.dps) do
        if InGroupByName(name) then
            ranked[#ranked + 1] = { name = name, dps = dps, score = (dps / maxDps) * math.sqrt(Weight(state.specs[name])) }
        end
    end
    table.sort(ranked, function(a, b) return a.dps > b.dps end)
    for i, r in ipairs(ranked) do r.place = i end
    table.sort(ranked, function(a, b) return a.score > b.score end)
    best = ranked[1]
    if not best then return nil end
    -- don't flip between two close candidates pull after pull
    local cur = state.pick and state.pick.name
    if cur and cur ~= best.name then
        for _, r in ipairs(ranked) do
            if r.name == cur and r.score >= best.score * 0.85 then best = r; break end
        end
    end
    bestScore = best.score
    local w = SPEC_WEIGHTS[state.specs[best.name]]
    local why = string.format("#%d in damage", best.place)
    if w and w.withName then why = why .. "; with " .. w.withName end
    PI.ranked = ranked
    return { name = best.name, specId = state.specs[best.name], why = why, score = bestScore }
end

local function MacroBody(spellName, name)
    if name then
        return "#showtooltip\n/cast [@mouseover,help,nodead][@" .. name .. ",help,nodead][] " .. spellName
    end
    return "#showtooltip\n/cast [@mouseover,help,nodead][] " .. spellName
end

local function WriteMacro(name)
    local cfg = OffBeat.activeProfile and OffBeat.activeProfile.powerInfusion
    if not cfg or InCombatLockdown() then return false end
    local spellName = C_Spell.GetSpellName(cfg.spellId or 10060)
    if not spellName then return false end
    local macroName = cfg.macro or "OB PI"
    local body = MacroBody(spellName, name)
    local index = GetMacroIndexByName(macroName)
    if index and index > 0 then
        local _, _, oldBody = GetMacroInfo(index)
        if oldBody ~= body then EditMacro(index, macroName, nil, body) end
    else
        local ok = pcall(CreateMacro, macroName, "INV_MISC_QUESTIONMARK", body, true)
        if not ok then return false end
    end
    return true
end

function PI:Update(reason)
    if not OffBeat:GetSpecOr("piAuto") then return end
    if InCombatLockdown() then self.pending = true; return end
    if not IsInGroup() then return end
    if reason == "pull" then ReadMeter() end
    local pick = self:Choose()
    if not pick then return end
    local changed = not state.pick or state.pick.name ~= pick.name
    if WriteMacro(pick.name) then
        state.pick = pick
        if changed then
            OffBeat:Print(string.format("Power Infusion: %s (%s, %s)", pick.name,
                SpecName(pick.specId) or "?", pick.why))
        end
    end
end

function PI:OnEnable()
    self:RegisterEvent("ENCOUNTER_START", function() bossPull = true end)
    self:RegisterEvent("PLAYER_REGEN_ENABLED", function()
        local boss = bossPull
        bossPull = false
        if not boss and OffBeat:InRaidInstance() then return end -- raid trash
        -- the meter settles a moment after combat drops
        C_Timer.After(1.5, function() PI:Update("pull") end)
    end)
    self:RegisterEvent("READY_CHECK", function() PI:Update("ready") end)
    self:RegisterEvent("GROUP_ROSTER_UPDATE", function()
        if PI.pending or (state.pick and not InGroupByName(state.pick.name)) then
            PI.pending = nil
            if state.pick and not InGroupByName(state.pick.name) then state.pick = nil end
            PI:Update("roster")
        end
    end)
end

function PI:OnDisable()
    self:UnregisterAllEvents()
end

--- /ob pi [name | auto]
function OffBeat:PowerInfusionCommand(arg)
    local cfg = self.activeProfile and self.activeProfile.powerInfusion
    if not cfg then self:Print("Power Infusion picking is for Discipline and Holy Priests.") return end
    if arg and arg ~= "" then
        if arg:lower() == "auto" then
            state.locked = nil
            self:Print("Power Infusion: picking by damage again.")
        else
            state.locked = arg
            self:Print("Power Infusion locked on " .. arg .. " (/ob pi auto to undo).")
        end
        PI:Update("command")
        if InCombatLockdown() then self:Print("In combat: the macro changes when combat ends.") end
        return
    end
    if state.pick then
        self:Print(string.format("Power Infusion: %s (%s, %s)", state.pick.name,
            SpecName(state.pick.specId) or "?", state.pick.why))
    else
        self:Print("Power Infusion: no pick yet (needs a group and one pull on the damage meter).")
    end
    for i = 1, math.min(3, PI.ranked and #PI.ranked or 0) do
        local r = PI.ranked[i]
        self:Print(string.format("  %d. %s (%s): #%d in damage, weight %.2f", i, r.name,
            SpecName(state.specs[r.name]) or "?", r.place, Weight(state.specs[r.name])))
    end
end
