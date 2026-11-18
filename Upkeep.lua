local OffBeat = _G.OffBeat
local Upkeep = OffBeat:NewModule("Upkeep", "AceEvent-3.0")

-- A nag when a buff you should keep up drops (profile.upkeep):
--
--   upkeep = { { aura = 192081, name = "Ironfur", tanking = true } }
--
-- 12.1 hides your buffs in combat, so the buff counts as up when the game
-- shows it on you, else by its castAuras model (worked out from your
-- casts); the profile needs one for the aura. Once it has been down for a
-- moment, "Ironfur down: E" flashes (with your key for it) and a sound
-- plays, then again every few seconds until it's back. `tanking` keeps it
-- quiet unless you're tanking something, so an off-tank isn't nagged; when
-- the game won't say, it nags. It only nags in a raid or a running
-- Mythic+ key: questing, dummies and normal dungeons stay quiet.

local TICK = 0.25
local AFTER = 1          -- seconds down before the first nag
local REPEAT = 3         -- seconds between nags while it stays down
local TANKING = 2        -- UnitThreatSituation: 2 = tanking (insecurely), 3 = securely

local ticker
local downSince, lastNag = {}, {}

--- Up (true), down (false), or nil when it can't be told.
local function BuffUp(aura)
    local auras = OffBeat:GetModule("Auras", true)
    if auras and auras:IsEnabled() and auras:IsActive(aura) then return true end
    return OffBeat.Conditions.CastAuraUp(aura)
end

--- Somewhere a dropped buff matters: a raid or a running key.
local function InContent()
    return OffBeat:InRaidInstance() or OffBeat:KeystoneActive()
end

--- Tanking something, or the game won't say.
local function Tanking()
    local ok, status = pcall(UnitThreatSituation, "player")
    if not ok or OffBeat.Conditions.IsSecret(status) then return true end
    return status ~= nil and status >= TANKING
end

local function NagText(u)
    local key = OffBeat:GetKeybindForSpell(u.aura)
    return (u.name or "Buff") .. " down" .. (key and (": " .. key) or "")
end

function Upkeep:OnEnable()
    self:RegisterEvent("PLAYER_REGEN_DISABLED")
    self:RegisterEvent("PLAYER_REGEN_ENABLED")
end

function Upkeep:OnDisable()
    self:UnregisterAllEvents()
    if ticker then ticker:Cancel(); ticker = nil end
end

function Upkeep:PLAYER_REGEN_DISABLED()
    wipe(downSince); wipe(lastNag)
    if ticker then ticker:Cancel() end
    ticker = C_Timer.NewTicker(TICK, function() Upkeep:Tick() end)
end

function Upkeep:PLAYER_REGEN_ENABLED()
    if ticker then ticker:Cancel(); ticker = nil end
end

function Upkeep:Tick()
    if not OffBeat:GetSpecOr("upkeepNag") or not InContent() then return end
    local now = GetTime()
    for _, u in ipairs(OffBeat.activeProfile and OffBeat.activeProfile.upkeep or {}) do
        self:Check(u, now)
    end
end

function Upkeep:Check(u, now)
    local down = BuffUp(u.aura) == false and (not u.tanking or Tanking())
    if not down then
        downSince[u.aura], lastNag[u.aura] = nil, nil
        return
    end
    downSince[u.aura] = downSince[u.aura] or now
    if now - downSince[u.aura] < AFTER then return end
    if lastNag[u.aura] and now - lastNag[u.aura] < REPEAT then return end
    lastNag[u.aura] = now
    local key = OffBeat:SpecSettings() and OffBeat:SpecSettings().upkeepNagSound
    if key then OffBeat:PlaySoundKey(key) else OffBeat:PlayConfigSound("upkeepNagSound") end
    self:SendMessage("OFFBEAT_UPKEEP_DOWN", u.aura, NagText(u))
end
