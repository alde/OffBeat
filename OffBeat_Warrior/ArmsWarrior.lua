local OffBeat = _G.OffBeat

-- Arms Warrior, Method 12.1.5 (Danwarr), spell IDs and durations from
-- Wowhead. Both hero trees are played (Method has single-target, cleave
-- and AoE builds for each): Slayer and Colossus. Talents you don't have
-- are ignored, and the sheet follows your tree (Colossus when you know
-- Demolish).
--
-- No top-log numbers yet: no benchmarks, and the window goal is what the
-- cooldowns allow rather than a top players' median.
--
-- Priority: Rend up, Avatar, Colossus Smash, Execute at 2 Sudden Death,
-- Heroic Strike (Master of Warfare), Mortal Strike, Execute at 1 Sudden
-- Death, Overpower, Slam. Execute phase (Executioner's Precision): Mortal
-- Strike at 2 stacks, Execute above 40 Rage, Overpower below.
OffBeat:RegisterProfile({
    meta = {
        name = "Arms Warrior",
        specId = 71,
        version = 1,
        author = "OffBeat Defaults",
        source = "Method 12.1.5 (Danwarr), Wowhead",
    },

    rotationSpells = {
        { spellId = 12294 },   -- Mortal Strike
        { spellId = 7384 },    -- Overpower
        { spellId = 163201 },  -- Execute
        { spellId = 281000 },  -- Execute (Massacre, below 35%)
        { spellId = 1464 },    -- Slam
        { spellId = 1269383 }, -- Heroic Strike (Master of Warfare)
        { spellId = 772 },     -- Rend
        { spellId = 845 },     -- Cleave
        { spellId = 260708 },  -- Sweeping Strikes
        { spellId = 167105 },  -- Colossus Smash
        { spellId = 262161 },  -- Warbreaker
        { spellId = 107574 },  -- Avatar
        { spellId = 227847 },  -- Bladestorm
        { spellId = 436358 },  -- Demolish (Colossus)
    },

    -- Procs and stacks Method plays around. 12.1 hides them in combat, so
    -- these show out of combat and whenever the game lets them through.
    trackedAuras = {
        { spellId = 52437,   name = "Sudden Death",            baseDuration = 12, stacks = true },
        { spellId = 1269391, name = "Heroic Strike",           baseDuration = 15, stacks = false },
        { spellId = 386631,  name = "Battlelord",              baseDuration = 8,  stacks = false },
        { spellId = 386633,  name = "Executioner's Precision", baseDuration = 30, stacks = true },
        { spellId = 440989,  name = "Colossal Might",          baseDuration = 24, stacks = true },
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

    -- Countdown to Avatar. Method's openers: Colossus goes Avatar +
    -- Colossus Smash, then Mortal Strike and Demolish; Slayer Colossus
    -- Smash, then Avatar + Execute. A check for a spell you don't know is
    -- hidden (Slayer has no Demolish).
    prep = {
        spellId = 107574, name = "Avatar", cooldown = 90, lead = 5,
        hint = "Rend up; Avatar with Colossus Smash, then Mortal Strike / Execute",
        checks = {
            { name = "Colossus Smash", ready = 167105, cooldown = 45 },
            { name = "Demolish",       ready = 436358, cooldown = 30 },
        },
    },

    -- Method: thanks to Anger Management the cooldowns are "quite free to
    -- use", send them on cooldown unless a burst is a few seconds away.
    idleCooldowns = {
        { spellId = 167105, name = "Colossus Smash" },
        { spellId = 107574, name = "Avatar" },
        { spellId = 227847, name = "Bladestorm" },
        { spellId = 436358, name = "Demolish" },
    },

    procTracking = {
        { procAura = 52437,   consumeSpells = { 163201, 281000 }, window = 0.5, name = "Sudden Death" },
        { procAura = 1269391, consumeSpells = { 1269383 },        window = 0.5, name = "Heroic Strike" },
        { procAura = 386631,  consumeSpells = { 12294 },          window = 0.5, name = "Battlelord" },
    },

    -- Coaching: Colossus Smash (10s, +30% damage taken). Mortal Strike's
    -- 6s cooldown fits 2 in the window (Battlelord resets add more); in M+
    -- Cleave (4.5s) counts too. Method keeps Rend up on the boss in raid;
    -- in M+ Cleave spreads it, so the setup check is raid only.
    windows = {
        {
            name = "Colossus Smash (raid)",
            trigger = 167105,
            duration = 10,
            content = "raid",
            note = "Rend up first. Inside: Execute on Sudden Death, Heroic Strike, Mortal Strike on cooldown.",
            -- Rend lasts 15s.
            setup = {
                { name = "Rend up", when = { recent = 772, within = 15 } },
            },
            goals = {
                { name = "Mortal Strike", spells = { 12294 }, min = 2 },
            },
        },
        {
            name = "Colossus Smash (M+)",
            trigger = 167105,
            duration = 10,
            content = "dungeon",
            note = "Sweeping Strikes or Cleave (spreads Rend) on packs, Mortal Strike on the priority target.",
            goals = {
                { name = "Mortal Strike / Cleave", spells = { 12294, 845 }, min = 2 },
            },
        },
    },

    -- /ob bars: role for role on the keys your other melee specs use
    -- (binds are account-wide): Mortal Strike on 1, Cleave (AoE) on 2,
    -- Overpower on 3, Execute on 4, Slam (Heroic Strike) on 5, Colossus
    -- Smash on Q, Rend on G, Sweeping Strikes on E, Demolish on R, Avatar
    -- and Bladestorm on Shift-1 / Shift-2. Interrupt Shift-E, stun Shift-Q,
    -- defensives on ` / Shift-`, Heroic Leap on F, Charge on Shift-F.
    barLayout = {
        { slot = 1,  key = "1",       spellId = 12294,  note = "Mortal Strike: on cooldown, at 2 Executioner's Precision in execute" },
        { slot = 2,  key = "2",       spellId = 845,    note = "Cleave: AoE, spreads Rend if talented" },
        { slot = 3,  key = "3",       spellId = 7384,   note = "Overpower: buffs the next Mortal Strike" },
        { slot = 4,  key = "4",       spellId = 163201, alt = { 281000 }, note = "Execute: Sudden Death procs, and below 20% (35% with Massacre)" },
        { slot = 5,  key = "5",       spellId = 1464,   note = "Slam: filler, becomes Heroic Strike (Master of Warfare)" },
        { slot = 6,  key = "Q",       spellId = 167105, alt = { 262161 }, note = "Colossus Smash: on cooldown (45s)" },
        { slot = 7,  key = "G",       spellId = 772,    note = "Rend: keep it up" },
        { slot = 8,  key = "E",       spellId = 260708, note = "Sweeping Strikes: 2+ targets" },
        { slot = 67, key = "R",       spellId = 436358, note = "Demolish (Colossus): after Mortal Strike, at 5 Colossal Might" },
        { slot = 61, key = "Shift-1", spellId = 107574, note = "Avatar: on cooldown (90s), with Colossus Smash" },
        { slot = 62, key = "Shift-2", spellId = 227847, note = "Bladestorm: Slayer opener after Avatar, AoE" },
        { slot = 63, key = "Shift-3", spellId = 23920,  note = "Spell Reflection: 20% magic damage reduction, reflects casts" },
        { slot = 64, key = "Shift-4", macro = { name = "OB Intervene", spells = { 3411 }, mouseover = true },
          note = "Intervene (mouseover)" },
        { slot = 66, key = "Shift-Q", spellId = 107570, note = "Storm Bolt: stun" },
        { slot = 50, key = "Shift-E", spellId = 6552,   note = "Pummel: interrupt" },
        { slot = 70, key = "F",       spellId = 6544,   note = "Heroic Leap: movement" },
        { slot = 71, key = "Shift-F", spellId = 100,    note = "Charge: back in, 20 Rage (Charge weaving)" },
        { slot = 12, key = "X",       spellId = 202168, note = "Impending Victory: 30% self-heal, 25s" },
        { slot = 55, key = "`",       spellId = 118038, note = "Die by the Sword: defensive" },
        { slot = 56, key = "Shift-`", spellId = 97462,  note = "Rallying Cry: raid / group defensive" },
    },

    -- The movable cheat sheet (/ob sheet). Method 12.1.5, one sheet per
    -- hero tree (Colossus when you know Demolish).
    rotationSheet = {
        { title = "Opener (Slayer)", unknown = { 436358 }, lines = {
            { spellId = 100,    text = "Charge, Rend (Cleave on packs)" },
            { spellId = 167105, text = "Colossus Smash" },
            { spellId = 107574, text = "Avatar + Execute, then Bladestorm" },
        } },
        { title = "Opener (Colossus)", known = { 436358 }, lines = {
            { spellId = 100,    text = "Charge, Rend (Cleave on packs)" },
            { spellId = 107574, text = "Avatar + Colossus Smash" },
            { spellId = 436358, text = "Mortal Strike, then Demolish" },
        } },
        { title = "Single target", lines = {
            { spellId = 772,     text = "Rend up" },
            { spellId = 167105,  text = "Avatar, Colossus Smash on cooldown" },
            { spellId = 163201,  text = "Execute at 2 Sudden Death" },
            { spellId = 1269383, text = "Heroic Strike when Slam turns into it" },
            { spellId = 12294,   text = "Mortal Strike, then Execute at 1 Sudden Death" },
            { spellId = 7384,    text = "Overpower, Slam" },
        } },
        { title = "Execute (Executioner's Precision)", lines = {
            { spellId = 1269383, text = "Heroic Strike, Colossus Smash" },
            { spellId = 163201,  text = "Execute at 2 Sudden Death (Slayer: or 4 Executioner)" },
            { spellId = 12294,   text = "Mortal Strike at 2 Executioner's Precision" },
            { spellId = 7384,    text = "Execute at 1 Sudden Death or 40+ Rage, else Overpower" },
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
        { spellId = 12294,   st = 1, aoe = 1, note = "On cooldown" },
        { spellId = 7384,    st = 1, aoe = 2, note = "Below 40 Rage in execute" },
        { spellId = 163201,  st = 1, aoe = 2, alt = { 281000 }, note = "Sudden Death, execute phase" },
        { spellId = 1464,    st = 1, aoe = 2, note = "Filler, becomes Heroic Strike" },
        { spellId = 845,              aoe = 1, note = "Packs, spreads Rend" },
        { spellId = 260708,  st = 2, aoe = 1, note = "2+ targets" },
        { spellId = 772,     st = 2,          note = "Keep up" },
        { spellId = 167105,  st = 2, aoe = 2, alt = { 262161 }, note = "Every 45s" },
        { spellId = 436358,  st = 2, aoe = 2, note = "Colossus, every 30s" },
        { spellId = 107574,  st = 3, aoe = 3, note = "Every 90s" },
        { spellId = 227847,  st = 3, aoe = 3, note = "Every 90s" },
        { spellId = 6552,    st = 2, aoe = 2, note = "Interrupt" },
    },
})
