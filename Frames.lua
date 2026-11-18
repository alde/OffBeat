local OffBeat = _G.OffBeat

--- Resolve an aura spell ID to a canonical tracked spell ID.
--- Uses a two-tier lookup: direct ID match, then name-based fallback.
--- Results are cached per auraIdCache instance for performance.
---@param auraSpellId number The spell ID from the aura data
---@param trackedById table Map of canonical spell ID -> info table
---@param nameToId table Map of spell name -> canonical spell ID
---@param auraIdCache table Cache of aura spell ID -> canonical ID (or false)
---@return number|false The canonical spell ID, or false if not tracked
function OffBeat.ResolveSpellId(auraSpellId, trackedById, nameToId, auraIdCache)
    if auraIdCache[auraSpellId] ~= nil then
        return auraIdCache[auraSpellId]
    end

    if trackedById[auraSpellId] then
        auraIdCache[auraSpellId] = auraSpellId
        return auraSpellId
    end

    local name = C_Spell.GetSpellName(auraSpellId)
    if name and nameToId[name] then
        auraIdCache[auraSpellId] = nameToId[name]
        return nameToId[name]
    end

    auraIdCache[auraSpellId] = false
    return false
end

--- Create a movable, position-saving frame.
---@param name string Global frame name
---@param positionKey string Key in db.profile for saving position
---@param defaults table { width, height, backdrop, backdropColor, borderColor, strata, defaultPoint, defaultRelPoint, defaultX, defaultY }
-- Click-through: while OffBeat is locked, panels ignore the mouse so clicks
-- and camera drags go to the world. Their own buttons (close, < >) still
-- work since those are separate frames. Unlock to drag a panel again, or
-- hold Shift (out of combat) and drag it while locked: the panels take the
-- mouse only while Shift is down. Not in combat, where Shift is held for
-- Shift-1..5 binds and a camera drag over a panel would grab it.
local clickThrough = {}

local function ShiftMove()
    return IsShiftKeyDown() and not InCombatLockdown()
end

--- May a panel be dragged right now? (unlocked, or Shift held out of combat)
function OffBeat:CanDrag()
    return not self.db.profile.locked or ShiftMove()
end

function OffBeat:SetClickThrough(frame)
    clickThrough[#clickThrough + 1] = frame
    frame:EnableMouse(self:CanDrag())
    -- a panel held with the mouse keeps the mouse until it's let go, even if
    -- Shift is released first (else it would never get the mouse-up)
    frame:HookScript("OnMouseDown", function(f) f.obHeld = true end)
    frame:HookScript("OnMouseUp", function(f)
        f.obHeld = nil
        if not OffBeat:CanDrag() then f:EnableMouse(false) end
    end)
end

function OffBeat:ApplyClickThrough()
    local on = self:CanDrag()
    for _, f in ipairs(clickThrough) do
        if on or not f.obHeld then f:EnableMouse(on) end
    end
end

do
    local watcher = CreateFrame("Frame")
    watcher:RegisterEvent("MODIFIER_STATE_CHANGED")
    watcher:RegisterEvent("PLAYER_REGEN_DISABLED")
    watcher:SetScript("OnEvent", function(_, event, key)
        if not OffBeat.db or not OffBeat.db.profile.locked then return end
        if event == "MODIFIER_STATE_CHANGED" and key ~= "LSHIFT" and key ~= "RSHIFT" then return end
        OffBeat:ApplyClickThrough()
    end)
end

-- Flat panel look: solid fill, 1px border.
OffBeat.FLAT_BACKDROP = {
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 1 },
}

-- Widest line of a font string's current text (GetStringWidth on text with
-- line breaks isn't reliable), measured with a hidden copy of its font.
local measure
function OffBeat:TextWidth(fs)
    local text = fs:GetText()
    if not text or text == "" then return 0 end
    measure = measure or UIParent:CreateFontString(nil, "OVERLAY")
    measure:SetFont(fs:GetFont())
    local widest = 0
    for line in (text .. "\n"):gmatch("(.-)\n") do
        measure:SetText(line)
        widest = math.max(widest, measure:GetStringWidth())
    end
    measure:SetText("")
    return math.ceil(widest)
end

function OffBeat:CreateMovableFrame(name, positionKey, defaults)
    local f = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    f:SetSize(defaults.width or 48, defaults.height or 48)
    if defaults.backdrop then
        f:SetBackdrop(defaults.backdrop)
        if defaults.backdropColor then
            f:SetBackdropColor(unpack(defaults.backdropColor))
        end
        if defaults.borderColor then
            f:SetBackdropBorderColor(unpack(defaults.borderColor))
        end
    end
    f:SetFrameStrata(defaults.strata or "MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    OffBeat:SetClickThrough(f)
    f:SetScript("OnDragStart", function(self)
        if OffBeat:CanDrag() then self:StartMoving() end
    end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relPoint, x, y = self:GetPoint()
        OffBeat.db.profile[positionKey] = { point = point, relPoint = relPoint, x = x, y = y }
    end)

    local pos = OffBeat.db.profile[positionKey]
    if pos then
        f:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
    else
        f:SetPoint(defaults.defaultPoint or "CENTER", UIParent,
            defaults.defaultRelPoint or "CENTER",
            defaults.defaultX or 0, defaults.defaultY or 0)
    end

    return f
end

--- Create a semi-transparent unlock overlay with a label.
---@param parent Frame The frame to overlay
---@param label string Label text (e.g. "Buff Panel")
function OffBeat:CreateUnlockOverlay(parent, label)
    local overlay = CreateFrame("Frame", nil, parent)
    overlay:SetAllPoints()
    overlay:SetFrameLevel(parent:GetFrameLevel() + 10)

    local bg = overlay:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.1, 0.4, 0.8, 0.3)

    local text = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("CENTER")
    text:SetText(label)
    text:SetTextColor(1, 1, 1, 0.9)

    overlay:Hide()
    return overlay
end

-- Glow animation styles for key cooldown icons

local FLIPBOOK_SPECS = {
    proc = {
        atlas = "UI-HUD-ActionBar-Proc-Loop-Flipbook",
        rows = 5, cols = 6, frames = 30, duration = 1.0,
    },
    ants = {
        file = "Interface\\Cooldown\\IconAlertAnts",
        rows = 5, cols = 5, frames = 22, duration = 0.3,
    },
}

--- Apply a glow effect to a frame's glow texture and animation group.
---@param icon Frame The icon frame with .glow texture and .glowAnim animation group
---@param style string "glow", "proc", "ants", or "none"
---@param r number Red
---@param g number Green
---@param b number Blue
---@param intensity number Alpha intensity (0-1)
function OffBeat:ApplyGlowStyle(icon, style, r, g, b, intensity)
    if not icon.glow then return end
    local glow = icon.glow

    if icon.glowAnim then
        icon.glowAnim:Stop()
    end

    if icon.flipbookAnim then
        icon.flipbookAnim:Stop()
        icon.flipbook:Hide()
    end

    if style == "none" then
        glow:Hide()
        return
    end

    local spec = FLIPBOOK_SPECS[style]
    if spec then
        glow:Hide()
        if not icon.flipbook then
            icon.flipbook = icon:CreateTexture(nil, "OVERLAY")
            icon.flipbook:SetAllPoints()
            icon.flipbookAnim = icon.flipbook:CreateAnimationGroup()
            icon.flipbookAnim:SetLooping("REPEAT")
            local fb = icon.flipbookAnim:CreateAnimation("FlipBook")
            icon.flipbookFB = fb
        end

        local fb = icon.flipbookFB
        if spec.atlas then
            icon.flipbook:SetAtlas(spec.atlas)
        else
            icon.flipbook:SetTexture(spec.file)
        end
        icon.flipbook:SetVertexColor(r, g, b, intensity)
        fb:SetFlipBookRows(spec.rows)
        fb:SetFlipBookColumns(spec.cols)
        fb:SetFlipBookFrames(spec.frames)
        fb:SetDuration(spec.duration)
        icon.flipbook:Show()
        icon.flipbookAnim:Play()
        return
    end

    -- Default: pulsing glow
    glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(r, g, b, intensity)
    glow:Show()

    if not icon.glowAnim then
        icon.glowAnim = glow:CreateAnimationGroup()
        icon.glowAnim:SetLooping("BOUNCE")
        local fade = icon.glowAnim:CreateAnimation("Alpha")
        fade:SetFromAlpha(intensity * 0.3)
        fade:SetToAlpha(intensity)
        fade:SetDuration(0.8)
        fade:SetSmoothing("IN_OUT")
        icon.glowFade = fade
    end

    icon.glowFade:SetFromAlpha(intensity * 0.3)
    icon.glowFade:SetToAlpha(intensity)
    icon.glowAnim:Play()
end

-- Keybind cache for action bar spell lookups

local keybindCache = {}
local keybindCacheDirty = true

local KEY_SHORTEN = {
    ["SHIFT%-"] = "s-",
    ["CTRL%-"] = "c-",
    ["ALT%-"] = "a-",
    ["META%-"] = "m-",
    ["NUMPAD"] = "n",
    ["BUTTON"] = "m",
}

local function ShortenKey(key)
    for pattern, short in pairs(KEY_SHORTEN) do
        key = key:gsub(pattern, short)
    end
    return key
end

function OffBeat:InvalidateKeybindCache()
    keybindCacheDirty = true
end

-- Each binding's button, by the action slots it can show. The main bar
-- pages: in a form or stance its buttons show a bonus bar instead (Cat
-- Form 73-84, Prowl 85-96, Bear Form 97-108, Moonkin Form 109-120), so a
-- spell there is pressed with the main bar's key. Bars 6-8 are 145-180.
OffBeat.FORM_PAGES = { cat = 72, prowl = 84, bear = 96, moonkin = 108 }
local MAIN_BAR_PAGES = { 0 }
for _, offset in pairs(OffBeat.FORM_PAGES) do MAIN_BAR_PAGES[#MAIN_BAR_PAGES + 1] = offset end
local ACTION_BAR_BINDINGS = {
    { prefix = "ACTIONBUTTON",          offsets = MAIN_BAR_PAGES },
    { prefix = "MULTIACTIONBAR1BUTTON", offsets = { 60 } },
    { prefix = "MULTIACTIONBAR2BUTTON", offsets = { 48 } },
    { prefix = "MULTIACTIONBAR3BUTTON", offsets = { 24 } },
    { prefix = "MULTIACTIONBAR4BUTTON", offsets = { 36 } },
    { prefix = "MULTIACTIONBAR5BUTTON", offsets = { 144 } },
    { prefix = "MULTIACTIONBAR6BUTTON", offsets = { 156 } },
    { prefix = "MULTIACTIONBAR7BUTTON", offsets = { 168 } },
}

local keybindNameCache = {}

--- A spell plus the spell it replaces and the one replacing it. Talents
--- and procs swap what a button casts (Temporal Barrier for Temporal
--- Anomaly, Merithra's Blessing for Reversion), so the bar and a profile
--- can name different IDs for the same key.
local function SpellFamily(spellId)
    local ids = { spellId }
    for _, find in ipairs({ FindBaseSpellByID, FindSpellOverrideByID }) do
        local ok, other = pcall(find, spellId)
        if ok and other and other ~= spellId then ids[#ids + 1] = other end
    end
    return ids
end

-- Keep the shortest key for each ID and name.
local function StoreShortest(cache, k, short)
    local existing = cache[k]
    if not existing or #short < #existing then cache[k] = short end
end

local function CacheKey(spellId, key)
    if not spellId then return end
    local short = ShortenKey(key)
    for _, id in ipairs(SpellFamily(spellId)) do
        StoreShortest(keybindCache, id, short)
        local info = C_Spell.GetSpellInfo(id)
        if info and info.name then StoreShortest(keybindNameCache, info.name, short) end
    end
end

local MACRO_MOD_PREFIXES = {
    shift = "SHIFT-",
    ctrl  = "CTRL-",
    alt   = "ALT-",
}

local function ExtractMacroMod(segment)
    for cond in segment:gmatch("%b[]") do
        local inner = cond:sub(2, -2)
        for part in inner:gmatch("[^,]+") do
            part = part:match("^%s*(.-)%s*$")
            if not part:match("^[Nn][Oo]") then
                local mod = part:match("^[Mm][Oo][Dd]%a*:(%a+)")
                if mod then
                    local prefix = MACRO_MOD_PREFIXES[mod:lower()]
                    if prefix then return prefix end
                end
            end
        end
    end
    return ""
end

local function CacheMacroSpells(slot, key)
    local macroName = GetActionText(slot)
    if not macroName then return false end
    local body = GetMacroBody(macroName)
    if not body then return false end
    local found = false
    for line in body:gmatch("[^\n\r]+") do
        local isCastSeq = line:match("^/[Cc][Aa][Ss][Tt][Ss][Ee][Qq]")
        local args = line:match("^/[Cc][Aa][Ss][Tt][Ss]?[Ee]?[Qq]?[Uu]?[Ee]?[Nn]?[Cc]?[Ee]?%s+(.+)")
                  or line:match("^/[Uu][Ss][Ee]%s+(.+)")
        if args then
            local sep = isCastSeq and "," or ";"
            for segment in args:gmatch("[^" .. sep .. "]+") do
                local modPrefix = ExtractMacroMod(segment)
                local name = segment:gsub("%b[]", "")
                                    :gsub("^%s+", ""):gsub("%s+$", "")
                                    :gsub("^!", "")
                                    :gsub("^reset=%S+%s*", "")
                if name ~= "" then
                    local info = C_Spell.GetSpellInfo(name)
                    if info and info.spellID then
                        CacheKey(info.spellID, modPrefix .. key)
                        found = true
                    end
                end
            end
        end
    end
    return found
end

local function CacheSlot(slot, key)
    local actionType, id = GetActionInfo(slot)
    if actionType == "spell" then
        CacheKey(id, key)
    elseif actionType == "macro" then
        CacheMacroSpells(slot, key)
        if id and id > 0 then CacheKey(id, key) end
    end
end

-- Every bound action bar button, by the spells it casts.
local function RebuildKeybindCache()
    wipe(keybindCache)
    wipe(keybindNameCache)
    for _, bar in ipairs(ACTION_BAR_BINDINGS) do
        for i = 1, 12 do
            local key = GetBindingKey(bar.prefix .. i)
            if key then
                for _, offset in ipairs(bar.offsets) do CacheSlot(offset + i, key) end
            end
        end
    end
    keybindCacheDirty = false
end

function OffBeat:GetKeybindForSpell(spellId)
    if keybindCacheDirty then RebuildKeybindCache() end
    local family = SpellFamily(spellId)
    for _, id in ipairs(family) do
        if keybindCache[id] then return keybindCache[id] end
    end
    for _, id in ipairs(family) do
        local info = C_Spell.GetSpellInfo(id)
        if info and info.name and keybindNameCache[info.name] then return keybindNameCache[info.name] end
    end
    return nil
end

