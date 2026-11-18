local OffBeat = _G.OffBeat

-- Balance Druid, Method 12.1.5, checked against the top 40 heroic parses
-- on every Venomous Abyss boss (360) and the top timed runs per Season 2
-- dungeon (259 runs; Warcraft Logs, Nov 2026). Spell IDs as logged.
--
-- Method's raid priority is Keeper of the Grove, but the top raiders are
-- Elune's Chosen (298 of 360 parses) everywhere except Nymrissa (38 of 40
-- Keeper) and partly Vashnik and Sszorak; every top M+ run is Elune's
-- Chosen. The sheet shows Keeper's priority when you know Force of Nature
-- and Elune's Chosen's otherwise. Nobody takes Convoke the Spirits.
--
-- What the top players do: Starfire is most of it (~18 a minute in raid,
-- ~17 in M+; Keeper casts Wrath instead), Starfall ~9 and Starsurge ~9,
-- Lunar Eclipse ~2, Fury of Elune every ~25s (with Incarnation 65% of the
-- time in raid, 75% in M+), Incarnation every ~70s in raid (~100s in M+).
-- Incarnation lasts 20s; in it the top players fit 9 Starsurges and
-- Starfalls, against ~6 in any other 20s.
--
-- The bars go on the Moonkin Form bar (109-120), which is what the main
-- bar's keys press in Moonkin Form.
OffBeat:RegisterProfile({
    meta = {
        name = "Balance Druid",
        specId = 102,
        version = 1,
        author = "OffBeat Defaults",
        source = "Method 12.1.5 + top 40 heroic parses per boss / top timed runs per dungeon (Nov 2026)",
    },

    rotationSpells = {
        { spellId = 194153 },  -- Starfire
        { spellId = 190984 },  -- Wrath
        { spellId = 78674 },   -- Starsurge
        { spellId = 191034 },  -- Starfall
        { spellId = 8921 },    -- Moonfire
        { spellId = 93402 },   -- Sunfire
        { spellId = 202770 },  -- Fury of Elune
        { spellId = 1233272 }, -- Lunar Eclipse
        { spellId = 1233346 }, -- Solar Eclipse (Keeper of the Grove)
        { spellId = 102560 },  -- Incarnation: Chosen of Elune
        { spellId = 194223 },  -- Celestial Alignment
        { spellId = 205636 },  -- Force of Nature (Keeper of the Grove)
    },

    -- Your own buffs (aura IDs from the top logs). 12.1 hides them in
    -- combat, so these show out of combat and whenever the game lets them
    -- through.
    trackedAuras = {
        { spellId = 48518,  name = "Lunar Eclipse",      baseDuration = 15, stacks = false },
        { spellId = 48517,  name = "Solar Eclipse",      baseDuration = 15, stacks = false },
        { spellId = 102560, name = "Incarnation",        baseDuration = 20, stacks = false },
        { spellId = 393942, name = "Starweaver's Warp",  baseDuration = 30, stacks = false },
        { spellId = 393944, name = "Starweaver's Weft",  baseDuration = 30, stacks = false },
        { spellId = 450360, name = "Touch the Cosmos",   baseDuration = 15, stacks = false },
    },

    keyCooldown = {
        spellId = 102560,
        name = "Incarnation",
        duration = 20,
    },

    failNudges = {
        { error = "moving", spells = { 194153, 190984 }, name = "Cast while moving",
          text = "Moving: Starsurge or Starfall, then refresh Moonfire / Sunfire" },
    },
    movingCasts = {
        { spellId = 78674,  name = "Starsurge" },
        { spellId = 191034, name = "Starfall" },
    },

    -- Countdown to Incarnation: Method sends Fury of Elune right before it,
    -- as do the top players most of the time.
    prep = {
        spellId = 102560, name = "Incarnation", cooldown = 90, lead = 5,
        hint = "Moonfire and Sunfire up, Fury of Elune, then Incarnation and spend",
        checks = {
            { name = "Fury of Elune", ready = 202770, cooldown = 60 },
        },
    },

    -- On cooldown for the top players (when talented).
    idleCooldowns = {
        { spellId = 202770, name = "Fury of Elune" },
        { spellId = 102560, name = "Incarnation" },
        { spellId = 205636, name = "Force of Nature" },
    },

    -- Method: spend Starweaver and Touch the Cosmos procs on Starfall (or
    -- Starsurge, on one target).
    procTracking = {
        { procAura = 393942, consumeSpells = { 191034 },        window = 0.5, name = "Starweaver's Warp" },
        { procAura = 393944, consumeSpells = { 78674 },         window = 0.5, name = "Starweaver's Weft" },
        { procAura = 450360, consumeSpells = { 191034, 78674 }, window = 0.5, name = "Touch the Cosmos" },
    },

    -- Coaching: Incarnation (20s), raid and M+ alike: Fury of Elune with it
    -- and 9 Starsurges / Starfalls.
    windows = {
        {
            name = "Incarnation",
            trigger = 102560,
            duration = 20,
            note = "Fury of Elune with it, then spend Astral Power: Starsurge on one target, Starfall on more, "
                .. "every proc. Top players: 9 Starsurges / Starfalls.",
            goals = {
                { name = "Starsurge / Starfall", spells = { 78674, 191034 }, min = 9 },
                { name = "Fury of Elune", spells = { 202770 }, min = 1 },
            },
        },
    },

    -- Per-boss top-parse cast rates (casts per minute), { low, median, high }
    -- across the top 40 heroic parses (low/high = middle half); values follow
    -- the order of rates. window = median Starsurges / Starfalls per
    -- Incarnation. Starfall has no number on Sszorak (nobody presses it
    -- there) and Fury of Elune none on Nymrissa (Keeper of the Grove).
    -- Dungeons (by instance ID): the top timed runs, per minute in combat
    -- (Warcraft Logs' pulls).
    benchmarks = {
        source = "top 40 heroic parses per boss, top timed runs per dungeon (Warcraft Logs, Nov 2026)",
        rates = {
            { name = "Rotation casts",   all = true },
            { name = "Starfire / Wrath", spells = { 194153, 190984 } },
            { name = "Starsurge",        spells = { 78674 } },
            { name = "Starfall",         spells = { 191034 } },
            { name = "Moonfire",         spells = { 8921 } },
            { name = "Sunfire",          spells = { 93402 } },
            { name = "Fury of Elune",    spells = { 202770 } },
        },
        encounters = {
            [3492] = { name = "Ula'tek", window = 10, values = {
                { 44.0, 45.7, 46.6 }, { 12.9, 13.9, 14.8 }, { 7.7, 8.3, 9.2 }, { 8.4, 8.9, 9.7 }, { 3.9, 4.7, 5.3 }, { 3.9, 4.4, 5.2 }, { 2.0, 2.2, 2.3 } } },
            [3470] = { name = "Nek'zali the Soulcoiler", window = 9, values = {
                { 52.4, 53.5, 54.6 }, { 17.0, 18.4, 20.2 }, { 12.9, 13.4, 14.5 }, { 5.4, 6.3, 7.4 }, { 4.3, 4.8, 5.8 }, { 4.2, 4.7, 5.4 }, { 2.2, 2.5, 2.6 } } },
            [3445] = { name = "Entombed Sentinels", window = 10, values = {
                { 50.8, 52.6, 53.5 }, { 16.9, 18.2, 19.5 }, { 6.8, 7.3, 8.0 }, { 13.0, 13.8, 14.4 }, { 3.0, 3.5, 4.5 }, { 3.1, 3.6, 4.1 }, { 2.4, 2.5, 2.6 } } },
            [3455] = { name = "Vashnik the Malignant", window = 9, values = {
                { 52.6, 54.3, 57.0 }, { 19.6, 22.1, 28.1 }, { 9.7, 11.2, 12.7 }, { 6.6, 7.4, 8.8 }, { 2.8, 3.6, 4.1 }, { 3.8, 4.6, 4.8 }, { 0.0, 2.2, 2.5 } } },
            [3497] = { name = "The Lost Explorers", window = 11, values = {
                { 53.1, 54.4, 55.3 }, { 19.2, 20.0, 21.0 }, { 7.4, 7.9, 8.7 }, { 15.2, 15.6, 16.4 }, { 1.7, 2.0, 2.5 }, { 1.8, 2.1, 2.6 }, { 2.7, 2.8, 2.9 } } },
            [3420] = { name = "Sszorak", window = 8, values = {
                { 51.7, 53.7, 55.9 }, { 22.6, 23.2, 26.0 }, { 17.1, 17.8, 19.0 }, nil, { 2.9, 3.2, 3.6 }, { 3.7, 3.9, 4.5 }, { 0.7, 1.1, 1.2 } } },
            [3421] = { name = "The Twin Fangs", window = 10, values = {
                { 51.0, 51.9, 52.7 }, { 18.2, 18.7, 19.9 }, { 7.0, 7.6, 8.2 }, { 13.8, 14.6, 15.0 }, { 2.0, 2.4, 3.1 }, { 2.1, 2.3, 2.7 }, { 2.6, 2.7, 2.8 } } },
            [3429] = { name = "The Coiled Altar", window = 10, values = {
                { 48.6, 50.2, 51.1 }, { 17.7, 18.4, 18.9 }, { 12.0, 12.5, 13.5 }, { 6.4, 7.3, 8.3 }, { 2.8, 3.2, 3.5 }, { 2.9, 3.4, 4.1 }, { 2.3, 2.5, 2.6 } } },
            [3379] = { name = "Nymrissa Wavecaller", window = 9, values = {
                { 54.1, 56.5, 57.8 }, { 21.4, 23.2, 25.3 }, { 4.5, 6.1, 7.0 }, { 10.0, 11.3, 12.5 }, { 3.9, 5.0, 6.3 }, { 5.6, 6.2, 6.8 }, nil } },
        },
        overall = { name = "all heroic bosses", window = 9, values = {
            { 50.5, 52.6, 54.6 }, { 17.7, 19.2, 21.9 }, { 7.5, 9.0, 13.0 }, { 6.7, 9.3, 13.9 }, { 2.7, 3.5, 4.6 }, { 3.0, 3.9, 4.8 }, { 1.2, 2.4, 2.6 } } },
        dungeons = {
            [2993] = { name = "Altar of Fangs", window = 9, values = {
                { 46.1, 47.4, 48.8 }, { 15.7, 17.2, 17.8 }, { 7.1, 7.7, 8.0 }, { 8.8, 9.5, 10.4 }, { 4.6, 5.1, 5.5 }, { 3.0, 3.4, 4.0 }, { 2.1, 2.3, 2.4 } } },
            [2825] = { name = "Den of Nalorakk", window = 9, values = {
                { 43.9, 45.8, 47.2 }, { 15.2, 16.9, 17.4 }, { 7.0, 7.5, 8.6 }, { 7.8, 8.5, 9.2 }, { 4.2, 4.8, 5.4 }, { 3.2, 3.7, 4.0 }, { 2.1, 2.2, 2.3 } } },
            [1762] = { name = "Kings' Rest", window = 10, values = {
                { 46.1, 47.3, 48.9 }, { 15.8, 16.6, 17.6 }, { 9.0, 10.3, 11.2 }, { 8.1, 9.1, 9.8 }, { 3.5, 3.8, 4.2 }, { 2.9, 3.3, 3.7 }, { 2.2, 2.4, 2.5 } } },
            [2813] = { name = "Murder Row", window = 9, values = {
                { 46.3, 47.8, 49.1 }, { 16.2, 17.3, 18.1 }, { 7.3, 8.1, 8.8 }, { 7.9, 8.9, 9.6 }, { 4.6, 5.0, 5.8 }, { 3.3, 3.5, 4.1 }, { 2.1, 2.2, 2.4 } } },
            [2521] = { name = "Ruby Life Pools", window = 10, values = {
                { 47.0, 48.1, 49.8 }, { 15.0, 16.0, 17.5 }, { 6.8, 8.6, 10.1 }, { 9.7, 11.0, 12.0 }, { 4.1, 4.5, 5.4 }, { 3.0, 3.3, 3.8 }, { 2.2, 2.3, 2.5 } } },
            [1877] = { name = "Temple of Sethraliss", window = 9, values = {
                { 45.6, 47.2, 47.8 }, { 14.7, 15.7, 16.7 }, { 7.3, 7.9, 9.1 }, { 8.3, 8.8, 9.6 }, { 5.0, 5.4, 5.5 }, { 3.4, 3.6, 4.2 }, { 2.1, 2.2, 2.4 } } },
            [2859] = { name = "The Blinding Vale", window = 9, values = {
                { 47.9, 49.0, 50.5 }, { 16.9, 17.9, 19.3 }, { 6.2, 6.5, 7.6 }, { 9.9, 10.2, 11.3 }, { 4.1, 5.2, 5.7 }, { 2.9, 3.3, 3.6 }, { 2.2, 2.4, 2.5 } } },
            [2923] = { name = "Voidscar Arena", window = 10, values = {
                { 45.0, 47.6, 49.5 }, { 14.5, 16.0, 17.3 }, { 9.2, 10.3, 10.9 }, { 6.5, 7.6, 8.3 }, { 4.8, 5.0, 5.6 }, { 3.1, 3.6, 4.2 }, { 2.1, 2.2, 2.4 } } },
        },
        -- Dummies with /ob mode mythic: all 259 runs together.
        dungeonOverall = { name = "all M+ dungeons", window = 9, values = {
            { 45.9, 47.4, 49.0 }, { 15.4, 16.8, 17.8 }, { 7.1, 8.1, 9.8 }, { 8.2, 9.2, 10.2 }, { 4.2, 4.8, 5.5 }, { 3.0, 3.4, 4.0 }, { 2.1, 2.3, 2.4 } } },
    },

    -- /ob bars: on the keys the other casters use, placed on the Moonkin
    -- Form bar (109-120), since that's what 1-5, Q, G, E and X press in
    -- Moonkin Form. Starfire (most pressed) on 1, Starsurge 2, Starfall 3,
    -- Moonfire 4, Sunfire 5, Fury of Elune Q, Lunar Eclipse G, Wrath E
    -- (Keeper of the Grove's filler), Solar Eclipse R, Incarnation Shift-1,
    -- Force of Nature Shift-2 (Keeper). Solar Beam Shift-E, Barkskin `.
    -- One layout for raid and M+.
    barLayout = {
        { slot = 109, key = "1",       spellId = 194153,  note = "Starfire: most pressed (~17 a minute), Astral Power" },
        { slot = 110, key = "2",       spellId = 78674,   note = "Starsurge: spender on one target, and on the move" },
        { slot = 111, key = "3",       spellId = 191034,  note = "Starfall: spender on 2+ targets, and every Starweaver / Touch the Cosmos" },
        { slot = 112, key = "4",       spellId = 8921,    note = "Moonfire: every target, refresh in pandemic" },
        { slot = 113, key = "5",       spellId = 93402,   note = "Sunfire: keep it up, refresh in pandemic" },
        { slot = 114, key = "Q",       spellId = 202770,  note = "Fury of Elune: on cooldown (~25s), with Incarnation" },
        { slot = 115, key = "G",       spellId = 1233272, note = "Lunar Eclipse: before you cap charges" },
        { slot = 116, key = "E",       spellId = 190984,  note = "Wrath: Keeper of the Grove's filler in Solar Eclipse" },
        { slot = 67,  key = "R",       spellId = 1233346, note = "Solar Eclipse: Keeper of the Grove, with Force of Nature" },
        { slot = 120, key = "X",       macro = { name = "OB RemoveCorrB", spells = { 2782 }, mouseover = true },
          note = "Remove Corruption (mouseover): curse and poison" },
        { slot = 61,  key = "Shift-1", spellId = 102560,  note = "Incarnation: after Fury of Elune, outside Eclipse" },
        { slot = 62,  key = "Shift-2", spellId = 205636,  note = "Force of Nature: Keeper of the Grove, with Incarnation or Eclipse" },
        { slot = 63,  key = "Shift-3", spellId = 132469,  note = "Typhoon: knock a pack back" },
        { slot = 64,  key = "Shift-4", macro = { name = "OB VortexB", spells = { 102793 }, cursor = true },
          note = "Ursol's Vortex at your cursor: pull a pack in (M+)" },
        { slot = 65,  key = "Shift-5", spellId = 2908,    note = "Soothe: enrage" },
        { slot = 66,  key = "Shift-Q", spellId = 99,      note = "Incapacitating Roar: stop a pack (M+)" },
        { slot = 50,  key = "Shift-E", spellId = 78675,   note = "Solar Beam: interrupt" },
        { slot = 70,  key = "F",       spellId = 102401,  note = "Wild Charge: movement, cast instants during it" },
        { slot = 71,  key = "Shift-F", spellId = 106898,  note = "Stampeding Roar: group speed (shifts you to Bear Form)" },
        { slot = 55,  key = "`",       spellId = 22812,   note = "Barkskin: your defensive, before the damage" },
        { slot = 56,  key = "Shift-`", spellId = 22842,   note = "Frenzied Regeneration: in Bear Form, the big defensive; costs you your damage" },
        -- Every Druid: Dash on Meta-Q, Rebirth on F5 (the combat res key),
        -- forms on Meta-1 to Meta-4 (bar 4, buttons 5-8: it doesn't change
        -- with your form).
        { slot = 54,  key = "Meta-Q",  spellId = 1850,   alt = { 252216 }, note = "Dash (Tiger Dash if talented): movement" },
        { slot = 25,  key = "F5",      macro = { name = "OB Rebirth", spells = { 20484 }, mouseover = true },
          note = "Rebirth (mouseover): combat res" },
        { slot = 29,  key = "Meta-1",  spellId = 5487,   note = "Bear Form" },
        { slot = 30,  key = "Meta-2",  spellId = 768,    note = "Cat Form" },
        { slot = 31,  key = "Meta-3",  spellId = 24858,  note = "Moonkin Form" },
        { slot = 32,  key = "Meta-4",  spellId = 783,    note = "Travel Form" },
    },

    -- The movable cheat sheet (/ob sheet). Method 12.1.5: Keeper of the
    -- Grove when you know Force of Nature, Elune's Chosen (what the top
    -- players run) otherwise.
    rotationSheet = {
        { title = "Opener (Elune's Chosen)", unknown = { 205636 }, lines = {
            { spellId = 190984,  text = "Wrath x3 from 4s on the pull timer, max range" },
            { spellId = 8921,    text = "Moonfire, Sunfire" },
            { spellId = 1233272, text = "Lunar Eclipse, Starfire to spend the instant one" },
            { spellId = 202770,  text = "Fury of Elune, Incarnation, then spend" },
        } },
        { title = "Opener (Keeper)", known = { 205636 }, lines = {
            { spellId = 190984,  text = "Wrath at 3-4s on the pull timer, max range" },
            { spellId = 93402,   text = "Moonfire, Sunfire, Solar Eclipse, Wrath" },
            { spellId = 202770,  text = "Fury of Elune, Force of Nature" },
            { spellId = 102560,  text = "Incarnation, then Starsurge / Starfall" },
        } },
        { title = "Elune's Chosen", unknown = { 205636 }, lines = {
            { spellId = 8921,    text = "Moonfire on every target, Sunfire; refresh in pandemic" },
            { spellId = 102560,  text = "Incarnation outside Eclipse when Fury of Elune is ready" },
            { spellId = 202770,  text = "Fury of Elune" },
            { spellId = 1233272, text = "Lunar Eclipse above 90% Astral Power before you cap charges" },
            { spellId = 191034,  text = "Starfall on Starweaver and Touch the Cosmos" },
            { spellId = 78674,   text = "Starsurge (one target) / Starfall (2+) before you cap Astral Power" },
            { spellId = 194153,  text = "Starfire: keep casting (Lunation lowers Fury of Elune)" },
        } },
        { title = "Keeper of the Grove", known = { 205636 }, lines = {
            { spellId = 93402,   text = "Moonfire, Sunfire" },
            { spellId = 205636,  text = "Force of Nature with Incarnation or Eclipse" },
            { spellId = 202770,  text = "Fury of Elune with Eclipse or Force of Nature" },
            { spellId = 1233346, text = "Solar Eclipse at 2 charges, or with enough to spend Ascendant Eclipses" },
            { spellId = 191034,  text = "Starfall on Starweaver / Touch the Cosmos outside Ascendant Eclipses" },
            { spellId = 78674,   text = "Starsurge: all 3 Ascendant Eclipses early in Eclipse" },
            { spellId = 190984,  text = "Wrath" },
        } },
        { title = "Moving", lines = {
            { spellId = 78674,   text = "Plan ahead: hold Astral Power for Starsurge / Starfall" },
            { spellId = 102401,  text = "Wild Charge, and cast instants during it" },
            { spellId = 93402,   text = "Refresh Moonfire / Sunfire last" },
        } },
    },

    -- Stellar Amplification is the raid build (100% of top raiders, 26% of
    -- top M+ runs), Elune's Guidance the M+ one (92% / 16%).
    contentTalents = { raid = { 450212 }, dungeon = { 393991 } },

    -- Stats: Method: Mastery > Haste = Crit > Versatility.
    statPriority = { MASTERY = 1, HASTE = 2, CRIT = 2, VERS = 4 },

    -- Key Layout page. st / aoe tier: 1 = core (best keys), 2 = regular,
    -- 3 = cooldown, nil = unused.
    keyLayout = {
        { spellId = 194153,  st = 1, aoe = 1, note = "Most pressed" },
        { spellId = 78674,   st = 1, aoe = 2, note = "Spender, one target" },
        { spellId = 191034,  st = 2, aoe = 1, note = "Spender, procs" },
        { spellId = 8921,    st = 1, aoe = 1, note = "Every target" },
        { spellId = 93402,   st = 1, aoe = 1, note = "Keep it up" },
        { spellId = 202770,  st = 2, aoe = 2, note = "Every ~25s" },
        { spellId = 1233272, st = 2, aoe = 2, note = "Eclipse charges" },
        { spellId = 190984,  st = 2,          note = "Keeper of the Grove" },
        { spellId = 78675,   st = 2, aoe = 2, note = "Interrupt" },
        { spellId = 102560,  st = 3, aoe = 3, note = "Every ~70-100s" },
        { spellId = 205636,  st = 3, aoe = 3, note = "Keeper of the Grove" },
        { spellId = 22812,   st = 3, aoe = 3, note = "Defensive" },
    },
})
