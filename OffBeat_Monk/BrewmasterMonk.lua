local OffBeat = _G.OffBeat

-- Brewmaster Monk, Method 12.1.5, checked against the top 40 heroic parses
-- on every Venomous Abyss boss (360) and the top 40 timed runs per Season
-- 2 dungeon (320; Warcraft Logs, Nov 2026). Spell IDs as logged.
--
-- Hero trees split by content: Shado-Pan in raid (339 of 360 parses),
-- Master of Harmony in M+ (308 of 320 runs). The sheet picks by Flurry
-- Strikes, and talents tell the content mode apart outside instances.
-- Exploding Keg is a raid talent (99% of parses, 2% of runs); in M+ its
-- key falls back to Spinning Crane Kick.
--
-- What the top players do: Keg Smash and Breath of Fire every ~4s (~12 a
-- minute each), a Tiger Palm after 75% of raid Blackout Kicks (Blackout
-- Combo), Purifying Brew ~8 a minute, Celestial Infusion every ~20-40s.
-- Invoke Niuzao every ~97s in raid (~130s in M+) with the trinket (81%);
-- in its 25s Shado-Pan fits 6 Breath of Fire and 6 Keg Smash, one more of
-- each than outside it. Exploding Keg every ~65s, Black Ox Brew ~70s,
-- Chi Burst ~37s.
OffBeat:RegisterProfile({
    meta = {
        name = "Brewmaster Monk",
        specId = 268,
        version = 1,
        author = "OffBeat Defaults",
        source = "Method 12.1.5 + top 40 heroic parses per boss / timed runs per dungeon (Nov 2026)",
    },

    rotationSpells = {
        { spellId = 121253 },  -- Keg Smash
        { spellId = 115181 },  -- Breath of Fire
        { spellId = 100780 },  -- Tiger Palm
        { spellId = 205523 },  -- Blackout Kick
        { spellId = 119582 },  -- Purifying Brew
        { spellId = 1241059 }, -- Celestial Infusion
        { spellId = 322507 },  -- Celestial Brew
        { spellId = 325153 },  -- Exploding Keg
        { spellId = 1263438 }, -- Empty the Cellar
        { spellId = 123986 },  -- Chi Burst
        { spellId = 132578 },  -- Invoke Niuzao, the Black Ox
        { spellId = 115399 },  -- Black Ox Brew
        { spellId = 322109 },  -- Touch of Death
        { spellId = 322729 },  -- Spinning Crane Kick
    },

    -- Your own buffs. 12.1 hides them in combat, so these show out of
    -- combat and whenever the game lets them through.
    trackedAuras = {
        { spellId = 228563,  name = "Blackout Combo",     baseDuration = 15, stacks = false },
        { spellId = 1241059, name = "Celestial Infusion", baseDuration = 16, stacks = false },
        { spellId = 132578,  name = "Invoke Niuzao",      baseDuration = 25, stacks = false },
    },

    keyCooldown = {
        spellId = 132578,
        name = "Invoke Niuzao",
        duration = 25,
    },

    failNudges = {
        { error = "range", spells = { 100780, 205523, 121253 }, name = "Melee out of range",
          text = "Out of range: Roll / Tiger's Lust back in" },
    },

    -- Countdown to Niuzao: the top players open with Blackout Kick and
    -- send the trinket with it (81% within 8s in raid). Nothing else lines
    -- up reliably, so no checks.
    prep = {
        spellId = 132578, name = "Invoke Niuzao", cooldown = 120, lead = 5,
        hint = "Blackout Kick, Niuzao with trinket, then Breath of Fire and Keg Smash",
    },

    -- On cooldown for the top players (when talented).
    idleCooldowns = {
        { spellId = 132578, name = "Invoke Niuzao" },
        { spellId = 325153, name = "Exploding Keg" },
        { spellId = 115399, name = "Black Ox Brew" },
        { spellId = 123986, name = "Chi Burst" },
    },

    -- Method: Tiger Palm (or Keg Smash) spends Blackout Combo.
    procTracking = {
        { procAura = 228563, consumeSpells = { 100780, 121253 }, window = 0.5, name = "Blackout Combo" },
    },

    -- Coaching: Niuzao (25s), raid only. Shado-Pan's goal is as many
    -- Breath of Fire as possible: top players 6 Breath of Fire and 6 Keg
    -- Smash, against ~5 each outside it. In M+ (Master of Harmony) the
    -- rotation doesn't change inside Niuzao, so there is no window.
    windows = {
        {
            name = "Invoke Niuzao",
            trigger = 132578,
            duration = 25,
            content = "raid",
            note = "Keg Smash and Breath of Fire back to back, Blackout Kick between; "
                .. "brews give free Keg Smashes. Top players: 6 Breath of Fire, 6 Keg Smash.",
            goals = {
                { name = "Breath of Fire", spells = { 115181 }, min = 6 },
                { name = "Keg Smash", spells = { 121253 }, min = 6 },
            },
        },
    },

    -- Per-boss top-parse cast rates (casts per minute), { low, median, high }
    -- across the top 40 heroic parses (low/high = middle half); values follow
    -- the order of rates. window = median Breath of Fire per Niuzao.
    -- Dungeons (by instance ID): the top 40 timed runs, per minute in
    -- combat (Warcraft Logs' pulls).
    benchmarks = {
        source = "top 40 heroic parses per boss, top 40 timed runs per dungeon (Warcraft Logs, Nov 2026)",
        rates = {
            { name = "Rotation casts",     all = true },
            { name = "Keg Smash",          spells = { 121253 } },
            { name = "Breath of Fire",     spells = { 115181 } },
            { name = "Tiger Palm",         spells = { 100780 } },
            { name = "Blackout Kick",      spells = { 205523 } },
            { name = "Purifying Brew",     spells = { 119582 } },
            { name = "Celestial Infusion", spells = { 1241059 } },
        },
        encounters = {
            [3492] = { name = "Ula'tek", window = 6, values = {
                { 50.7, 52.6, 55.1 }, { 11.2, 11.5, 12.0 }, { 10.7, 11.3, 11.6 }, { 8.7, 9.1, 10.0 }, { 8.4, 9.2, 10.2 }, { 5.5, 6.7, 7.9 }, { 1.2, 1.5, 1.6 } } },
            [3470] = { name = "Nek'zali the Soulcoiler", window = 6, values = {
                { 58.6, 61.6, 63.0 }, { 12.2, 12.9, 13.5 }, { 11.9, 12.3, 13.1 }, { 10.6, 11.5, 12.3 }, { 10.4, 11.6, 12.4 }, { 6.2, 7.3, 7.9 }, { 1.4, 1.6, 1.9 } } },
            [3445] = { name = "Entombed Sentinels", window = 6, values = {
                { 56.1, 58.5, 61.2 }, { 11.5, 12.2, 13.4 }, { 11.2, 11.9, 12.8 }, { 9.4, 10.6, 11.2 }, { 9.6, 10.5, 11.7 }, { 6.8, 7.6, 8.4 }, { 1.3, 1.5, 1.8 } } },
            [3455] = { name = "Vashnik the Malignant", window = 6, values = {
                { 61.4, 62.6, 64.7 }, { 12.6, 13.3, 14.1 }, { 12.4, 12.9, 13.7 }, { 10.5, 11.3, 12.2 }, { 9.6, 11.1, 12.4 }, { 7.3, 8.1, 8.9 }, { 1.6, 1.8, 2.0 } } },
            [3497] = { name = "The Lost Explorers", window = 6, values = {
                { 58.4, 60.9, 62.5 }, { 11.9, 13.1, 14.3 }, { 11.4, 12.5, 13.6 }, { 9.4, 10.8, 11.9 }, { 9.2, 10.4, 12.2 }, { 5.9, 7.8, 8.9 }, { 1.5, 1.8, 2.0 } } },
            [3420] = { name = "Sszorak", window = 6, values = {
                { 60.9, 62.8, 64.1 }, { 12.0, 13.0, 13.7 }, { 11.8, 12.9, 13.6 }, { 11.1, 11.9, 12.6 }, { 10.2, 11.6, 12.5 }, { 7.1, 8.1, 8.9 }, { 1.7, 1.8, 2.0 } } },
            [3421] = { name = "The Twin Fangs", window = 6, values = {
                { 60.9, 63.3, 64.3 }, { 12.5, 13.1, 13.6 }, { 11.8, 12.9, 13.6 }, { 10.9, 11.7, 12.7 }, { 10.2, 11.5, 12.1 }, { 6.4, 8.0, 8.8 }, { 1.6, 1.8, 2.0 } } },
            [3429] = { name = "The Coiled Altar", window = 6, values = {
                { 57.6, 58.8, 61.1 }, { 12.0, 12.4, 13.1 }, { 11.5, 12.0, 12.8 }, { 10.4, 11.1, 11.8 }, { 10.4, 11.2, 11.7 }, { 5.6, 7.2, 8.1 }, { 1.4, 1.5, 1.8 } } },
            [3379] = { name = "Nymrissa Wavecaller", window = 5, values = {
                { 55.4, 59.0, 61.4 }, { 11.9, 13.0, 13.7 }, { 11.6, 12.7, 13.3 }, { 8.9, 10.8, 11.4 }, { 9.4, 10.7, 11.9 }, { 5.0, 6.1, 7.5 }, { 1.4, 1.8, 2.0 } } },
        },
        overall = { name = "all heroic bosses", window = 6, values = {
            { 56.8, 60.5, 62.7 }, { 11.9, 12.7, 13.5 }, { 11.5, 12.3, 13.3 }, { 9.7, 11.0, 12.0 }, { 9.5, 10.8, 12.0 }, { 5.9, 7.5, 8.4 }, { 1.4, 1.7, 1.9 } } },
        dungeons = {
            [2993] = { name = "Altar of Fangs", values = {
                { 59.1, 61.4, 62.9 }, { 11.7, 12.1, 12.3 }, { 10.8, 11.5, 11.9 }, { 11.0, 11.9, 12.4 }, { 11.1, 11.7, 12.1 }, { 7.6, 8.6, 9.0 }, { 2.4, 2.5, 2.6 } } },
            [2825] = { name = "Den of Nalorakk", values = {
                { 58.6, 59.8, 61.8 }, { 11.5, 12.0, 12.2 }, { 10.7, 11.4, 11.9 }, { 10.9, 11.3, 11.8 }, { 10.7, 11.2, 11.9 }, { 7.8, 8.5, 9.2 }, { 2.3, 2.5, 2.7 } } },
            [1762] = { name = "Kings' Rest", values = {
                { 59.2, 61.4, 62.5 }, { 11.5, 11.8, 12.1 }, { 11.1, 11.5, 11.9 }, { 11.9, 12.2, 12.7 }, { 11.9, 12.2, 12.5 }, { 7.1, 8.0, 8.5 }, { 2.2, 2.4, 2.5 } } },
            [2813] = { name = "Murder Row", values = {
                { 60.7, 62.5, 64.1 }, { 11.8, 12.1, 12.4 }, { 11.1, 11.5, 11.9 }, { 11.3, 11.7, 12.4 }, { 11.1, 11.7, 12.2 }, { 8.4, 9.4, 10.0 }, { 2.5, 2.7, 2.9 } } },
            [2521] = { name = "Ruby Life Pools", values = {
                { 60.9, 62.8, 64.1 }, { 11.8, 12.3, 12.5 }, { 11.2, 11.6, 12.0 }, { 11.6, 11.9, 12.4 }, { 11.6, 12.0, 12.4 }, { 8.5, 9.2, 9.8 }, { 2.6, 2.8, 2.9 } } },
            [1877] = { name = "Temple of Sethraliss", values = {
                { 58.6, 60.1, 61.3 }, { 11.6, 11.9, 12.2 }, { 11.0, 11.3, 11.7 }, { 11.1, 11.3, 11.9 }, { 10.9, 11.3, 11.9 }, { 7.7, 8.2, 8.9 }, { 2.4, 2.5, 2.6 } } },
            [2859] = { name = "The Blinding Vale", values = {
                { 61.9, 63.0, 63.8 }, { 12.0, 12.3, 12.4 }, { 11.2, 11.7, 12.0 }, { 11.7, 12.2, 12.4 }, { 11.7, 12.1, 12.4 }, { 7.9, 9.0, 9.3 }, { 2.5, 2.6, 2.8 } } },
            [2923] = { name = "Voidscar Arena", values = {
                { 59.2, 61.9, 63.1 }, { 11.8, 12.1, 12.4 }, { 10.8, 11.6, 11.9 }, { 11.4, 11.9, 12.2 }, { 11.3, 11.6, 11.9 }, { 7.8, 8.4, 9.4 }, { 2.5, 2.7, 2.9 } } },
        },
        -- Dummies with /ob mode mythic: all 320 runs together.
        dungeonOverall = { name = "all M+ dungeons", values = {
            { 59.4, 61.5, 63.1 }, { 11.6, 12.0, 12.3 }, { 11.0, 11.5, 11.9 }, { 11.2, 11.8, 12.3 }, { 11.1, 11.8, 12.2 }, { 7.8, 8.5, 9.3 }, { 2.4, 2.6, 2.8 } } },
    },

    -- /ob bars: role for role on the keys your other tanks use (binds are
    -- account-wide): Blackout Kick on 1, Breath of Fire on 2, Keg Smash
    -- (most pressed) on 3, Tiger Palm on 4, Chi Burst on 5, Niuzao on Q,
    -- Exploding Keg at the cursor on G (Spinning Crane Kick without it),
    -- Black Ox Brew on E, Touch of Death on R, Fortifying Brew on Shift-1,
    -- Purifying Brew on ` (your active mitigation), Celestial Infusion on
    -- Shift-`, Provoke on Shift-F (the taunt key on every tank), Tiger's
    -- Lust on X. Interrupt Shift-E, stun Shift-Q, Roll on F. One layout for
    -- raid and M+.
    barLayout = {
        { slot = 1,  key = "1",       spellId = 205523, note = "Blackout Kick: on cooldown, Tiger Palm after it (Blackout Combo)" },
        { slot = 2,  key = "2",       spellId = 115181, note = "Breath of Fire: on cooldown (~12 a minute)" },
        { slot = 3,  key = "3",       spellId = 121253, note = "Keg Smash: most pressed, don't sit on charges" },
        { slot = 4,  key = "4",       spellId = 100780, note = "Tiger Palm: spends Blackout Combo, filler" },
        { slot = 5,  key = "5",       spellId = 123986, note = "Chi Burst: on cooldown (~37s)" },
        { slot = 6,  key = "Q",       spellId = 132578, note = "Invoke Niuzao: with trinket (~every 97s raid, 130s M+)" },
        { slot = 7,  key = "G",       macro = { name = "OB KegBM", spells = { 325153, 322729 }, cursor = { 325153 } },
          note = "Exploding Keg at your cursor (~65s), press again for Empty the Cellar; Spinning Crane Kick without it" },
        { slot = 8,  key = "E",       spellId = 115399, note = "Black Ox Brew: refills brews (~70s)" },
        { slot = 67, key = "R",       spellId = 322109, note = "Touch of Death: execute" },
        { slot = 61, key = "Shift-1", spellId = 115203, note = "Fortifying Brew: your planned defensive" },
        { slot = 62, key = "Shift-2", spellId = 322101, note = "Expel Harm: self-heal (95% of top M+ runs)" },
        { slot = 63, key = "Shift-3", macro = { name = "OB DetoxBM", spells = { 218164 }, mouseover = true },
          note = "Detox (mouseover): poison and disease" },
        { slot = 64, key = "Shift-4", spellId = 115078, note = "Paralysis (M+)" },
        { slot = 65, key = "Shift-5", spellId = 116844, note = "Ring of Peace (all top M+ runs)" },
        { slot = 66, key = "Shift-Q", spellId = 119381, note = "Leg Sweep: stun a pack" },
        { slot = 50, key = "Shift-E", spellId = 116705, note = "Spear Hand Strike: interrupt" },
        { slot = 71, key = "Shift-F", spellId = 115546, note = "Provoke: taunt" },
        { slot = 70, key = "F",       spellId = 109132, note = "Roll: movement" },
        { slot = 12, key = "X",       spellId = 116841, note = "Tiger's Lust: movement, breaks roots" },
        { slot = 55, key = "`",       spellId = 119582, note = "Purifying Brew: active mitigation (~8 a minute)" },
        { slot = 56, key = "Shift-`", spellId = 1241059, alt = { 322507 }, note = "Celestial Infusion: absorb, after purifies" },
    },

    -- The movable cheat sheet (/ob sheet). Method 12.1.5: Shado-Pan (raid)
    -- when you know Flurry Strikes, Master of Harmony (M+) otherwise.
    rotationSheet = {
        { title = "Opener (Shado-Pan)", known = { 450615 }, lines = {
            { spellId = 123986, text = "Chi Burst 2s before the pull" },
            { spellId = 205523, text = "Blackout Kick, Invoke Niuzao (trinket)" },
            { spellId = 115181, text = "Breath of Fire, Keg Smash, x2" },
            { spellId = 325153, text = "Exploding Keg, then Keg Smash / Breath of Fire x2" },
        } },
        { title = "Opener (Master of Harmony)", unknown = { 450615 }, lines = {
            { spellId = 123986, text = "Chi Burst 2s before the pull" },
            { spellId = 205523, text = "Blackout Kick, Invoke Niuzao (trinket)" },
            { spellId = 1241059, text = "Celestial Infusion, Tiger Palm" },
            { spellId = 115181, text = "Breath of Fire (Charred Passions), Keg Smash" },
        } },
        { title = "Priority", lines = {
            { spellId = 205523, text = "Blackout Kick for Blackout Combo" },
            { spellId = 123986, text = "Chi Burst, Invoke Niuzao" },
            { spellId = 100780, text = "Tiger Palm to spend Blackout Combo" },
            { spellId = 121253, text = "Keg Smash, Breath of Fire" },
            { spellId = 325153, text = "Exploding Keg (raid), Tiger Palm" },
            { spellId = 322729, text = "AoE: Spinning Crane Kick in place of Tiger Palm" },
        } },
        { title = "Niuzao (Shado-Pan)", known = { 450615 }, lines = {
            { spellId = 115181, text = "Breath of Fire every chance: 6 in 25s" },
            { spellId = 121253, text = "Keg Smash to reset it, Blackout Kick between" },
            { spellId = 115203, text = "Brews (Fortifying, Purifying, Infusion) give free Keg Smashes" },
        } },
        { title = "Defensives", lines = {
            { spellId = 119582, text = "Purifying Brew in Moderate/Heavy Stagger, don't cap charges" },
            { spellId = 1241059, text = "Celestial Infusion after purifies (Purified Chi)" },
            { spellId = 115399, text = "Black Ox Brew when brews are spent" },
        } },
    },

    -- Shado-Pan (Flurry Strikes) is the raid build, Master of Harmony
    -- (Aspect of Harmony) the M+ one.
    contentTalents = { raid = { 450615 }, dungeon = { 450508 } },

    -- Stats: Method: Crit = Versatility > Mastery >> Haste.
    statPriority = { CRIT = 1, VERS = 1, MASTERY = 3, HASTE = 4 },

    -- Key Layout page. st / aoe tier: 1 = core (best keys), 2 = regular,
    -- 3 = cooldown, nil = unused.
    keyLayout = {
        { spellId = 121253, st = 1, aoe = 1, note = "Most pressed" },
        { spellId = 115181, st = 1, aoe = 1, note = "On cooldown" },
        { spellId = 205523, st = 1, aoe = 1, note = "Blackout Combo" },
        { spellId = 100780, st = 1, aoe = 2, note = "After Blackout Kick" },
        { spellId = 119582, st = 1, aoe = 1, note = "Active mitigation" },
        { spellId = 1241059, st = 2, aoe = 2, note = "After purifies" },
        { spellId = 123986, st = 2, aoe = 2, note = "Every ~37s" },
        { spellId = 325153, st = 2, aoe = 2, note = "Raid, every ~65s" },
        { spellId = 322729, aoe = 2, note = "Packs" },
        { spellId = 115399, st = 3, aoe = 3, note = "Every ~70s" },
        { spellId = 132578, st = 3, aoe = 3, note = "Every ~97-130s" },
        { spellId = 116705, st = 2, aoe = 2, note = "Interrupt" },
    },
})
