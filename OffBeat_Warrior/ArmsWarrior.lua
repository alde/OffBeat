local OffBeat = _G.OffBeat

-- Arms Warrior, Method 12.1.5 (Danwarr), checked against the top 40
-- heroic parses on every Venomous Abyss boss (360) and the top 40 ranked
-- runs per Season 2 dungeon (+23-24, 320 runs; Warcraft Logs, Nov 2026).
-- Spell IDs and durations from Wowhead. Every one of them plays Slayer;
-- Method's Colossus builds are covered by the sheet (Colossus when you
-- know Demolish), and talents you don't have are ignored.
--
-- Where the top players part from Method: Rend is gone (10 of 360 raid
-- parses cast it), Execute is the Massacre one (281000) for all of them,
-- and Colossus Smash and Bladestorm both come every ~30s, Avatar every
-- ~60s with every other Colossus Smash (always within 3s of one, either
-- order). Bladestorm follows Colossus Smash ~2.6s later.
--
-- Priority: Avatar with Colossus Smash, Bladestorm, Execute at 2 Sudden
-- Death, Heroic Strike (Master of Warfare), Mortal Strike, Execute at 1
-- Sudden Death, Overpower, Slam. Execute phase (Executioner's Precision):
-- Mortal Strike at 2 stacks, Execute above 40 Rage, Overpower below.
OffBeat:RegisterProfile({
    meta = {
        name = "Arms Warrior",
        specId = 71,
        version = 2,
        author = "OffBeat Defaults",
        source = "Method 12.1.5 + top 40 heroic parses per boss / ranked runs per dungeon (Nov 2026)",
    },

    -- What the top players press (IDs as logged), plus Method's Colossus
    -- and Rend for those who play them.
    rotationSpells = {
        { spellId = 12294 },   -- Mortal Strike
        { spellId = 7384 },    -- Overpower
        { spellId = 281000 },  -- Execute (Massacre; every top player)
        { spellId = 163201 },  -- Execute (without Massacre)
        { spellId = 1464 },    -- Slam
        { spellId = 1269383 }, -- Heroic Strike (Master of Warfare)
        { spellId = 845 },     -- Cleave
        { spellId = 260708 },  -- Sweeping Strikes
        { spellId = 167105 },  -- Colossus Smash
        { spellId = 262161 },  -- Warbreaker
        { spellId = 107574 },  -- Avatar
        { spellId = 446035 },  -- Bladestorm (the ID it's cast as in logs)
        { spellId = 772 },     -- Rend
        { spellId = 436358 },  -- Demolish (Colossus)
    },

    -- Procs and stacks Method plays around. 12.1 hides them in combat, so
    -- these show out of combat and whenever the game lets them through.
    trackedAuras = {
        { spellId = 52437,   name = "Sudden Death",            baseDuration = 12, stacks = true },
        { spellId = 1269391, name = "Heroic Strike",           baseDuration = 15, stacks = false },
        { spellId = 386631,  name = "Battlelord",              baseDuration = 8,  stacks = false },
        { spellId = 386633,  name = "Executioner's Precision", baseDuration = 30, stacks = true },
        { spellId = 260708,  name = "Sweeping Strikes",        baseDuration = 30, stacks = true },
        { spellId = 107574,  name = "Avatar",                  baseDuration = 20, stacks = false },
    },

    keyCooldown = {
        spellId = 107574,
        name = "Avatar",
        duration = 20,
    },

    failNudges = {
        { error = "range", spells = { 12294, 7384, 163201, 281000, 1464, 1269383 }, name = "Melee out of range",
          text = "Out of range: Charge back in (20 Rage) or Heroic Leap" },
    },

    -- Countdown to Avatar: it goes with Colossus Smash, and Bladestorm
    -- follows. Cooldowns as the top players use them: Avatar every ~60s,
    -- Colossus Smash and Bladestorm every ~30s (raid medians).
    prep = {
        spellId = 107574, name = "Avatar", cooldown = 60, lead = 5,
        hint = "Avatar and Colossus Smash together, then Bladestorm",
        checks = {
            { name = "Colossus Smash", ready = 167105, cooldown = 30 },
            { name = "Bladestorm",     ready = 446035, cooldown = 30 },
        },
    },

    -- On cooldown for every top player (Method: "free to use" with Anger
    -- Management).
    idleCooldowns = {
        { spellId = 167105, name = "Colossus Smash" },
        { spellId = 107574, name = "Avatar" },
        { spellId = 446035, name = "Bladestorm" },
    },

    procTracking = {
        { procAura = 52437,   consumeSpells = { 163201, 281000 }, window = 0.5, name = "Sudden Death" },
        { procAura = 1269391, consumeSpells = { 1269383 },        window = 0.5, name = "Heroic Strike" },
        { procAura = 386631,  consumeSpells = { 12294 },          window = 0.5, name = "Battlelord" },
    },

    -- Coaching: Colossus Smash (10s, +30% damage taken). In it the top
    -- players press 5 Mortal Strikes in raid (median on six bosses, 6 on
    -- three; Battlelord resets do it) and 6 Mortal Strike + Cleave in M+
    -- (every dungeon), with Bladestorm (79% of raid windows). No setup
    -- check: Method's "Rend up" isn't what they do.
    windows = {
        {
            name = "Colossus Smash (raid)",
            trigger = 167105,
            duration = 10,
            content = "raid",
            note = "Avatar with every other one, Bladestorm right after, then Mortal Strike on every "
                .. "Battlelord reset. Top players: 5 Mortal Strikes.",
            goals = {
                { name = "Mortal Strike", spells = { 12294 }, min = 5 },
                { name = "Bladestorm", spells = { 446035 }, min = 1 },
            },
        },
        {
            name = "Colossus Smash (M+)",
            trigger = 167105,
            duration = 10,
            content = "dungeon",
            note = "Sweeping Strikes or Cleave on packs, Bladestorm, Mortal Strike on the priority target. "
                .. "Top players: 6 Mortal Strike + Cleave.",
            goals = {
                { name = "Mortal Strike / Cleave", spells = { 12294, 845 }, min = 6 },
                { name = "Bladestorm", spells = { 446035 }, min = 1 },
            },
        },
    },

    -- Per-boss top-parse cast rates (casts per minute), { low, median, high }
    -- across the top 40 heroic parses (low/high = middle half); values follow
    -- the order of rates. window = median Mortal Strikes per Colossus Smash
    -- (raid), Mortal Strike + Cleave (dungeons). Dungeons (by instance ID):
    -- the top 40 ranked runs, per minute in combat (Warcraft Logs' pulls).
    benchmarks = {
        source = "top 40 heroic parses per boss, top 40 ranked runs per dungeon (Warcraft Logs, Nov 2026)",
        rates = {
            { name = "Rotation casts", all = true },
            { name = "Mortal Strike",  spells = { 12294 } },
            { name = "Execute",        spells = { 281000, 163201 } },
            { name = "Overpower",      spells = { 7384 } },
            { name = "Heroic Strike",  spells = { 1269383 } },
            { name = "Cleave",         spells = { 845 } },
            { name = "Colossus Smash / Bladestorm", spells = { 167105, 262161, 446035 } },
        },
        encounters = {
            [3492] = { name = "Ula'tek", window = 5, values = {
                { 51.2, 51.9, 52.9 }, { 15.2, 15.9, 16.5 }, { 11.9, 12.8, 13.7 }, { 6.1, 7.2, 8.0 }, { 4.2, 4.7, 5.1 }, { 3.8, 4.4, 5.0 }, { 3.3, 3.5, 3.6 } } },
            [3470] = { name = "Nek'zali the Soulcoiler", window = 6, values = {
                { 59.5, 60.6, 61.2 }, { 19.3, 20.1, 20.6 }, { 13.8, 14.5, 15.4 }, { 7.1, 8.0, 8.4 }, { 5.9, 6.2, 6.6 }, { 2.9, 3.1, 3.8 }, { 4.2, 4.4, 4.4 } } },
            [3445] = { name = "Entombed Sentinels", window = 6, values = {
                { 58.1, 59.2, 60.4 }, { 18.1, 18.8, 20.2 }, { 13.3, 14.0, 14.8 }, { 7.0, 8.0, 8.7 }, { 6.2, 6.8, 7.1 }, { 2.7, 3.0, 3.4 }, { 3.9, 4.1, 4.3 } } },
            [3455] = { name = "Vashnik the Malignant", window = 5, values = {
                { 59.5, 60.5, 62.1 }, { 18.6, 19.5, 20.9 }, { 12.9, 13.6, 14.5 }, { 7.7, 9.0, 10.0 }, { 5.1, 5.5, 6.2 }, { 3.3, 4.2, 4.8 }, { 4.0, 4.1, 4.4 } } },
            [3497] = { name = "The Lost Explorers", window = 5, values = {
                { 60.6, 61.4, 62.8 }, { 18.2, 19.3, 19.9 }, { 13.6, 14.3, 15.9 }, { 6.7, 7.9, 8.5 }, { 7.4, 8.0, 8.5 }, { 2.5, 3.2, 3.9 }, { 4.2, 4.3, 4.5 } } },
            [3420] = { name = "Sszorak", window = 6, values = {
                { 61.0, 61.8, 62.6 }, { 19.8, 20.6, 21.0 }, { 14.0, 14.6, 15.5 }, { 7.8, 8.2, 8.8 }, { 6.0, 6.2, 6.6 }, { 2.6, 2.8, 3.0 }, { 4.3, 4.4, 4.5 } } },
            [3421] = { name = "The Twin Fangs", window = 5, values = {
                { 60.0, 61.3, 62.1 }, { 18.8, 19.3, 20.1 }, { 13.2, 14.0, 14.7 }, { 6.7, 7.6, 8.2 }, { 7.9, 8.4, 8.8 }, { 2.6, 2.8, 3.3 }, { 4.1, 4.2, 4.4 } } },
            [3429] = { name = "The Coiled Altar", window = 5, values = {
                { 57.8, 58.6, 60.0 }, { 18.0, 18.5, 19.2 }, { 16.2, 17.3, 18.1 }, { 5.5, 6.4, 7.6 }, { 6.6, 7.0, 7.4 }, { 1.6, 2.1, 2.5 }, { 4.1, 4.1, 4.3 } } },
            [3379] = { name = "Nymrissa Wavecaller", window = 5, values = {
                { 60.6, 61.8, 62.6 }, { 19.5, 20.0, 21.1 }, { 14.0, 14.8, 15.3 }, { 7.4, 8.3, 9.1 }, { 5.8, 6.5, 6.9 }, { 2.8, 3.2, 3.8 }, { 4.3, 4.4, 4.6 } } },
        },
        overall = { name = "all heroic bosses", window = 5, values = {
            { 58.4, 60.5, 62.0 }, { 18.2, 19.4, 20.4 }, { 13.3, 14.3, 15.4 }, { 6.7, 7.9, 8.7 }, { 5.8, 6.5, 7.4 }, { 2.6, 3.0, 3.8 }, { 4.0, 4.3, 4.4 } } },
        dungeons = {
            [2993] = { name = "Altar of Fangs", window = 6, values = {
                { 54.7, 55.3, 56.6 }, { 14.9, 15.8, 16.5 }, { 12.3, 12.8, 13.5 }, { 7.5, 8.3, 8.8 }, { 2.4, 2.5, 2.7 }, { 8.7, 9.1, 9.5 }, { 3.7, 3.8, 3.9 } } },
            [2825] = { name = "Den of Nalorakk", window = 6, values = {
                { 51.4, 53.2, 54.6 }, { 14.2, 14.9, 16.1 }, { 11.7, 12.5, 12.9 }, { 7.0, 7.7, 8.4 }, { 2.4, 2.6, 2.8 }, { 8.1, 8.6, 8.9 }, { 3.4, 3.6, 3.7 } } },
            [1762] = { name = "Kings' Rest", window = 6, values = {
                { 54.3, 55.3, 56.4 }, { 15.7, 16.4, 16.8 }, { 12.1, 12.7, 13.1 }, { 6.8, 7.8, 8.6 }, { 3.8, 4.0, 4.1 }, { 6.9, 7.1, 7.7 }, { 3.7, 3.8, 3.8 } } },
            [2813] = { name = "Murder Row", window = 6, values = {
                { 53.1, 54.6, 55.3 }, { 14.5, 15.3, 15.8 }, { 11.9, 12.5, 12.8 }, { 7.3, 8.1, 8.6 }, { 2.2, 2.5, 2.7 }, { 8.5, 8.8, 9.4 }, { 3.6, 3.7, 3.8 } } },
            [2521] = { name = "Ruby Life Pools", window = 6, values = {
                { 55.7, 56.9, 58.2 }, { 15.2, 16.1, 16.7 }, { 12.1, 12.7, 13.4 }, { 7.6, 8.0, 8.6 }, { 1.7, 2.1, 2.3 }, { 10.6, 10.8, 11.3 }, { 3.8, 3.8, 4.0 } } },
            [1877] = { name = "Temple of Sethraliss", window = 6, values = {
                { 53.7, 54.4, 55.6 }, { 14.5, 15.3, 16.0 }, { 11.7, 12.2, 12.6 }, { 7.7, 8.1, 8.7 }, { 2.0, 2.3, 2.4 }, { 9.1, 9.5, 10.1 }, { 3.6, 3.7, 3.8 } } },
            [2859] = { name = "The Blinding Vale", window = 6, values = {
                { 55.2, 56.5, 57.6 }, { 15.4, 15.9, 16.8 }, { 11.7, 12.3, 13.1 }, { 8.1, 8.6, 9.3 }, { 2.1, 2.3, 2.5 }, { 9.2, 9.6, 10.0 }, { 3.8, 3.9, 3.9 } } },
            [2923] = { name = "Voidscar Arena", window = 6, values = {
                { 53.7, 54.9, 56.8 }, { 15.4, 15.8, 16.8 }, { 12.1, 12.8, 13.2 }, { 7.6, 8.1, 8.5 }, { 2.5, 2.7, 2.9 }, { 8.1, 8.6, 9.0 }, { 3.7, 3.8, 3.9 } } },
        },
        -- Dummies with /ob mode mythic: all 320 runs together.
        dungeonOverall = { name = "all M+ dungeons", window = 6, values = {
            { 54.0, 55.1, 56.6 }, { 14.9, 15.7, 16.5 }, { 11.9, 12.6, 13.1 }, { 7.5, 8.1, 8.7 }, { 2.2, 2.5, 2.8 }, { 8.3, 9.0, 9.8 }, { 3.6, 3.8, 3.9 } } },
    },

    -- /ob bars: role for role on the keys your other melee specs use
    -- (binds are account-wide): Mortal Strike on 1, Cleave (AoE) on 2,
    -- Overpower on 3, Execute on 4, Slam (Heroic Strike) on 5, Colossus
    -- Smash on Q, Bladestorm on G (right after it), Sweeping Strikes on E,
    -- Shockwave on R, Avatar on X. Interrupt Shift-E, Berserker Rage
    -- Meta-E and Wrecking Throw F11 (as on Prot), stun Shift-Q,
    -- defensives on ` / Shift-`,
    -- Impending Victory on Shift-5 (Blood's
    -- self-heal spot), Heroic Leap on F, Charge on Shift-1 and Heroic
    -- Throw on Shift-F (as on Prot). One layout for raid and M+: the top
    -- players press the same buttons.
    barLayout = {
        { slot = 1,  key = "1",       spellId = 12294,  note = "Mortal Strike: most pressed (~19 a minute in raid)" },
        { slot = 2,  key = "2",       spellId = 845,    note = "Cleave: AoE, ~9 a minute in M+" },
        { slot = 3,  key = "3",       spellId = 7384,   note = "Overpower: buffs the next Mortal Strike" },
        { slot = 4,  key = "4",       spellId = 281000, alt = { 163201 }, note = "Execute: Sudden Death procs, and below 35% (Massacre)" },
        { slot = 5,  key = "5",       spellId = 1464,   note = "Slam: filler, becomes Heroic Strike (Master of Warfare)" },
        { slot = 6,  key = "Q",       spellId = 167105, alt = { 262161 }, note = "Colossus Smash: every ~30s, with Avatar every other one" },
        { slot = 7,  key = "G",       spellId = 446035, alt = { 227847 }, note = "Bladestorm: right after Colossus Smash (~2.6s)" },
        { slot = 8,  key = "E",       spellId = 260708, note = "Sweeping Strikes: 2+ targets" },
        { slot = 67, key = "R",       spellId = 46968,  note = "Shockwave: stun a pack (91% of top M+ runs)" },
        { slot = 12, key = "X",       spellId = 107574, note = "Avatar: every ~60s, pressed with Colossus Smash" },
        { slot = 62, key = "Shift-2", spellId = 436358, note = "Demolish (Colossus): after Mortal Strike, at 5 Colossal Might" },
        { slot = 63, key = "Shift-3", spellId = 23920,  note = "Spell Reflection: 20% magic damage reduction, reflects casts" },
        { slot = 64, key = "Shift-4", macro = { name = "OB Intervene", spells = { 3411 }, mouseover = true },
          note = "Intervene (mouseover)" },
        { slot = 66, key = "Shift-Q", spellId = 107570, note = "Storm Bolt: stun" },
        { slot = 50, key = "Shift-E", spellId = 6552,   note = "Pummel: interrupt" },
        { slot = 53, key = "Meta-E",  spellId = 18499,  note = "Berserker Rage: breaks fear, sap and incapacitate" },
        { slot = 59, key = "F11",     macro = { name = "OB Wrecking", spells = { 384110 }, alt = { 64382 }, mouseover = "harm" },
          note = "Wrecking Throw (Shattering Throw): breaks shields; enemy mouseover, else target" },
        { slot = 70, key = "F",       spellId = 6544,   note = "Heroic Leap: movement" },
        { slot = 71, key = "Shift-F", spellId = 57755,  note = "Heroic Throw: ranged pull or tap" },
        { slot = 61, key = "Shift-1", macro = { name = "OB Charge", spells = { 198304, 100 }, mouseover = { 198304 } },
          note = "Intercept on a friendly mouseover if you know it, else Charge: back in, 20 Rage (Charge weaving)" },
        { slot = 65, key = "Shift-5", spellId = 202168, note = "Impending Victory: 30% self-heal, 25s (Method: use it often)" },
        { slot = 55, key = "`",       spellId = 118038, note = "Die by the Sword: defensive" },
        { slot = 56, key = "Shift-`", spellId = 97462,  note = "Rallying Cry: raid / group defensive" },
    },

    -- The movable cheat sheet (/ob sheet). Method 12.1.5 as the top
    -- players play it (Slayer); Colossus when you know Demolish.
    rotationSheet = {
        { title = "Opener (Slayer)", unknown = { 436358 }, lines = {
            { spellId = 100,    text = "Charge, Cleave on packs" },
            { spellId = 167105, text = "Colossus Smash + Avatar, Execute" },
            { spellId = 446035, text = "Bladestorm" },
        } },
        { title = "Opener (Colossus)", known = { 436358 }, lines = {
            { spellId = 100,    text = "Charge, Rend (Cleave on packs)" },
            { spellId = 107574, text = "Avatar + Colossus Smash" },
            { spellId = 436358, text = "Mortal Strike, then Demolish" },
        } },
        { title = "Single target", lines = {
            { spellId = 167105,  text = "Colossus Smash (+ Avatar every other one), Bladestorm" },
            { spellId = 281000,  text = "Execute at 2 Sudden Death" },
            { spellId = 1269383, text = "Heroic Strike when Slam turns into it" },
            { spellId = 12294,   text = "Mortal Strike (5 per Colossus Smash), then Execute at 1 Sudden Death" },
            { spellId = 7384,    text = "Overpower, Slam" },
        } },
        { title = "Execute (Executioner's Precision)", lines = {
            { spellId = 1269383, text = "Heroic Strike, Colossus Smash" },
            { spellId = 281000,  text = "Execute at 2 Sudden Death or 4 Executioner" },
            { spellId = 12294,   text = "Mortal Strike at 2 Executioner's Precision" },
            { spellId = 7384,    text = "Execute at 1 Sudden Death or 40+ Rage, else Overpower" },
        } },
        { title = "AoE and M+", lines = {
            { spellId = 260708, text = "Sweeping Strikes on 2 targets" },
            { spellId = 845,    text = "Cleave on packs (~9 a minute in M+)" },
            { spellId = 446035, text = "Bladestorm after Colossus Smash" },
        } },
        { title = "Rage", lines = {
            { spellId = 100, text = "Short on Rage: Charge weave (run out, Charge back for 20)" },
            { text = "Don't delay auto attacks for it: they're most of your Rage" },
        } },
    },

    -- Stats: Method: Crit > Haste > Mastery > Versatility.
    statPriority = { CRIT = 1, HASTE = 2, MASTERY = 3, VERS = 4 },

    -- Key Layout page. st / aoe tier: 1 = core (best keys), 2 = regular,
    -- 3 = cooldown, nil = unused.
    keyLayout = {
        { spellId = 12294,   st = 1, aoe = 1, note = "Most pressed" },
        { spellId = 281000,  st = 1, aoe = 1, alt = { 163201 }, note = "Sudden Death, execute phase" },
        { spellId = 7384,    st = 1, aoe = 2, note = "Below 40 Rage in execute" },
        { spellId = 1464,    st = 1, aoe = 2, note = "Filler, becomes Heroic Strike" },
        { spellId = 845,     st = 2, aoe = 1, note = "Packs (~9 a minute in M+)" },
        { spellId = 260708,  st = 2, aoe = 1, note = "2+ targets" },
        { spellId = 167105,  st = 2, aoe = 2, alt = { 262161 }, note = "Every ~30s" },
        { spellId = 446035,  st = 2, aoe = 2, alt = { 227847 }, note = "Every ~30s, after Colossus Smash" },
        { spellId = 436358,  st = 2, aoe = 2, note = "Colossus only" },
        { spellId = 107574,  st = 3, aoe = 3, note = "Every ~60s, with Colossus Smash" },
        { spellId = 6552,    st = 2, aoe = 2, note = "Interrupt" },
    },
})
