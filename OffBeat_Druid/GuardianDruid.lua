local OffBeat = _G.OffBeat

-- Guardian Druid, Method 12.1.5, checked against the top 40 heroic parses
-- on every Venomous Abyss boss (360) and the top 40 timed runs per Season
-- 2 dungeon (320; Warcraft Logs, Nov 2026). Spell IDs as logged.
--
-- Every top player is Elune's Chosen (680 of 680), so the sheet is
-- Method's Elune's Chosen rotation. Raid and M+ differ in talents and
-- filler: raid takes Red Moon (every ~30s) and Harnessed Rage and fills
-- with Swipe and Maul (~5 and ~4 a minute); M+ takes Twin Moonfire and
-- fills with Moonfire (~14 a minute), with Maul barely pressed.
--
-- What the top players do: Mangle and Thrash on cooldown (~21 and ~17 a
-- minute in raid), Ironfur ~21 a minute in raid and ~28 in M+, Lunar Beam
-- every ~40s, Incarnation every ~100s with the trinket (85-90%) and Wild
-- Guardian straight after it (89%). Incarnation lasts 35s in the logs; in
-- it the top raiders fit 14 Mangles and 14 Thrashes (against ~12 and ~10
-- in any other 35s), the top M+ tanks 15 Thrashes and 10 Mangles, dropping
-- Moonfire.
--
-- The bars lay out Bear Form, caster form and Cat Form each on its own:
-- tanking in Bear Form, heals in caster form, Feral's keys in Cat Form.
OffBeat:RegisterProfile({
    meta = {
        name = "Guardian Druid",
        specId = 104,
        version = 1,
        author = "OffBeat Defaults",
        source = "Method 12.1.5 + top 40 heroic parses per boss / timed runs per dungeon (Nov 2026)",
    },

    rotationSpells = {
        { spellId = 33917 },   -- Mangle
        { spellId = 77758 },   -- Thrash
        { spellId = 8921 },    -- Moonfire
        { spellId = 213771 },  -- Swipe
        { spellId = 6807 },    -- Maul
        { spellId = 400254 },  -- Raze
        { spellId = 1252871 }, -- Red Moon (raid)
        { spellId = 204066 },  -- Lunar Beam
        { spellId = 102558 },  -- Incarnation: Guardian of Ursoc
        { spellId = 1269658 }, -- Wild Guardian
        { spellId = 192081 },  -- Ironfur
    },

    -- Your own buffs (aura IDs from the top logs). 12.1 hides them in
    -- combat, so these show out of combat and whenever the game lets them
    -- through.
    trackedAuras = {
        { spellId = 102558, name = "Incarnation",       baseDuration = 35, stacks = false },
        { spellId = 192081, name = "Ironfur",           baseDuration = 7,  stacks = true },
        { spellId = 213708, name = "Galactic Guardian", baseDuration = 15, stacks = false },
        { spellId = 93622,  name = "Gore",              baseDuration = 10, stacks = false },
        { spellId = 204066, name = "Lunar Beam",        baseDuration = 10, stacks = false },
    },

    -- Ironfur from your casts, while the game hides your buffs: each cast is
    -- a 7s stack (9s with Ursoc's Endurance, which every top M+ Guardian
    -- takes) and stacks overlap, so it's up until 7s after the last one.
    castAuras = {
        { aura = 192081, cast = 192081, duration = 7, max = 7, grace = 0.5,
          talents = { { spell = 393611, by = 2 } } },
    },

    -- Nag when Ironfur drops while you're tanking: the top Guardians keep a
    -- stack up 97% of the fight, raid and M+ alike.
    upkeep = {
        { aura = 192081, name = "Ironfur", tanking = true },
    },

    keyCooldown = {
        spellId = 102558,
        name = "Incarnation",
        duration = 35,
    },

    failNudges = {
        { error = "range", spells = { 33917, 6807 }, name = "Melee out of range",
          text = "Out of range: Wild Charge back in, Moonfire in the meantime" },
    },

    -- Countdown to Incarnation: the top players send the trinket with it
    -- (85% raid, 90% M+) and Wild Guardian right after; Lunar Beam goes
    -- with it about half the time in raid. In combat the game hides the
    -- cooldown, so it counts 3 minutes from your last cast: Ursoc's Guidance
    -- (1s per 25 rage spent) brings it back sooner, ~110s for the top
    -- players, so it can run late but never says ready early.
    prep = {
        spellId = 102558, name = "Incarnation", cooldown = 180, lead = 5,
        hint = "Incarnation with trinket, Wild Guardian, then Thrash and Mangle on cooldown",
        checks = {
            { name = "Lunar Beam", ready = 204066, cooldown = 60 },
        },
    },

    -- On cooldown for the top players (when talented).
    idleCooldowns = {
        { spellId = 204066,  name = "Lunar Beam" },
        { spellId = 1252871, name = "Red Moon", content = "raid" },
        { spellId = 102558,  name = "Incarnation" },
    },

    -- Method: Moonfire on Galactic Guardian; Gore resets Mangle.
    procTracking = {
        { procAura = 213708, consumeSpells = { 8921 },  window = 0.5, name = "Galactic Guardian" },
        { procAura = 93622,  consumeSpells = { 33917 }, window = 0.5, name = "Gore" },
    },

    -- Coaching: Incarnation (35s). Raid: 14 Mangles and 14 Thrashes. M+: 15
    -- Thrashes and 10 Mangles (Moonfire waits).
    windows = {
        {
            name = "Incarnation (raid)",
            trigger = 102558,
            duration = 35,
            content = "raid",
            note = "Wild Guardian, Red Moon and Lunar Beam with it; Mangle and Thrash every time they're up. "
                .. "Top players: 14 Mangles, 14 Thrashes.",
            goals = {
                { name = "Mangle", spells = { 33917 }, min = 14 },
                { name = "Thrash", spells = { 77758 }, min = 14 },
            },
        },
        {
            name = "Incarnation (M+)",
            trigger = 102558,
            duration = 35,
            content = "dungeon",
            note = "Into a pack: Thrash and Mangle (three targets) every time they're up, Moonfire only "
                .. "between. Top players: 15 Thrashes, 10 Mangles.",
            goals = {
                { name = "Thrash", spells = { 77758 }, min = 15 },
                { name = "Mangle", spells = { 33917 }, min = 10 },
            },
        },
    },

    -- Per-boss top-parse cast rates (casts per minute), { low, median, high }
    -- across the top 40 heroic parses (low/high = middle half); values follow
    -- the order of rates. window = median Mangles per Incarnation. Raid has
    -- no number for Moonfire (under one a minute); M+ none for Maul.
    -- Dungeons (by instance ID): the top 40 timed runs, per minute in
    -- combat (Warcraft Logs' pulls); window = median Thrashes per
    -- Incarnation.
    benchmarks = {
        source = "top 40 heroic parses per boss, top 40 timed runs per dungeon (Warcraft Logs, Nov 2026)",
        rates = {
            { name = "Rotation casts", all = true },
            { name = "Mangle",         spells = { 33917 } },
            { name = "Thrash",         spells = { 77758 } },
            { name = "Moonfire",       spells = { 8921 } },
            { name = "Ironfur",        spells = { 192081 } },
            { name = "Maul",           spells = { 6807 } },
        },
        encounters = {
            [3492] = { name = "Ula'tek", window = 12, values = {
                { 55.7, 58.9, 62.9 }, { 15.6, 16.8, 17.6 }, { 13.3, 14.5, 15.2 }, nil, { 15.8, 17.7, 18.5 }, { 0.5, 2.4, 3.3 } } },
            [3470] = { name = "Nek'zali the Soulcoiler", window = 15, values = {
                { 67.9, 71.7, 75.5 }, { 19.7, 21.1, 22.1 }, { 15.6, 16.9, 17.7 }, nil, { 19.1, 21.0, 23.0 }, { 1.8, 3.4, 6.1 } } },
            [3445] = { name = "Entombed Sentinels", window = 15, values = {
                { 64.6, 68.1, 74.8 }, { 18.4, 20.0, 21.2 }, { 15.7, 17.2, 18.0 }, nil, { 19.3, 21.4, 23.0 }, { 1.9, 3.0, 4.8 } } },
            [3455] = { name = "Vashnik the Malignant", window = 14, values = {
                { 71.3, 75.5, 77.9 }, { 20.8, 21.6, 22.7 }, { 16.8, 18.3, 19.1 }, nil, { 21.3, 22.6, 23.9 }, { 2.9, 3.7, 6.1 } } },
            [3497] = { name = "The Lost Explorers", window = 15, values = {
                { 68.8, 71.0, 75.0 }, { 18.9, 21.1, 21.7 }, { 17.4, 18.1, 19.2 }, nil, { 20.6, 22.2, 23.5 }, { 0.8, 3.1, 3.8 } } },
            [3420] = { name = "Sszorak", window = 15, values = {
                { 67.6, 74.3, 77.2 }, { 20.1, 20.9, 22.4 }, { 15.8, 17.3, 17.8 }, nil, { 20.1, 22.3, 24.3 }, { 3.1, 3.8, 5.6 } } },
            [3421] = { name = "The Twin Fangs", window = 14, values = {
                { 69.2, 75.5, 78.9 }, { 20.4, 21.9, 23.0 }, { 16.4, 18.1, 18.9 }, nil, { 20.2, 22.9, 24.4 }, { 2.3, 3.8, 5.0 } } },
            [3429] = { name = "The Coiled Altar", window = 14, values = {
                { 63.8, 70.5, 74.7 }, { 19.5, 20.5, 21.4 }, { 15.2, 16.3, 17.4 }, nil, { 19.8, 21.4, 22.3 }, { 1.6, 3.7, 4.7 } } },
            [3379] = { name = "Nymrissa Wavecaller", window = 15, values = {
                { 68.1, 72.3, 76.3 }, { 20.1, 21.5, 22.8 }, { 16.8, 17.7, 18.4 }, nil, { 18.1, 21.4, 22.9 }, { 2.7, 4.5, 6.4 } } },
        },
        overall = { name = "all heroic bosses", window = 14, values = {
            { 66.2, 71.5, 75.9 }, { 19.0, 20.8, 22.0 }, { 15.5, 17.2, 18.3 }, nil, { 18.8, 21.5, 23.1 }, { 1.4, 3.4, 5.0 } } },
        dungeons = {
            [2993] = { name = "Altar of Fangs", window = 15, values = {
                { 74.0, 76.6, 78.8 }, { 13.1, 13.7, 14.3 }, { 17.1, 17.7, 18.1 }, { 12.5, 13.5, 14.6 }, { 27.3, 28.3, 29.1 }, nil } },
            [2825] = { name = "Den of Nalorakk", window = 15, values = {
                { 72.8, 74.5, 77.2 }, { 12.4, 13.3, 13.7 }, { 16.6, 17.0, 17.5 }, { 12.9, 14.4, 15.5 }, { 26.4, 27.6, 28.1 }, nil } },
            [1762] = { name = "Kings' Rest", window = 15, values = {
                { 73.0, 74.7, 76.8 }, { 13.3, 14.2, 15.1 }, { 17.2, 17.5, 18.0 }, { 12.7, 13.6, 14.8 }, { 24.9, 25.9, 26.7 }, nil } },
            [2813] = { name = "Murder Row", window = 15, values = {
                { 72.6, 74.9, 76.2 }, { 12.3, 13.2, 13.8 }, { 17.1, 17.5, 17.9 }, { 11.0, 12.7, 13.8 }, { 26.4, 27.8, 28.4 }, nil } },
            [2521] = { name = "Ruby Life Pools", window = 15, values = {
                { 78.0, 80.6, 83.0 }, { 12.8, 13.7, 14.7 }, { 17.4, 17.9, 18.6 }, { 12.2, 13.2, 14.8 }, { 30.6, 31.6, 32.9 }, nil } },
            [1877] = { name = "Temple of Sethraliss", window = 15, values = {
                { 74.3, 76.9, 78.4 }, { 12.7, 13.3, 14.3 }, { 17.1, 17.6, 17.9 }, { 11.9, 13.1, 15.4 }, { 27.4, 28.0, 29.2 }, nil } },
            [2859] = { name = "The Blinding Vale", window = 15, values = {
                { 77.6, 79.3, 80.3 }, { 13.3, 14.2, 15.2 }, { 17.6, 18.2, 18.7 }, { 12.1, 13.4, 14.4 }, { 28.6, 29.7, 30.3 }, nil } },
            [2923] = { name = "Voidscar Arena", window = 15, values = {
                { 73.9, 76.8, 78.0 }, { 12.6, 13.8, 14.6 }, { 17.1, 17.7, 18.2 }, { 13.0, 14.0, 15.4 }, { 26.5, 27.8, 28.4 }, nil } },
        },
        -- Dummies with /ob mode mythic: all 320 runs together.
        dungeonOverall = { name = "all M+ dungeons", window = 15, values = {
            { 74.0, 76.7, 79.1 }, { 12.8, 13.6, 14.5 }, { 17.1, 17.6, 18.1 }, { 12.2, 13.5, 14.9 }, { 26.7, 28.0, 29.4 }, nil } },
    },

    -- /ob bars: role for role on the keys your other tanks use, with each of
    -- the main bar's forms laid out on its own, so the keys do what makes
    -- sense in that form.
    --
    -- Bear Form (97-108): Mangle (most pressed in raid) on 1, Thrash 2,
    -- Moonfire 3 (the M+ filler), Swipe 4 (the raid filler), Maul 5,
    -- Frenzied Regeneration Q, Lunar Beam G, Ironfur E (your active
    -- mitigation, ~21-28 a minute), Stampeding Roar X. Red Moon, the raid
    -- talent, takes over Moonfire's button (21 of 360 top raiders ever cast
    -- plain Moonfire), so it has no key of its own.
    --
    -- Caster form (1-12): Resto's heal keys, mouseover heals that cast
    -- damage on an enemy target: Rejuvenation / Sunfire 1 (when you have
    -- them), Regrowth / Wrath 2, Moonfire 3, Heart of the Wild Q (its caster
    -- version is an empowered Wild Growth), Lunar Beam G, Stampeding Roar X.
    --
    -- Cat Form (73-84): Feral's keys for the cat spells a Guardian has:
    -- Shred 1, Ferocious Bite 2, Rake 3 (every top Guardian), Rip 4 (when
    -- talented), Swipe 5, Stampeding Roar X.
    --
    -- Every form: Wild Guardian R, Growl Shift-F (the taunt key on every
    -- tank), Survival Instincts `, Barkskin Shift-1, Incarnation Shift-3
    -- (every ~100s). Interrupt Shift-E, Incapacitating Roar Shift-Q, Wild
    -- Charge F. One layout for raid and M+: the spells a build lacks are
    -- skipped.
    barLayout = {
        -- Bear Form
        { slot = 97,  key = "1",       spellId = 33917,   note = "Mangle: on cooldown, at once on Gore" },
        { slot = 98,  key = "2",       spellId = 77758,   note = "Thrash: on cooldown, keep 3 stacks (more with Flashing Claws)" },
        { slot = 99,  key = "3",       spellId = 8921,    note = "Moonfire: keep it up, the M+ filler (~14 a minute), on Galactic Guardian; Red Moon takes this button in raid (~every 30s)" },
        { slot = 100, key = "4",       spellId = 213771,  note = "Swipe: the raid filler (~5 a minute)" },
        { slot = 101, key = "5",       spellId = 6807,    note = "Maul (Raze): spend rage under 60 when you don't need Ironfur" },
        { slot = 102, key = "Q",       spellId = 22842,   note = "Frenzied Regeneration: just before a hit (~3 a minute in M+)" },
        { slot = 103, key = "G",       spellId = 204066,  note = "Lunar Beam: on cooldown (~40s)" },
        { slot = 104, key = "E",       spellId = 192081,  note = "Ironfur: active mitigation (~21-28 a minute), keep a stack up against physical damage" },
        { slot = 108, key = "X",       spellId = 106898,  note = "Stampeding Roar: group speed" },

        -- Caster form
        { slot = 1,   key = "1",       macro = { name = "OB Rejuv", spells = { 774, 93402 }, mouseover = true },
          note = "Rejuvenation (mouseover), if you have it; Sunfire on an enemy target" },
        { slot = 2,   key = "2",       macro = { name = "OB Regrowth", spells = { 8936, 5176 }, mouseover = true },
          note = "Regrowth (mouseover): out-of-form heal; Wrath on an enemy target" },
        { slot = 3,   key = "3",       spellId = 8921,    note = "Moonfire: pull from range" },
        { slot = 6,   key = "Q",       spellId = 1261867, note = "Heart of the Wild: in caster form an empowered Wild Growth on 5 allies" },
        { slot = 7,   key = "G",       spellId = 204066,  note = "Lunar Beam" },
        { slot = 12,  key = "X",       spellId = 106898,  note = "Stampeding Roar: group speed (shifts you to Bear Form)" },

        -- Cat Form
        { slot = 73,  key = "1",       spellId = 5221,    note = "Shred" },
        { slot = 74,  key = "2",       spellId = 22568,   note = "Ferocious Bite at 5 combo points" },
        { slot = 75,  key = "3",       spellId = 1822,    note = "Rake: keep it up" },
        { slot = 76,  key = "4",       spellId = 1079,    note = "Rip at 5 combo points, if talented" },
        { slot = 77,  key = "5",       spellId = 213764,  note = "Swipe: AoE" },
        { slot = 84,  key = "X",       spellId = 106898,  note = "Stampeding Roar: group speed" },
        -- Prowl: the Cat Form bar again, so stealth doesn't blank it
        { slot = 85,  key = "1",       spellId = 5221,    note = "Shred" },
        { slot = 86,  key = "2",       spellId = 22568,   note = "Ferocious Bite at 5 combo points" },
        { slot = 87,  key = "3",       spellId = 1822,    note = "Rake: keep it up" },
        { slot = 88,  key = "4",       spellId = 1079,    note = "Rip at 5 combo points, if talented" },
        { slot = 89,  key = "5",       spellId = 213764,  note = "Swipe: AoE" },
        { slot = 96,  key = "X",       spellId = 106898,  note = "Stampeding Roar: group speed" },

        -- Every form
        { slot = 67,  key = "R",       spellId = 1269658, note = "Wild Guardian: right after Incarnation" },
        { slot = 61,  key = "Shift-1", spellId = 22812,   note = "Barkskin: your planned defensive (~1 a minute)" },
        { slot = 63,  key = "Shift-3", spellId = 102558,  note = "Incarnation: with trinket (~every 100s)" },
        { slot = 64,  key = "Shift-4", spellId = 132469,  note = "Typhoon: knock a pack back (M+)" },
        { slot = 65,  key = "Shift-5", macro = { name = "OB VortexG", spells = { 102793 }, cursor = true },
          note = "Ursol's Vortex at your cursor: pull a pack in (M+)" },
        { slot = 66,  key = "Shift-Q", spellId = 99,      note = "Incapacitating Roar: stop a pack (95% of top M+ runs)" },
        { slot = 50,  key = "Shift-E", spellId = 106839,  note = "Skull Bash: interrupt" },
        { slot = 70,  key = "F",       spellId = 102401,  note = "Wild Charge: movement" },
        { slot = 71,  key = "Shift-F", spellId = 6795,    note = "Growl: taunt" },
        { slot = 55,  key = "`",       spellId = 61336,   note = "Survival Instincts: the big defensive, don't overlap it with Barkskin" },
        -- Every Druid: Dash on Meta-Q, Prowl on Meta-E. Rebirth is a Shift-click on unit frames.
        { slot = 54,  key = "Meta-Q",  spellId = 1850,   alt = { 252216 }, note = "Dash (Tiger Dash if talented): movement" },
        { slot = 53,  key = "Meta-E",  spellId = 5215,   note = "Prowl: open from stealth" },
    },

    -- Forms: Meta-1 to Meta-4 on the stance bar's first four buttons, which
    -- the game fills with Bear, Cat, Travel, then Moonkin Form.
    stanceKeys = { "Meta-1", "Meta-2", "Meta-3", "Meta-4" },

    -- The movable cheat sheet (/ob sheet). Method 12.1.5, Elune's Chosen.
    rotationSheet = {
        { title = "Opener", lines = {
            { spellId = 22812,   text = "Bear Form, Barkskin, Lunar Beam before the pull" },
            { spellId = 102558,  text = "Incarnation with trinket, Wild Guardian" },
            { spellId = 77758,   text = "Thrash, Red Moon (raid), Mangle, Ironfur" },
            { spellId = 33917,   text = "Mangle, Thrash, then the priority" },
        } },
        { title = "Priority", lines = {
            { spellId = 8921,    text = "Moonfire if it's missing" },
            { spellId = 77758,   text = "Thrash to 3 stacks, then on cooldown" },
            { spellId = 204066,  text = "Lunar Beam" },
            { spellId = 33917,   text = "Mangle; never let Moonfire take its place" },
            { spellId = 6807,    text = "Maul / Raze under 60 rage when you don't need Ironfur" },
            { spellId = 8921,    text = "Moonfire as filler (M+), Swipe in raid" },
        } },
        { title = "Raid (Red Moon)", content = "raid", lines = {
            { spellId = 1252871, text = "Red Moon on cooldown; Mangle extends it and gives rage" },
            { spellId = 102558,  text = "Line up Incarnation and Lunar Beam with Red Moon" },
        } },
        { title = "Defensives", lines = {
            { spellId = 192081,  text = "Ironfur: at least one stack against physical damage" },
            { spellId = 22842,   text = "Frenzied Regeneration just before a hit, not after" },
            { spellId = 22812,   text = "Barkskin, Survival Instincts: never both at once" },
            { text = "Don't cap rage: spend it on Ironfur or Maul" },
        } },
    },

    -- Red Moon is the raid build, Twin Moonfire the M+ one.
    contentTalents = { raid = { 1252871 }, dungeon = { 372567 } },

    -- Stats: Method: item level first, then Haste > Versatility >= Crit >
    -- Mastery.
    statPriority = { HASTE = 1, VERS = 2, CRIT = 3, MASTERY = 4 },

    -- Key Layout page. st / aoe tier: 1 = core (best keys), 2 = regular,
    -- 3 = cooldown, nil = unused.
    keyLayout = {
        { spellId = 33917,   st = 1, aoe = 1, note = "Most pressed in raid" },
        { spellId = 77758,   st = 1, aoe = 1, note = "On cooldown" },
        { spellId = 8921,    st = 1, aoe = 1, note = "M+ filler; Red Moon in raid" },
        { spellId = 192081,  st = 1, aoe = 1, note = "Active mitigation" },
        { spellId = 213771,  st = 2, aoe = 2, note = "Raid filler" },
        { spellId = 6807,    st = 2, aoe = 2, alt = { 400254 }, note = "Rage spender" },
        { spellId = 204066,  st = 2, aoe = 2, note = "Every ~40s" },
        { spellId = 22842,   st = 2, aoe = 2, note = "Self-heal" },
        { spellId = 106839,  st = 2, aoe = 2, note = "Interrupt" },
        { spellId = 102558,  st = 3, aoe = 3, note = "Every ~100s" },
        { spellId = 1269658, st = 3, aoe = 3, note = "After Incarnation" },
        { spellId = 22812,   st = 3, aoe = 3, note = "Defensive" },
        { spellId = 61336,   st = 3, aoe = 3, note = "Defensive" },
    },
})
