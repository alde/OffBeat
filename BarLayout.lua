local OffBeat = _G.OffBeat

-- Puts a profile's spells on your action bars (profile.barLayout):
--
--   barLayout = {
--       { slot = 1,  key = "1", spellId = 55090 },   -- action slot, key it's bound to, spell
--       { slot = 7,  key = "G", spellId = 1271967, alt = { 1271974 } }, -- first known ID wins
--       ...
--   }
--
-- A slot can hold a macro that picks between spells two talent builds
-- don't share, so one key works in both:
--
--       { slot = 63, key = "Shift-3", macro = { name = "OB Malev/Cata",
--             spells = { 442726, 152108 } } },
--
-- becomes a per-character macro "#showtooltip / /cast [known:Malevolence]
-- Malevolence; Cataclysm": the first spell you know wins, the last one is
-- the fallback. `cursor = true` casts them at the mouse cursor
-- ([@cursor]), for ground-targeted spells, or `cursor = { ids }` only those
-- (Havoc on your target, Cataclysm at the cursor). A macro with cursor can
-- hold just one spell. `onSelf = true` always casts on you ([@player]),
-- whatever you have targeted: for spells that fail when your target is
-- out of range (Temporal Barrier). `mouseover = true` casts a heal on the friendly unit
-- under the mouse, else your target if it's friendly, else you
-- ([@mouseover,help,nodead][help,nodead][@player]), so pressing it while
-- targeting an enemy still heals. A second spell is cast instead when
-- you target an enemy and the mouse isn't on a friend, so one key heals
-- or deals damage: spells = { 116670, 100780 } becomes "/cast
-- [@mouseover,help,nodead][help,nodead] Vivify; [harm,nodead] Tiger
-- Palm; [@player] Vivify". Add `aoe = true` when the damage spell needs no
-- target (Spinning Crane Kick): it's cast whenever no friend is under the
-- mouse or targeted, "/cast [@mouseover,help,nodead][help,nodead]
-- Enveloping Mist; Spinning Crane Kick". `alt = { ids }` stands in for the
-- heal when you don't know it (Shadow Mend for Flash Heal).
-- `mouseover = "harm"` is for enemies: "/cast [@mouseover,harm,nodead][]
-- Wrecking Throw", the enemy under the mouse, else your target (`alt`
-- works here too). `mouseover = { ids }` casts
-- those only on a friendly mouseover, else the next spell: "/cast
-- [@mouseover,help,nodead,known:Intercept] Intercept; Charge" for
-- spells = { 198304, 100 }, mouseover = { 198304 }. Spell names come
-- from the game, so it works in any client language. /ob bars apply creates the macro, or
-- rewrites it if it exists. Macros you already have are also rewritten
-- after login, a /reload or a spec change when their text is out of date,
-- so a fix reaches you without applying the layout again.
--
-- Raid and Mythic+ layouts: an entry with `content = "raid"` or
-- `"dungeon"` only belongs to that layout (entries without it are in both),
-- so the same slot can hold Vivify in raid and Spinning Crane Kick in a key.
-- Which one applies is the content mode (/ob mode; dungeons and delves are
-- Mythic+; outside instances your talents, when the profile names
-- tell-tale ones). When it changes, OffBeat offers to swap the layout on
-- your bars (see below). Or pick one: /ob bars raid | mythic [apply].
--
-- Slots are Blizzard's: 1-12 main bar, 61-72 bottom left, 49-60 bottom right,
-- 25-36 right, 37-48 left, 145-180 bars 5-7, and the main bar's form pages
-- (Druids: Cat Form 73-84, Prowl 85-96, Bear Form 97-108, Moonkin Form
-- 109-120; formBars puts main bar entries there too). `key` is only shown
-- in the plan.
-- /ob bars shows the plan, /ob bars apply places it (out of combat). What was
-- in those slots is replaced; other slots are left alone. Spells you don't
-- know are skipped.
--
-- Every layout also gets your race's active racial on T (slot 68), unless
-- the profile puts something else there. Gift of the Naaru heals, so it's
-- a mouseover macro like the healers' heals; the rest are plain spells.

local CONTENT_NAMES = { raid = "raid", dungeon = "Mythic+" }

local function KnownExact(spellId)
    local ok, known = pcall(IsPlayerSpell, spellId)
    return ok and known and true or false
end

--- The spellbook's ID for `spellId`: itself, the spell it overrides, or the
--- spellbook spell with the same name. The IDs in a profile come from
--- combat logs, which can be a talent's or hero tree's cast ID rather than
--- the one in the spellbook (Hammer of Wrath, Holy Bulwark).
local function Resolve(spellId)
    if KnownExact(spellId) then return spellId end
    if FindSpellOverrideByID then
        local ok, override = pcall(FindSpellOverrideByID, spellId)
        if ok and override and override ~= spellId and KnownExact(override) then return override end
    end
    local info = C_Spell.GetSpellInfo(spellId)
    if info and info.name then
        local byName = C_Spell.GetSpellInfo(info.name)
        if byName and byName.spellID and KnownExact(byName.spellID) then return byName.spellID end
    end
    return nil
end

--- Last resort: walk the spellbook (what the spellbook window lists) for
--- an active spell with this name. Returns the slot, or nil.
local function BookSlot(spellId)
    if not (C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines) then return nil end
    local info = C_Spell.GetSpellInfo(spellId)
    local name = info and info.name
    if not name then return nil end
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    -- the game's own lookup: finds Holy Bulwark (432459) in the book even
    -- though IsPlayerSpell says no
    if C_SpellBook.FindSpellBookSlotForSpell then
        for _, key in ipairs({ spellId, name }) do
            local okF, slot = pcall(C_SpellBook.FindSpellBookSlotForSpell, key)
            if okF and slot then return slot end
        end
    end
    local ok, found = pcall(function()
        for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
            local li = C_SpellBook.GetSpellBookSkillLineInfo(line)
            if li and not li.offSpecID then
                for slot = li.itemIndexOffset + 1, li.itemIndexOffset + li.numSpellBookItems do
                    local item = C_SpellBook.GetSpellBookItemInfo(slot, bank)
                    if item and item.name == name and not item.isPassive and not item.isOffSpec then
                        return slot
                    end
                end
            end
        end
    end)
    return ok and found or nil
end

local function Known(spellId)
    return Resolve(spellId) ~= nil or BookSlot(spellId) ~= nil
end

--- Put the spell on the cursor, by ID or from its spellbook slot.
local function PickupLayoutSpell(spellId)
    local id = Resolve(spellId)
    if id then C_Spell.PickupSpell(id); return end
    local slot = BookSlot(spellId)
    if slot then
        local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
        C_SpellBook.PickupSpellBookItem(slot, bank)
    end
end

local function SpellName(spellId)
    local info = C_Spell.GetSpellInfo(spellId)
    return info and info.name or ("spell " .. spellId)
end

--- The spells a macro option applies to: all of them for true, the listed
--- ones for a list of IDs, none otherwise.
local function SpellSet(option, spells)
    local set = {}
    for _, id in ipairs(option == true and spells or type(option) == "table" and option or {}) do
        set[id] = true
    end
    return set
end

--- The name a macro has to cast: what a talent turned the spell into
--- (Word of Glory is Eternal Flame for Herald), else its own.
local function CastName(spellId)
    if FindSpellOverrideByID then
        local ok, override = pcall(FindSpellOverrideByID, spellId)
        if ok and override and override ~= spellId then return SpellName(override) end
    end
    return SpellName(spellId)
end

--- A mouseover macro's spell: its first, or the first of `alt` you know
--- instead (Oracle's Shadow Mend in place of Flash Heal, Shattering Throw
--- in place of Wrecking Throw).
local function MacroSpell(m)
    if not Known(m.spells[1]) then
        for _, id in ipairs(m.alt or {}) do
            if Known(id) then return id end
        end
    end
    return m.spells[1]
end

-- mouseover = true: a heal on a friend under the mouse, else a friendly
-- target, else you; a second spell is the damage for an enemy target
-- (aoe: whenever no friend is picked).
local function HealMacroBody(m)
    local heal = CastName(MacroSpell(m))
    local friend = "#showtooltip\n/cast [@mouseover,help,nodead][help,nodead] "
    if m.spells[2] and m.aoe then
        return friend .. heal .. "; " .. CastName(m.spells[2])
    elseif m.spells[2] then
        return friend .. heal .. "; [harm,nodead] " .. CastName(m.spells[2]) .. "; [@player] " .. heal
    end
    return "#showtooltip\n/cast [@mouseover,help,nodead][help,nodead][@player] " .. heal
end

-- mouseover = "harm": on an enemy under the mouse, else your target.
local function HarmMacroBody(m)
    return "#showtooltip\n/cast [@mouseover,harm,nodead][] " .. CastName(MacroSpell(m))
end

-- The first spell you know wins; per-spell cursor, friendly mouseover and
-- self conditions.
local function KnownChainBody(m)
    local atCursor = SpellSet(m.cursor, m.spells)
    local onMouseover = SpellSet(m.mouseover, m.spells)
    local parts = {}
    for i, id in ipairs(m.spells) do
        local name = CastName(id)
        local cond = {}
        if atCursor[id] then cond[#cond + 1] = "@cursor" end
        if onMouseover[id] then cond[#cond + 1] = "@mouseover,help,nodead" end
        if m.onSelf then cond[#cond + 1] = "@player" end
        if i < #m.spells then cond[#cond + 1] = "known:" .. name end
        parts[#parts + 1] = (#cond > 0 and ("[" .. table.concat(cond, ",") .. "] ") or "") .. name
    end
    return "#showtooltip\n/cast " .. table.concat(parts, "; ")
end

local function MacroBody(m)
    if m.mouseover == true then return HealMacroBody(m) end
    if m.mouseover == "harm" then return HarmMacroBody(m) end
    return KnownChainBody(m)
end
OffBeat.BarLayoutMacroBody = MacroBody

-- Create or update the macro; returns true once it's on the cursor.
local function PickupLayoutMacro(m)
    local body = MacroBody(m)
    local index = GetMacroIndexByName(m.name)
    if index and index > 0 then
        EditMacro(index, m.name, nil, body)
    else
        local ok, newIndex = pcall(CreateMacro, m.name, "INV_MISC_QUESTIONMARK", body, true)
        if not ok or not newIndex then return false end
        index = newIndex
    end
    PickupMacro(index)
    return GetCursorInfo() == "macro"
end

local function MacroLabel(m)
    if m.mouseover == true and m.spells[2] then
        return "macro: " .. SpellName(m.spells[1]) .. " on mouseover, " .. SpellName(m.spells[2])
            .. (m.aoe and " otherwise" or " on an enemy target")
    end
    if m.mouseover == "harm" then
        return "macro: " .. SpellName(MacroSpell(m)) .. " on an enemy mouseover, else your target"
    end
    local names = {}
    for _, id in ipairs(m.spells) do names[#names + 1] = SpellName(id) end
    return "macro: " .. table.concat(names, " / ") .. (m.cursor == true and " at cursor" or "")
        .. (m.mouseover == true and " on mouseover" or "") .. (m.onSelf and " on you" or "")
end

-- A known spell for a macro entry: shown with its icon, skipped when you
-- know none of its spells (a heal macro you aren't talented for).
local function MacroKnown(m)
    for _, id in ipairs(m.spells) do if Known(id) then return true end end
    for _, id in ipairs(m.alt or {}) do if Known(id) then return true end end
    return false
end

--- Does this layout have separate raid / Mythic+ entries?
function OffBeat:BarLayoutHasContent(layout)
    layout = layout or (self.activeProfile and self.activeProfile.barLayout)
    for _, e in ipairs(layout or {}) do if e.content then return true end end
    return false
end

--- Which layout applies: "raid" / "dungeon" from the argument or the content
--- mode, nil when the layout has no content entries. Second return is true
--- when it's ambiguous (content entries, auto mode, outside instances).
function OffBeat:BarLayoutContent(arg)
    if not self:BarLayoutHasContent() then return nil, false end
    if arg == "raid" then return "raid", false end
    if arg == "mythic" or arg == "dungeon" or arg == "m+" then return "dungeon", false end
    local now = self:ContentMode()
    return now, now == nil
end

local RACIAL_SLOT, RACIAL_KEY = 68, "T"
local RACIAL_HEAL = { name = "OB Naaru", spells = { 121093 }, mouseover = true }  -- Gift of the Naaru
-- One ID per racial: Known matches the spellbook by name, so the class
-- variants (eight Gifts of the Naaru, six Arcane Torrents) resolve from
-- any of them. A race with two actives lists the one for T first.
local RACIALS = {
    26297,  -- Berserking (Troll)
    20572,  -- Blood Fury (Orc)
    28730,  -- Arcane Torrent (Blood Elf)
    20549,  -- War Stomp (Tauren)
    7744,   -- Will of the Forsaken (Undead)
    20594,  -- Stoneform (Dwarf)
    20589,  -- Escape Artist (Gnome)
    59752,  -- Will to Survive (Human)
    58984,  -- Shadowmeld (Night Elf)
    68992,  -- Darkflight (Worgen)
    69041,  -- Rocket Barrage (Goblin)
    69070,  -- Rocket Jump (Goblin)
    107079, -- Quaking Palm (Pandaren)
    256948, -- Spatial Rift (Void Elf)
    255647, -- Light's Judgment (Lightforged Draenei)
    265221, -- Fireblood (Dark Iron Dwarf)
    274738, -- Ancestral Call (Mag'har Orc)
    312411, -- Bag of Tricks (Vulpera)
    312924, -- Hyper Organic Light Originator (Mechagnome)
    287712, -- Haymaker (Kul Tiran)
    260364, -- Arcane Pulse (Nightborne)
    255654, -- Bull Rush (Highmountain Tauren)
    291944, -- Regeneratin' (Zandalari Troll)
    368970, -- Tail Swipe (Dracthyr)
    357214, -- Wing Buffet (Dracthyr)
    436344, -- Azerite Surge (Earthen)
}

--- Your racial for T, or nil when the layout uses the slot or you know
--- none of them.
local function RacialEntry(layout)
    for _, e in ipairs(layout) do
        if e.slot == RACIAL_SLOT then return nil end
    end
    if MacroKnown(RACIAL_HEAL) then
        return { slot = RACIAL_SLOT, key = RACIAL_KEY, macro = RACIAL_HEAL, note = "Gift of the Naaru (mouseover): racial" }
    end
    for _, id in ipairs(RACIALS) do
        if Known(id) then
            return { slot = RACIAL_SLOT, key = RACIAL_KEY, spellId = id, note = SpellName(id) .. ": racial" }
        end
    end
    return nil
end

-- A profile's formBars ({ "bear" }, { "cat", "prowl" }) put its main bar
-- entries on those form pages too, so a key casts the same spell in caster
-- form and in the form. Other bars don't page and are left as they are.
local MAIN_BAR_LAST = 12

--- The slots an entry goes in: its own, and the same button on each of the
--- profile's form pages when it's on the main bar.
local function EntrySlots(e)
    local slots = { e.slot }
    local forms = OffBeat.activeProfile and OffBeat.activeProfile.formBars
    if forms and e.slot <= MAIN_BAR_LAST then
        for _, form in ipairs(forms) do slots[#slots + 1] = e.slot + OffBeat.FORM_PAGES[form] end
    end
    return slots
end

--- Put what pickup() puts on the cursor in each of the entry's slots;
--- false when pickup() can't.
local function PlaceOnSlots(e, pickup)
    for _, slot in ipairs(EntrySlots(e)) do
        ClearCursor()
        if not pickup() then
            ClearCursor()
            return false
        end
        PlaceAction(slot)
        ClearCursor() -- drops whatever was in the slot before
    end
    return true
end

local function Entries(layout, content)
    local out = {}
    for _, e in ipairs(layout) do
        if not e.content or e.content == content then out[#out + 1] = e end
    end
    out[#out + 1] = RacialEntry(layout)
    return out
end

-- Every macro the layout can place, raid and Mythic+ alike, plus the racial.
local function LayoutMacros(layout)
    local out = {}
    for _, e in ipairs(layout) do
        if e.macro then out[#out + 1] = e.macro end
    end
    local racial = RacialEntry(layout)
    if racial and racial.macro then out[#out + 1] = racial.macro end
    return out
end

-- Rewrite one existing macro whose text is stale. Returns true if it did.
local function RefreshMacro(m)
    local index = GetMacroIndexByName(m.name)
    if not index or index == 0 or not MacroKnown(m) then return false end
    local body = MacroBody(m)
    if GetMacroBody(index) == body then return false end
    EditMacro(index, m.name, nil, body)
    return true
end

--- Bring the OB macros you already have up to date with this version of
--- the layout (a fix to a macro's text reaches you without /ob bars
--- apply). Never creates a macro or touches your bars. Returns the names
--- it rewrote, or nil in combat, when macros can't be edited.
function OffBeat:RefreshLayoutMacros()
    if InCombatLockdown() then return nil end
    local layout = self.activeProfile and self.activeProfile.barLayout
    local updated = {}
    for _, m in ipairs(layout and LayoutMacros(layout) or {}) do
        if RefreshMacro(m) then updated[#updated + 1] = m.name end
    end
    if #updated > 0 then
        self:Print("Updated your macros to this version: " .. table.concat(updated, ", ") .. ".")
    end
    return updated
end

--- The plan as rows for the settings window:
--- { key, spellId (icon), text, known } in layout order.
function OffBeat:GetBarLayoutPlan(content)
    local layout = self.activeProfile and self.activeProfile.barLayout
    if not layout then return nil end
    local rows = {}
    for _, e in ipairs(Entries(layout, content)) do
        if e.macro then
            rows[#rows + 1] = { key = e.key or ("slot " .. e.slot), spellId = e.macro.spells[1],
                text = e.note or MacroLabel(e.macro), known = MacroKnown(e.macro), macro = MacroLabel(e.macro) }
        else
            local id = e.spellId
            if not Known(id) and e.alt then
                for _, a in ipairs(e.alt) do if Known(a) then id = a; break end end
            end
            rows[#rows + 1] = { key = e.key or ("slot " .. e.slot), spellId = id,
                text = e.note or SpellName(id), known = Known(id) }
        end
    end
    return rows
end

local function SpecSettings()
    local profile = OffBeat.activeProfile
    if not profile then return nil end
    local specs = OffBeat.db.profile.specSettings
    specs[profile.meta.specId] = specs[profile.meta.specId] or {}
    return specs[profile.meta.specId]
end

--- /ob bars [raid|mythic] [apply]
function OffBeat:ShowBarLayout(apply, contentArg)
    local layout = self.activeProfile and self.activeProfile.barLayout
    if not layout then
        self:Print("No bar layout for this spec.")
        return
    end
    local content, ambiguous = self:BarLayoutContent(contentArg)
    if ambiguous then
        self:Print("This spec has a raid and a Mythic+ layout. Pick one: /ob bars raid | mythic"
            .. (apply and " apply" or "") .. " (or set /ob mode).")
        return
    end
    if apply and InCombatLockdown() then
        self:Print("Can't change action bars in combat.")
        return
    end

    local label = content and (" (" .. CONTENT_NAMES[content] .. ")") or ""
    if not apply then self:Print("Bar layout for " .. self.activeProfile.meta.name .. label .. " (key: spell):") end
    local placed, skipped = 0, {}
    for _, e in ipairs(Entries(layout, content)) do
      if e.macro then
        if not MacroKnown(e.macro) then
            skipped[#skipped + 1] = SpellName(e.macro.spells[1])
            if not apply then self:Print(string.format("  %-8s %s |cff888888(not known, skipped)|r",
                e.key or ("slot " .. e.slot), SpellName(e.macro.spells[1]))) end
        elseif apply then
            if PlaceOnSlots(e, function() return PickupLayoutMacro(e.macro) end) then
                placed = placed + 1
            else
                skipped[#skipped + 1] = e.macro.name .. " (no free macro slot)"
            end
        else
            self:Print(string.format("  |cffffd100%-10s|r %s", e.key or ("slot " .. e.slot),
                e.note and (e.note .. " |cff888888(" .. MacroLabel(e.macro) .. ")|r") or MacroLabel(e.macro)))
        end
      else
        local id = e.spellId
        if not Known(id) and e.alt then
            for _, a in ipairs(e.alt) do if Known(a) then id = a; break end end
        end
        local name = SpellName(id)
        if not Known(id) then
            skipped[#skipped + 1] = name
            if not apply then self:Print(string.format("  %-8s %s |cff888888(not known, skipped)|r", e.key or ("slot " .. e.slot), name)) end
        elseif apply then
            local function pickup() PickupLayoutSpell(id); return GetCursorInfo() == "spell" end
            if PlaceOnSlots(e, pickup) then
                placed = placed + 1
            else
                skipped[#skipped + 1] = name
            end
        else
            self:Print(string.format("  |cffffd100%-10s|r %s", e.key or ("slot " .. e.slot), e.note or name))
        end
      end
    end

    if apply then
        local ss = SpecSettings()
        if ss and content then ss.barLayoutContent = content end
        local bound = self:ShowStanceKeys(true)
        self:Print(string.format("Placed %d spells on your bars%s.%s%s", placed, label,
            bound > 0 and (" Bound " .. bound .. " stance bar keys.") or "",
            #skipped > 0 and (" Skipped: " .. table.concat(skipped, ", ") .. ".") or ""))
    else
        local forms = self.activeProfile.formBars
        if forms then self:Print("  Main bar keys also go on your " .. table.concat(forms, " / ") .. " form bar.") end
        self:ShowStanceKeys(false)
        self:Print("Type |cffffd100/ob bars " .. (contentArg and (contentArg .. " ") or "") .. "apply|r to put these on "
            .. "your bars (replaces what's in those slots).")
    end
end

-- Stance bar keys. The game fills the stance bar with the forms you know
-- (Druid: Bear, Cat, Travel, then Moonkin), so a profile binds keys to its
-- buttons rather than placing the forms: stanceKeys = { "Meta-1", ... }
-- puts the first key on stance button 1 and so on, on /ob bars apply.
local function StanceButtonName(i)
    local ok, _, _, _, spellId = pcall(GetShapeshiftFormInfo, i)
    return ok and spellId and SpellName(spellId) or ("stance button " .. i)
end

--- List the profile's stance keys, or bind them (apply); returns how many.
function OffBeat:ShowStanceKeys(apply)
    local keys = self.activeProfile and self.activeProfile.stanceKeys
    if not keys then return 0 end
    for i, key in ipairs(keys) do
        if apply then
            SetBinding(key:upper(), "SHAPESHIFTBUTTON" .. i)
        else
            self:Print(string.format("  |cffffd100%-10s|r %s (stance bar button %d)", key, StanceButtonName(i), i))
        end
    end
    if apply then SaveBindings(GetCurrentBindingSet()) end
    return #keys
end

-- Action bars by their Edit Mode number, as slot ranges. Bar 1 includes
-- its form pages (Druid forms, Stealth), since its keys press those in a
-- form; its second page (13-24) is left alone.
local MAX_BAR = 8
local BAR_SLOTS = {
    [1] = { { 1, 12 }, { 73, 120 } },
    [2] = { { 61, 72 } },
    [3] = { { 49, 60 } },
    [4] = { { 25, 36 } },
    [5] = { { 37, 48 } },
    [6] = { { 145, 156 } },
    [7] = { { 157, 168 } },
    [8] = { { 169, 180 } },
}

--- "1-3", "2" or "1,3" -> set of bar numbers, or nil when it isn't one.
local function ParseBars(arg)
    if not arg then return nil end
    local bars = {}
    for part in arg:gmatch("[^,]+") do
        local from, to = part:match("^%s*(%d+)%s*%-%s*(%d+)%s*$")
        from = tonumber(from or part:match("^%s*(%d+)%s*$"))
        to = tonumber(to) or from
        if not from or from < 1 or to > MAX_BAR or from > to then return nil end
        for bar = from, to do bars[bar] = true end
    end
    return next(bars) and bars or nil
end

--- Empty every slot of the given bars; returns how many held something.
local function ClearBarSlots(bars)
    local cleared = 0
    for bar in pairs(bars) do
        for _, range in ipairs(BAR_SLOTS[bar]) do
            for slot = range[1], range[2] do
                if HasAction(slot) then
                    PickupAction(slot)
                    ClearCursor()
                    cleared = cleared + 1
                end
            end
        end
    end
    return cleared
end

--- /ob bars clear <bars>: empty whole action bars, e.g. before /ob bars apply.
function OffBeat:ClearBars(arg)
    local bars = ParseBars(arg)
    if not bars then
        self:Print("Which bars? /ob bars clear 1-3 (or 2, or 1,3; bars 1-" .. MAX_BAR .. ").")
        return
    end
    if InCombatLockdown() then
        self:Print("Can't change action bars in combat.")
        return
    end
    ClearCursor()
    self:Print(string.format("Cleared %d buttons from bars %s.", ClearBarSlots(bars), arg))
end

-- Offer the layout when the one on your bars doesn't match the content:
-- entering a raid, a key or a delve, /ob mode, or swapping talent loadouts
-- outside instances (profiles with contentTalents: Mistweaver's Yu'lon raid
-- build vs Chi-Ji M+ build). "Put your Mythic+ bar layout on your bars?";
-- "Not now" holds until the content changes again. Nothing is asked when
-- the content can't be told (auto mode, outside instances, no tell-tale
-- talents). Your bars are per specialization, so a spec switch only matters
-- for what that spec's bars hold. Waits for the end of combat. Off with the
-- per-spec toggle on Keys & Bars.

local declined   -- content the offer was turned down for, this session
local pending    -- an offer waiting for combat to end

-- Our own little dialog, not Blizzard's StaticPopup: an addon touching
-- StaticPopupDialogs taints the shared popup code, and Blizzard UI that uses
-- it later (the guild rank screen calling IsUserOAuthed) gets blocked with
-- the blame on OffBeat.
local dialog
local function GetDialog()
    if dialog then return dialog end
    local f = CreateFrame("Frame", "OffBeatBarSwapDialog", UIParent, "BackdropTemplate")
    f:SetSize(340, 96)
    f:SetPoint("TOP", UIParent, "TOP", 0, -160)
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetBackdrop(OffBeat.FLAT_BACKDROP or {
        bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    f:SetBackdropColor(0.04, 0.05, 0.07, 0.95)
    f:SetBackdropBorderColor(0.35, 0.70, 1.0, 0.6)
    f.text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.text:SetPoint("TOP", 0, -14)
    f.text:SetWidth(310)
    local function button(label, x, onClick)
        local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        b:SetSize(110, 22)
        b:SetPoint("BOTTOM", x, 12)
        b:SetText(label)
        b:SetScript("OnClick", function() f:Hide(); onClick(f.content) end)
        return b
    end
    button(YES or "Yes", -60, function(content)
        OffBeat:ShowBarLayout(true, content == "dungeon" and "mythic" or "raid")
    end)
    button("Not now", 60, function(content) declined = content end)
    f:Hide()
    dialog = f
    return f
end

local function ShowOffer(content)
    local f = GetDialog()
    f.content = content
    f.text:SetText("OffBeat: put your " .. CONTENT_NAMES[content] .. " bar layout on your bars?\n"
        .. "|cff999999Replaces only the layout's slots.|r")
    f:Show()
end

local function HideOffer() if dialog then dialog:Hide() end end

function OffBeat:CheckBarSwap()
    if not (self.db and self.activeProfile and self:BarLayoutHasContent()) then return end
    local ss = SpecSettings()
    if ss.barSwapOffer == false then return end
    local content = self:ContentMode()
    if not content then return end
    if ss.barLayoutContent == content then declined = nil; HideOffer(); return end
    if declined == content then return end
    if InCombatLockdown() then pending = true; return end
    pending = nil
    ShowOffer(content)
end

local watcher = CreateFrame("Frame")
watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
watcher:RegisterEvent("ZONE_CHANGED_NEW_AREA")
watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
watcher:RegisterEvent("PLAYER_REGEN_DISABLED")
watcher:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
watcher:SetScript("OnEvent", function(_, event, unit)
    if event == "PLAYER_REGEN_DISABLED" then
        -- can't change bars in combat: put the question away, ask after
        if dialog and dialog:IsShown() then HideOffer(); pending = true end
        return
    end
    if event == "PLAYER_REGEN_ENABLED" and not pending then return end
    if event == "PLAYER_SPECIALIZATION_CHANGED" and unit ~= "player" then return end
    -- give the profile a moment to load after a spec change or a loading screen
    C_Timer.After(2, function() OffBeat:CheckBarSwap() end)
end)
-- /ob mode, or a loadout swap that changes the build (OffBeat.lua). Its own
-- listener: AceEvent keeps one handler per object and message, so another
-- file registering the same message on OffBeat would replace this one.
local listener = LibStub("AceEvent-3.0"):Embed({})
listener:RegisterMessage("OFFBEAT_CONTENT_MODE_CHANGED", function() OffBeat:CheckBarSwap() end)

-- Stale OB macros are rewritten after login, a /reload or a spec change
-- (once the profile has loaded), or after combat if those came mid-fight.
local macroWatcher = CreateFrame("Frame")
local macroRefreshPending = false
macroWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
macroWatcher:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
macroWatcher:RegisterEvent("PLAYER_REGEN_ENABLED")
macroWatcher:SetScript("OnEvent", function(_, event, unit)
    if event == "PLAYER_REGEN_ENABLED" and not macroRefreshPending then return end
    if event == "PLAYER_SPECIALIZATION_CHANGED" and unit ~= "player" then return end
    C_Timer.After(2, function()
        macroRefreshPending = OffBeat:RefreshLayoutMacros() == nil
    end)
end)
