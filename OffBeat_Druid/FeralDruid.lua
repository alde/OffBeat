local OffBeat = _G.OffBeat

-- Feral Druid, Method 12.1.5, checked against the top 40 heroic parses on
-- every Venomous Abyss boss (360) and the top 40 timed runs per Season 2
-- dungeon (320; Warcraft Logs, Nov 2026). Spell IDs as logged.
--
-- Hero trees split by content: Wildstalker in raid (349 of 360 parses),
-- Druid of the Claw in M+ (308 of 320 runs). Raid takes Berserk with
-- Convoke the Spirits (91%) and Lunar Inspiration (78%); M+ takes
-- Incarnation: Avatar of Ashamane with Ashamane's Guidance (87%), Frantic
-- Frenzy and Primal Wrath, and no Convoke (13%). Ravage (Druid of the
-- Claw) shows up on Ferocious Bite's button.
--
-- What the top players do: Tiger's Fury every ~30s, Feral Frenzy with it
-- half the time, Berserk with Tiger's Fury (89%), Convoke inside Berserk
-- (95%) and the trinket with it (86%). Berserk lasts 25s in the logs
-- (Incarnation 30s); in it the top raiders fit 8 Ferocious Bites, against
-- ~5 in any other 25s. Raid is Shred and Ferocious Bite (~17 and ~13 a
-- minute); M+ is Shred, Swipe, Ferocious Bite / Ravage and Primal Wrath.
--
-- The bars go on the Cat Form bar (73-84) and the Prowl bar (85-96), which
-- is what the main bar's keys press in those forms.
OffBeat:RegisterProfile({
    meta = {
        name = "Feral Druid",
        specId = 103,
        version = 1,
        author = "OffBeat Defaults",
        source = "Method 12.1.5 + top 40 heroic parses per boss / timed runs per dungeon (Nov 2026)",
    },

    rotationSpells = {
        { spellId = 5221 },    -- Shred
        { spellId = 22568 },   -- Ferocious Bite
        { spellId = 441591 },  -- Ravage (Druid of the Claw, on Ferocious Bite)
        { spellId = 1822 },    -- Rake
        { spellId = 1079 },    -- Rip
        { spellId = 285381 },  -- Primal Wrath
        { spellId = 106785 },  -- Swipe
        { spellId = 155625 },  -- Moonfire (Lunar Inspiration)
        { spellId = 5217 },    -- Tiger's Fury
        { spellId = 274837 },  -- Feral Frenzy
        { spellId = 1243807 }, -- Frantic Frenzy
        { spellId = 106951 },  -- Berserk
        { spellId = 102543 },  -- Incarnation: Avatar of Ashamane
        { spellId = 391528 },  -- Convoke the Spirits
    },

    -- Your own buffs (aura IDs from the top logs). 12.1 hides them in
    -- combat, so these show out of combat and whenever the game lets them
    -- through.
    trackedAuras = {
        { spellId = 5217,    name = "Tiger's Fury",            baseDuration = 15, stacks = false },
        { spellId = 106951,  name = "Berserk",                 baseDuration = 25, stacks = false },
        { spellId = 102543,  name = "Incarnation",             baseDuration = 30, stacks = false },
        { spellId = 391882,  name = "Apex Predator's Craving", baseDuration = 15, stacks = false },
        { spellId = 1244483, name = "Sudden Ambush",           baseDuration = 15, stacks = false },
        { spellId = 441585,  name = "Ravage",                  baseDuration = 15, stacks = false },
        { spellId = 135700,  name = "Clearcasting",            baseDuration = 15, stacks = false },
        { spellId = 69369,   name = "Predatory Swiftness",     baseDuration = 12, stacks = false },
    },

    keyCooldown = {
        spellId = 106951,
        name = "Berserk",
        duration = 25,
    },

    failNudges = {
        { error = "range", spells = { 5221, 22568, 1822, 1079 }, name = "Melee out of range",
          text = "Out of range: Wild Charge back in, Moonfire (Lunar Inspiration) on the way" },
    },

    -- Countdown to Berserk: the top players send it with Tiger's Fury (89%
    -- within 3s) and, in raid, Convoke inside it. It follows Berserk's ID;
    -- M+'s Incarnation (87% with Tiger's Fury) sits on the same button.
    prep = {
        spellId = 106951, name = "Berserk", cooldown = 120, lead = 5,
        hint = "Tiger's Fury, Berserk with trinket, Feral Frenzy, then Convoke with Rip up",
        checks = {
            { name = "Tiger's Fury", ready = 5217, cooldown = 30 },
            { name = "Convoke", ready = 391528, cooldown = 120 },
        },
    },

    -- On cooldown for the top players (when talented). Convoke is held for
    -- Berserk, so it isn't here.
    idleCooldowns = {
        { spellId = 5217,    name = "Tiger's Fury" },
        { spellId = 274837,  name = "Feral Frenzy" },
        { spellId = 1243807, name = "Frantic Frenzy" },
        { spellId = 106951,  name = "Berserk" },
        { spellId = 102543,  name = "Incarnation" },
    },

    -- Method: Ferocious Bite as soon as Apex Predator's Craving procs;
    -- Shred (Swipe in AoE) spends Sudden Ambush, never Rake.
    procTracking = {
        { procAura = 391882,  consumeSpells = { 22568, 441591 }, window = 0.5, name = "Apex Predator's Craving" },
        { procAura = 1244483, consumeSpells = { 5221, 106785 },  window = 0.5, name = "Sudden Ambush" },
    },

    -- Coaching. Raid: Berserk (25s), Convoke and as many Ferocious Bites as
    -- you can: top players 8 (7 on three bosses). M+: Incarnation (30s), 11
    -- Ferocious Bites / Ravages and 3 Primal Wraths, against ~7 finishers in
    -- any other 30s.
    windows = {
        {
            name = "Berserk (raid)",
            trigger = 106951,
            duration = 25,
            content = "raid",
            note = "Tiger's Fury first, Feral Frenzy, Convoke with Rip up, then Ferocious Bite on "
                .. "every 5 combo points. Top players: 8 Ferocious Bites, 1 Convoke.",
            goals = {
                { name = "Ferocious Bite", spells = { 22568 }, min = 8 },
                { name = "Convoke the Spirits", spells = { 391528 }, min = 1 },
            },
        },
        {
            name = "Incarnation (M+)",
            trigger = 102543,
            duration = 30,
            content = "dungeon",
            note = "Into a pack with Tiger's Fury: Primal Wrath to spread Rip, then Ravage and Ferocious "
                .. "Bite on every 5 combo points. Top players: 11 Ferocious Bites / Ravages, 3 Primal Wraths.",
            goals = {
                { name = "Ferocious Bite / Ravage", spells = { 22568, 441591 }, min = 11 },
                { name = "Primal Wrath", spells = { 285381 }, min = 3 },
            },
        },
    },

    -- Per-boss top-parse cast rates (casts per minute), { low, median, high }
    -- across the top 40 heroic parses (low/high = middle half); values follow
    -- the order of rates. window = median Ferocious Bites per Berserk.
    -- Swipe and Primal Wrath only count on bosses where the top raiders
    -- press them (nil elsewhere). Dungeons (by instance ID): the top 40
    -- timed runs, per minute in combat (Warcraft Logs' pulls); window =
    -- median Ferocious Bites / Ravages per Incarnation.
    benchmarks = {
        source = "top 40 heroic parses per boss, top 40 timed runs per dungeon (Warcraft Logs, Nov 2026)",
        rates = {
            { name = "Rotation casts",          all = true },
            { name = "Shred",                   spells = { 5221 } },
            { name = "Ferocious Bite / Ravage", spells = { 22568, 441591 } },
            { name = "Rake",                    spells = { 1822 } },
            { name = "Rip",                     spells = { 1079 } },
            { name = "Swipe",                   spells = { 106785 } },
            { name = "Primal Wrath",            spells = { 285381 } },
        },
        encounters = {
            [3492] = { name = "Ula'tek", window = 7, values = {
                { 43.0, 44.2, 45.6 }, { 11.7, 12.7, 14.4 }, { 9.3, 9.7, 10.2 }, { 5.1, 5.7, 6.3 }, { 2.4, 2.8, 3.3 }, { 3.2, 5.1, 5.7 }, { 2.4, 2.9, 3.6 } } },
            [3470] = { name = "Nek'zali the Soulcoiler", window = 8, values = {
                { 50.5, 51.5, 52.4 }, { 18.4, 19.1, 19.9 }, { 12.5, 13.2, 13.8 }, { 5.0, 5.3, 5.6 }, { 3.5, 3.8, 4.1 }, nil, nil } },
            [3445] = { name = "Entombed Sentinels", window = 8, values = {
                { 49.4, 50.3, 51.8 }, { 15.3, 16.4, 17.3 }, { 11.4, 11.9, 13.3 }, { 5.6, 6.3, 6.7 }, { 4.3, 4.7, 5.0 }, nil, nil } },
            [3455] = { name = "Vashnik the Malignant", window = 8, values = {
                { 51.2, 52.6, 53.8 }, { 17.7, 19.4, 20.5 }, { 13.1, 13.6, 14.7 }, { 4.9, 5.4, 5.9 }, { 2.9, 3.1, 3.8 }, { 0.5, 3.1, 4.3 }, { 1.3, 1.7, 2.0 } } },
            [3497] = { name = "The Lost Explorers", window = 7, values = {
                { 51.5, 52.6, 54.8 }, { 7.8, 12.1, 14.7 }, { 10.7, 12.4, 13.7 }, { 6.6, 7.5, 8.8 }, { 2.0, 5.7, 7.1 }, nil, nil } },
            [3420] = { name = "Sszorak", window = 8, values = {
                { 50.4, 51.2, 52.3 }, { 19.1, 19.8, 20.5 }, { 12.6, 13.4, 14.0 }, { 4.9, 5.2, 5.4 }, { 3.2, 3.4, 3.8 }, nil, nil } },
            [3421] = { name = "The Twin Fangs", window = 7, values = {
                { 51.1, 52.6, 54.4 }, { 3.8, 13.4, 15.7 }, { 11.4, 12.3, 13.7 }, { 5.3, 5.7, 6.7 }, { 0.5, 0.8, 3.4 }, nil, { 4.0, 5.8, 6.3 } } },
            [3429] = { name = "The Coiled Altar", window = 8, values = {
                { 49.4, 51.2, 52.6 }, { 14.1, 16.5, 17.6 }, { 11.6, 12.5, 13.6 }, { 6.0, 6.2, 6.8 }, { 3.6, 4.6, 5.1 }, nil, nil } },
            [3379] = { name = "Nymrissa Wavecaller", window = 8, values = {
                { 50.2, 51.5, 52.5 }, { 18.2, 19.0, 19.7 }, { 12.8, 13.6, 14.3 }, { 5.0, 5.1, 5.6 }, { 3.2, 3.3, 3.5 }, nil, nil } },
        },
        overall = { name = "all heroic bosses", window = 8, values = {
            { 49.4, 51.2, 52.8 }, { 13.8, 17.2, 19.2 }, { 11.5, 12.8, 13.8 }, { 5.1, 5.7, 6.5 }, { 2.9, 3.5, 4.4 }, nil, nil } },
        dungeons = {
            [2993] = { name = "Altar of Fangs", window = 12, values = {
                { 48.5, 49.6, 50.6 }, { 9.4, 10.2, 10.9 }, { 13.5, 14.3, 14.6 }, { 5.8, 6.4, 7.5 }, { 1.2, 1.3, 1.3 }, { 8.2, 9.4, 10.5 }, { 3.9, 4.2, 4.5 } } },
            [2825] = { name = "Den of Nalorakk", window = 11, values = {
                { 46.1, 47.4, 48.2 }, { 9.1, 9.8, 11.0 }, { 12.5, 13.1, 13.8 }, { 5.6, 6.5, 7.0 }, { 1.2, 1.3, 1.5 }, { 7.7, 8.8, 9.6 }, { 3.6, 3.9, 4.3 } } },
            [1762] = { name = "Kings' Rest", window = 11, values = {
                { 46.8, 48.5, 49.8 }, { 9.1, 11.1, 13.8 }, { 11.8, 12.3, 12.8 }, { 5.8, 6.1, 6.9 }, { 1.2, 1.4, 1.6 }, { 6.5, 9.4, 11.0 }, { 3.8, 4.4, 4.6 } } },
            [2813] = { name = "Murder Row", window = 11, values = {
                { 46.9, 47.9, 49.0 }, { 8.5, 9.3, 10.5 }, { 11.8, 13.0, 13.5 }, { 5.5, 6.4, 7.4 }, { 1.1, 1.2, 1.5 }, { 9.1, 10.3, 11.4 }, { 4.0, 4.4, 4.7 } } },
            [2521] = { name = "Ruby Life Pools", window = 11, values = {
                { 50.3, 51.5, 52.8 }, { 5.6, 7.9, 9.7 }, { 13.0, 13.6, 14.5 }, { 6.2, 6.9, 7.8 }, { 0.3, 0.5, 0.8 }, { 10.7, 13.3, 14.6 }, { 5.6, 6.1, 6.7 } } },
            [1877] = { name = "Temple of Sethraliss", window = 11, values = {
                { 47.6, 48.6, 50.4 }, { 7.3, 8.8, 9.9 }, { 11.8, 12.5, 13.3 }, { 6.0, 6.7, 7.3 }, { 1.0, 1.1, 1.3 }, { 9.7, 11.2, 12.8 }, { 4.6, 5.0, 5.0 } } },
            [2859] = { name = "The Blinding Vale", window = 11, values = {
                { 48.5, 49.3, 51.6 }, { 7.6, 8.5, 10.1 }, { 12.1, 13.4, 14.0 }, { 6.0, 6.9, 7.2 }, { 0.9, 1.1, 1.2 }, { 10.0, 11.3, 12.4 }, { 4.5, 5.0, 5.4 } } },
            [2923] = { name = "Voidscar Arena", window = 11, values = {
                { 48.1, 49.3, 50.2 }, { 10.0, 10.9, 12.5 }, { 13.0, 13.8, 14.3 }, { 5.4, 6.2, 6.8 }, { 1.3, 1.4, 1.6 }, { 7.6, 9.0, 9.9 }, { 3.8, 4.1, 4.4 } } },
        },
        -- Dummies with /ob mode mythic: all 320 runs together.
        dungeonOverall = { name = "all M+ dungeons", window = 11, values = {
            { 47.4, 48.9, 50.5 }, { 8.3, 9.7, 11.0 }, { 12.2, 13.3, 14.1 }, { 5.7, 6.4, 7.3 }, { 1.0, 1.2, 1.4 }, { 8.3, 10.0, 11.6 }, { 4.0, 4.5, 5.1 } } },
    },

    -- /ob bars: on the keys the other melee specs use, placed on the Cat
    -- Form bar (73-84), since that's what 1-5, Q, G, E and X press in Cat
    -- Form. Shred (most pressed) on 1, Ferocious Bite on 2 (Ravage shows up
    -- there), Rake 3, Rip 4, Tiger's Fury Q, Primal Wrath G, Feral Frenzy E
    -- (Frantic Frenzy). 5 and X differ: raid has Moonfire (Lunar
    -- Inspiration, ~5 a minute) on 5 and Swipe on X; M+ has Swipe (~9 a
    -- minute) on 5 and Soothe on X. The same keys go on the Prowl bar
    -- (85-96), so the opener's Tiger's Fury and Rake work from stealth.
    -- Convoke on R (raid builds), Berserk / Incarnation on Shift-1.
    -- Interrupt Shift-E, Incapacitating Roar Shift-Q, Wild Charge F.
    barLayout = {
        -- Cat Form
        { slot = 73, key = "1",       spellId = 5221,   note = "Shred: most pressed; Sudden Ambush goes here, not on Rake" },
        { slot = 74, key = "2",       spellId = 22568,  note = "Ferocious Bite at 5 combo points, at once on Apex Predator's Craving; Ravage shows up here" },
        { slot = 75, key = "3",       spellId = 1822,   note = "Rake: in pandemic, or to upgrade it with Tiger's Fury" },
        { slot = 76, key = "4",       spellId = 1079,   note = "Rip at 5 combo points, in pandemic only" },
        { slot = 77, key = "5",       content = "raid", spellId = 8921,
          note = "Moonfire (Lunar Inspiration): keep it up, ~5 a minute" },
        { slot = 77, key = "5",       content = "dungeon", spellId = 106785,
          note = "Swipe: AoE builder, on Clearcasting and in Berserk (~9 a minute)" },
        { slot = 78, key = "Q",       spellId = 5217,   note = "Tiger's Fury: on cooldown (~30s)" },
        { slot = 79, key = "G",       spellId = 285381, note = "Primal Wrath: Rip on every target, 2+ targets" },
        { slot = 80, key = "E",       spellId = 274837, note = "Feral Frenzy (Frantic Frenzy): on cooldown, half the time with Tiger's Fury" },
        { slot = 84, key = "X",       content = "raid", spellId = 106785,
          note = "Swipe: on cleave bosses" },
        { slot = 84, key = "X",       content = "dungeon", spellId = 2908,
          note = "Soothe: enrage (75% of top M+ runs)" },

        -- Prowl: the same keys
        { slot = 85, key = "1",       spellId = 5221,   note = "Shred (from Prowl)" },
        { slot = 86, key = "2",       spellId = 22568,  note = "Ferocious Bite (from Prowl)" },
        { slot = 87, key = "3",       spellId = 1822,   note = "Rake from Prowl: stuns, Pouncing Strikes" },
        { slot = 88, key = "4",       spellId = 1079,   note = "Rip (from Prowl)" },
        { slot = 89, key = "5",       content = "raid", spellId = 8921, note = "Moonfire (from Prowl)" },
        { slot = 89, key = "5",       content = "dungeon", spellId = 106785, note = "Swipe (from Prowl): AoE opener" },
        { slot = 90, key = "Q",       spellId = 5217,   note = "Tiger's Fury before the pull (single target)" },
        { slot = 91, key = "G",       spellId = 285381, note = "Primal Wrath (from Prowl)" },
        { slot = 92, key = "E",       spellId = 274837, note = "Feral Frenzy (from Prowl)" },

        -- Every form
        { slot = 67, key = "R",       spellId = 391528, note = "Convoke the Spirits: inside Berserk, Tiger's Fury up, Rip won't drop (raid)" },
        { slot = 61, key = "Shift-1", spellId = 102543, alt = { 106951 },
          note = "Incarnation (M+) or Berserk (raid): with Tiger's Fury and trinket" },
        { slot = 62, key = "Shift-2", macro = { name = "OB RegrowthF", spells = { 8936 }, mouseover = true },
          note = "Regrowth (mouseover): instant on Predatory Swiftness" },
        { slot = 63, key = "Shift-3", macro = { name = "OB RemoveCorr", spells = { 2782 }, mouseover = true },
          note = "Remove Corruption (mouseover): curse and poison" },
        { slot = 64, key = "Shift-4", spellId = 132469, note = "Typhoon: knock a pack back (M+)" },
        { slot = 65, key = "Shift-5", macro = { name = "OB Vortex", spells = { 102793 }, cursor = true },
          note = "Ursol's Vortex at your cursor: pull a pack in (M+)" },
        { slot = 66, key = "Shift-Q", spellId = 99,     note = "Incapacitating Roar: stop a pack (91% of top M+ runs)" },
        { slot = 50, key = "Shift-E", spellId = 106839, note = "Skull Bash: interrupt" },
        { slot = 70, key = "F",       spellId = 102401, note = "Wild Charge: back into melee" },
        { slot = 71, key = "Shift-F", spellId = 106898, note = "Stampeding Roar: group speed" },
        { slot = 55, key = "`",       spellId = 22812,  note = "Barkskin: your planned defensive (~1 a minute)" },
        { slot = 56, key = "Shift-`", spellId = 61336,  note = "Survival Instincts: the big one" },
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

    -- The movable cheat sheet (/ob sheet). Method 12.1.5: Wildstalker
    -- (raid) when you know Convoke, Druid of the Claw (M+) otherwise.
    rotationSheet = {
        { title = "Opener (raid)", known = { 391528 }, lines = {
            { spellId = 5217,   text = "Prowl, Tiger's Fury before the pull, Rake" },
            { spellId = 106951, text = "Berserk with trinket and potion" },
            { spellId = 274837, text = "Feral Frenzy, Rip" },
            { spellId = 391528, text = "Convoke the Spirits, then Ferocious Bite" },
        } },
        { title = "Opener (M+)", unknown = { 391528 }, lines = {
            { spellId = 1822,   text = "Prowl, Rake or Swipe to 5 combo points" },
            { spellId = 5217,   text = "Tiger's Fury once in combat (Killing Strikes), Primal Wrath" },
            { spellId = 102543, text = "Incarnation, Frantic Frenzy, Ferocious Bite" },
            { text = "Carry 4-5 combo points into the next pack, open with Primal Wrath" },
        } },
        { title = "Cooldowns", lines = {
            { spellId = 5217,   text = "Tiger's Fury on cooldown" },
            { spellId = 106951, text = "Berserk / Incarnation on cooldown, with Tiger's Fury" },
            { spellId = 274837, text = "Feral Frenzy on cooldown, ideally at 2 combo points or fewer" },
            { spellId = 391528, text = "Convoke with Tiger's Fury and Berserk up, Rip won't drop" },
        } },
        { title = "Single target", lines = {
            { spellId = 22568,  text = "Ferocious Bite at once on Apex Predator's Craving" },
            { spellId = 1079,   text = "Rip at 5 combo points in pandemic, never clip it" },
            { spellId = 22568,  text = "Ferocious Bite at 5 combo points and 50 energy" },
            { spellId = 5221,   text = "Shred on Sudden Ambush" },
            { spellId = 1822,   text = "Rake in pandemic, or clip it to upgrade with Tiger's Fury" },
            { spellId = 155625, text = "Moonfire (Lunar Inspiration) the same way" },
            { spellId = 5221,   text = "Shred; watch combo points for Panther's Guile" },
        } },
        { title = "AoE (2+)", lines = {
            { spellId = 22568,  text = "Ferocious Bite / Ravage at once on Apex Predator's Craving" },
            { spellId = 285381, text = "Primal Wrath at 5 combo points with under 6.5s of it left" },
            { spellId = 22568,  text = "Ferocious Bite / Ravage at 5 combo points and 50 energy" },
            { spellId = 106785, text = "Swipe in Berserk (Claw Rampage) and on Clearcasting" },
            { spellId = 1822,   text = "Rake every target in pandemic, never clip (DotC: up to 5-8 targets)" },
            { spellId = 106785, text = "Swipe" },
        } },
    },

    -- Wildstalker with Convoke is the raid build, Druid of the Claw with
    -- Incarnation the M+ one.
    contentTalents = { raid = { 391528 }, dungeon = { 102543 } },

    -- No stat priority: Method says all four secondaries are close and
    -- shift with your gear, so sim; item level comes first. Statisfaction
    -- uses its own table.

    -- Key Layout page. st / aoe tier: 1 = core (best keys), 2 = regular,
    -- 3 = cooldown, nil = unused.
    keyLayout = {
        { spellId = 5221,   st = 1, aoe = 1, note = "Most pressed" },
        { spellId = 22568,  st = 1, aoe = 1, note = "Finisher; Ravage shows up here" },
        { spellId = 1822,   st = 1, aoe = 1, note = "Bleed" },
        { spellId = 1079,   st = 1,          note = "Bleed finisher" },
        { spellId = 106785, st = 2, aoe = 1, note = "AoE builder" },
        { spellId = 285381,          aoe = 1, note = "AoE finisher" },
        { spellId = 155625, st = 2, aoe = 2, note = "Lunar Inspiration (raid)" },
        { spellId = 5217,   st = 2, aoe = 2, note = "Every ~30s" },
        { spellId = 274837, st = 2, aoe = 2, alt = { 1243807 }, note = "Every ~45s" },
        { spellId = 106839, st = 2, aoe = 2, note = "Interrupt" },
        { spellId = 391528, st = 3, aoe = 3, note = "With Berserk (raid)" },
        { spellId = 106951, st = 3, aoe = 3, alt = { 102543 }, note = "Every ~2 min" },
        { spellId = 22812,  st = 3, aoe = 3, note = "Defensive" },
        { spellId = 61336,  st = 3, aoe = 3, note = "Defensive" },
    },
})
