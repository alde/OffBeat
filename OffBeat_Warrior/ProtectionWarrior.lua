local OffBeat = _G.OffBeat

-- Protection Warrior, Method 12.1.7 (Nate, 2 Dec 2026), checked against the
-- top 40 heroic parses on every Venomous Abyss boss (360) and the top 40
-- ranked runs per Season 2 dungeon (320; Warcraft Logs, Dec 2026). Spell
-- IDs as logged, checked on Wowhead.
--
-- Every top M+ run plays Mountain Thane; raid splits about evenly (186
-- Mountain Thane, 174 Colossus). The sheet covers both: Colossus when you
-- know Demolish.
--
-- What the top players do: Shield Slam on cooldown (~17 a minute), Shield
-- Block kept up (~6 a minute, all the time), Ignore Pain to spend Rage
-- (~19 a minute in M+, ~10 in raid). Avatar every ~56s, Shield Charge
-- every ~48s, Demoralizing Shout every ~35s, Demolish every ~32s
-- (Colossus). Shield Wall every ~85s. Nobody presses Ravager or Last Stand.
-- Execute is cast as 281000 in raid and 163201 in M+.
OffBeat:RegisterProfile({
    meta = {
        name = "Protection Warrior",
        specId = 73,
        version = 1,
        author = "OffBeat Defaults",
        source = "Method 12.1.7 + top 40 heroic parses per boss / ranked runs per dungeon (Dec 2026)",
    },

    rotationSpells = {
        { spellId = 23922 },  -- Shield Slam
        { spellId = 6572 },   -- Revenge
        { spellId = 6343 },   -- Thunder Clap
        { spellId = 435222 }, -- Thunder Blast (Mountain Thane)
        { spellId = 281000 }, -- Execute (as logged in raid)
        { spellId = 163201 }, -- Execute (as logged in M+)
        { spellId = 190456 }, -- Ignore Pain
        { spellId = 2565 },   -- Shield Block
        { spellId = 1160 },   -- Demoralizing Shout
        { spellId = 385952 }, -- Shield Charge
        { spellId = 107574 }, -- Avatar
        { spellId = 436358 }, -- Demolish (Colossus)
    },

    -- Your own buffs. 12.1 hides them in combat, so these show out of
    -- combat and whenever the game lets them through.
    trackedAuras = {
        { spellId = 132404, name = "Shield Block",     baseDuration = 6,  stacks = false },
        { spellId = 190456, name = "Ignore Pain",      baseDuration = 12, stacks = false },
        { spellId = 107574, name = "Avatar",           baseDuration = 20, stacks = false },
        { spellId = 386478, name = "Violent Outburst", baseDuration = 0,  stacks = false },
        { spellId = 5302,   name = "Revenge!",         baseDuration = 0,  stacks = false },
        { spellId = 435615, name = "Thunder Blast",    baseDuration = 0,  stacks = true },
        { spellId = 440989, name = "Colossal Might",   baseDuration = 0,  stacks = true },
    },

    keyCooldown = {
        spellId = 107574,
        name = "Avatar",
        duration = 20,
    },

    failNudges = {
        { error = "range", spells = { 23922, 6572, 163201, 281000 }, name = "Melee out of range",
          text = "Out of range: Shield Charge or Charge back in" },
    },

    -- Countdown to Avatar. The top players press Demoralizing Shout (71%)
    -- and Shield Charge (55%) inside it. Cooldowns as they use them (raid
    -- medians): Avatar ~56s, Demoralizing Shout ~35s, Shield Charge ~48s.
    prep = {
        spellId = 107574, name = "Avatar", cooldown = 56, lead = 5,
        hint = "Avatar, then Demoralizing Shout and Shield Charge inside it",
        checks = {
            { name = "Demoralizing Shout", ready = 1160,   cooldown = 35 },
            { name = "Shield Charge",      ready = 385952, cooldown = 48 },
        },
    },

    -- Method: "use everything on cooldown".
    idleCooldowns = {
        { spellId = 107574, name = "Avatar" },
        { spellId = 385952, name = "Shield Charge" },
        { spellId = 1160,   name = "Demoralizing Shout" },
    },

    procTracking = {
        { procAura = 5302,   consumeSpells = { 6572 },   window = 0.5, name = "Revenge!" },
        { procAura = 386478, consumeSpells = { 23922 },  window = 0.5, name = "Violent Outburst" },
        { procAura = 435615, consumeSpells = { 435222 }, window = 0.5, name = "Thunder Blast" },
    },

    -- Coaching: Avatar (20s, +20% damage). Median Shield Slams from 3s
    -- before it to its end: 6 in raid (1,962 windows), 7 in M+ (every
    -- dungeon).
    windows = {
        {
            name = "Avatar (raid)",
            trigger = 107574,
            duration = 20,
            content = "raid",
            note = "Demoralizing Shout and Shield Charge inside it (Demolish for Colossus), Shield Slam "
                .. "on every reset. Top players: 6 Shield Slams.",
            goals = {
                { name = "Shield Slam", spells = { 23922 }, min = 6 },
            },
        },
        {
            name = "Avatar (M+)",
            trigger = 107574,
            duration = 20,
            content = "dungeon",
            note = "Thunder Clap resets into Thunder Blast: clap into clap on packs, Shield Slam on "
                .. "every reset. Top players: 7 Shield Slams.",
            goals = {
                { name = "Shield Slam", spells = { 23922 }, min = 7 },
            },
        },
    },

    -- Per-boss top-parse cast rates (casts per minute), { low, median, high }
    -- across the top 40 heroic parses (low/high = middle half); values follow
    -- the order of rates. window = median Shield Slams per Avatar. Execute
    -- spreads wide in raid (~1 to ~13 a minute by boss). Dungeons (by
    -- instance ID): the top 40 ranked runs, per minute in combat (Warcraft
    -- Logs' pulls).
    benchmarks = {
        source = "top 40 heroic parses per boss, top 40 ranked runs per dungeon (Warcraft Logs, Dec 2026)",
        rates = {
            { name = "Rotation casts",  all = true },
            { name = "Shield Slam",     spells = { 23922 } },
            { name = "Revenge",         spells = { 6572 } },
            { name = "Thunder Clap / Thunder Blast", spells = { 6343, 435222 } },
            { name = "Ignore Pain",     spells = { 190456 } },
            { name = "Shield Block",    spells = { 2565 } },
            { name = "Execute",         spells = { 281000, 163201 } },
            { name = "Demoralizing Shout", spells = { 1160 } },
        },
        encounters = {
            [3492] = { name = "Ula'tek", window = 6, values = {
                { 57.8, 60.5, 64.1 }, { 12.6, 13.8, 15.1 }, { 9.6, 10.6, 11.5 }, { 9.0, 10.4, 12.0 }, { 6.5, 8.2, 10.6 }, { 4.8, 5.4, 5.6 }, { 6.6, 8.9, 9.7 }, { 1.2, 1.3, 1.6 } } },
            [3470] = { name = "Nek'zali the Soulcoiler", window = 6, values = {
                { 67.2, 71.3, 75.2 }, { 15.8, 17.1, 18.5 }, { 10.2, 13.1, 14.7 }, { 9.6, 11.9, 17.4 }, { 6.2, 8.7, 11.9 }, { 5.6, 5.9, 6.0 }, { 6.7, 8.8, 11.0 }, { 1.4, 1.7, 1.8 } } },
            [3445] = { name = "Entombed Sentinels", window = 6, values = {
                { 66.7, 68.5, 73.9 }, { 15.5, 17.0, 18.1 }, { 9.0, 11.6, 12.5 }, { 10.6, 12.2, 16.7 }, { 7.6, 10.3, 12.9 }, { 5.2, 5.6, 6.0 }, { 5.7, 8.5, 10.7 }, { 1.4, 1.7, 1.8 } } },
            [3455] = { name = "Vashnik the Malignant", window = 7, values = {
                { 70.3, 75.1, 78.8 }, { 16.9, 18.7, 20.3 }, { 9.4, 11.7, 14.1 }, { 14.9, 17.5, 19.2 }, { 8.2, 12.2, 15.7 }, { 5.3, 5.7, 6.0 }, { 1.0, 5.6, 8.2 }, { 1.5, 1.7, 2.1 } } },
            [3497] = { name = "The Lost Explorers", window = 6, values = {
                { 66.4, 72.2, 75.4 }, { 15.3, 17.2, 18.8 }, { 8.7, 11.4, 14.3 }, { 11.2, 15.2, 19.1 }, { 6.3, 9.0, 15.9 }, { 5.3, 5.9, 6.2 }, { 2.6, 7.5, 10.8 }, { 1.5, 2.0, 2.3 } } },
            [3420] = { name = "Sszorak", window = 6, values = {
                { 71.7, 74.3, 75.8 }, { 16.5, 17.7, 19.1 }, { 11.3, 13.2, 15.2 }, { 10.5, 11.2, 14.0 }, { 8.9, 9.9, 11.4 }, { 5.6, 5.8, 6.1 }, { 7.9, 9.1, 11.0 }, { 1.4, 1.6, 1.7 } } },
            [3421] = { name = "The Twin Fangs", window = 7, values = {
                { 71.0, 73.8, 77.6 }, { 17.4, 18.3, 19.0 }, { 8.5, 10.6, 13.2 }, { 13.6, 17.1, 19.6 }, { 9.5, 11.7, 16.0 }, { 5.2, 5.6, 6.0 }, { 3.5, 6.9, 9.4 }, { 1.7, 2.1, 2.3 } } },
            [3429] = { name = "The Coiled Altar", window = 6, values = {
                { 62.5, 65.6, 68.2 }, { 15.5, 16.1, 17.1 }, { 6.6, 8.1, 11.0 }, { 9.3, 10.6, 13.0 }, { 4.3, 5.4, 8.6 }, { 5.1, 5.6, 5.8 }, { 10.0, 13.0, 15.3 }, { 1.2, 1.4, 1.7 } } },
            [3379] = { name = "Nymrissa Wavecaller", window = 7, values = {
                { 71.8, 74.3, 76.2 }, { 16.4, 17.7, 18.7 }, { 10.1, 12.5, 14.7 }, { 12.8, 17.0, 18.5 }, { 9.9, 12.4, 15.0 }, { 5.6, 5.9, 6.1 }, { 1.8, 6.7, 9.3 }, { 1.3, 1.8, 1.9 } } },
        },
        overall = { name = "all heroic bosses", window = 6, values = {
            { 65.7, 71.2, 75.2 }, { 15.6, 17.2, 18.6 }, { 9.3, 11.4, 13.7 }, { 10.4, 13.1, 17.8 }, { 7.2, 9.8, 13.0 }, { 5.2, 5.7, 6.0 }, { 4.6, 8.4, 10.5 }, { 1.3, 1.7, 1.9 } } },
        dungeons = {
            [2993] = { name = "Altar of Fangs", window = 7, values = {
                { 77.0, 78.0, 79.6 }, { 17.2, 17.8, 18.5 }, { 8.0, 9.8, 10.8 }, { 19.0, 20.3, 21.1 }, { 18.4, 19.7, 20.7 }, { 5.8, 5.9, 6.0 }, { 0.1, 0.6, 1.2 }, { 2.0, 2.2, 2.3 } } },
            [2825] = { name = "Den of Nalorakk", window = 7, values = {
                { 73.6, 74.8, 78.6 }, { 16.3, 17.4, 18.0 }, { 8.5, 9.9, 10.8 }, { 18.4, 19.5, 20.8 }, { 16.6, 18.4, 19.8 }, { 5.8, 5.9, 6.2 }, { 0.0, 0.5, 1.0 }, { 1.9, 2.0, 2.2 } } },
            [1762] = { name = "Kings' Rest", window = 7, values = {
                { 74.0, 77.4, 79.6 }, { 17.0, 18.0, 19.1 }, { 8.5, 9.6, 10.7 }, { 19.2, 20.3, 21.3 }, { 16.5, 17.8, 18.9 }, { 5.8, 6.0, 6.1 }, { 0.0, 0.6, 1.1 }, { 2.0, 2.1, 2.3 } } },
            [2813] = { name = "Murder Row", window = 6, values = {
                { 73.0, 75.4, 78.3 }, { 16.2, 16.9, 17.9 }, { 7.0, 9.1, 10.0 }, { 18.0, 19.7, 21.3 }, { 16.5, 18.3, 20.1 }, { 5.7, 5.9, 6.1 }, { 0.1, 0.6, 1.1 }, { 2.0, 2.2, 2.3 } } },
            [2521] = { name = "Ruby Life Pools", window = 7, values = {
                { 76.4, 79.0, 82.4 }, { 17.0, 17.8, 18.5 }, { 7.8, 8.9, 10.4 }, { 19.5, 20.6, 21.9 }, { 19.7, 21.7, 22.8 }, { 5.8, 5.9, 6.1 }, { 0.0, 0.2, 0.4 }, { 2.2, 2.3, 2.5 } } },
            [1877] = { name = "Temple of Sethraliss", window = 7, values = {
                { 74.2, 76.8, 79.5 }, { 16.4, 17.2, 17.9 }, { 8.9, 10.3, 11.3 }, { 18.7, 20.1, 21.2 }, { 16.8, 18.8, 20.7 }, { 5.8, 5.9, 6.0 }, { 0.0, 0.6, 0.9 }, { 2.0, 2.1, 2.3 } } },
            [2859] = { name = "The Blinding Vale", window = 7, values = {
                { 77.6, 80.7, 82.9 }, { 17.4, 18.1, 19.0 }, { 8.9, 10.2, 11.2 }, { 19.3, 21.0, 22.2 }, { 18.5, 20.7, 21.8 }, { 5.8, 5.9, 6.0 }, { 0.0, 0.3, 0.7 }, { 2.2, 2.4, 2.5 } } },
            [2923] = { name = "Voidscar Arena", window = 7, values = {
                { 73.6, 77.7, 79.3 }, { 17.0, 17.8, 18.0 }, { 7.9, 9.2, 11.0 }, { 18.5, 20.6, 21.7 }, { 17.5, 19.0, 20.5 }, { 5.7, 5.9, 6.0 }, { 0.1, 0.6, 1.0 }, { 2.0, 2.1, 2.3 } } },
        },
        -- Dummies with /ob mode mythic: all 320 runs together.
        dungeonOverall = { name = "all M+ dungeons", window = 7, values = {
            { 74.4, 77.5, 80.4 }, { 16.8, 17.7, 18.4 }, { 8.3, 9.6, 10.9 }, { 18.9, 20.2, 21.5 }, { 17.3, 19.1, 20.9 }, { 5.8, 5.9, 6.0 }, { 0.0, 0.5, 1.0 }, { 2.0, 2.2, 2.4 } } },
    },

    -- /ob bars: the Arms keys where the role matches (binds are
    -- account-wide), the Blood keys where it's tanking. Shield Slam on 1,
    -- Thunder Clap (AoE) on 2, Revenge on 3, Execute on 4 as on Arms,
    -- Demoralizing Shout on 5, Ignore Pain on Q (pressed ~10x as often),
    -- Shield Block on E (keep it up, like Death and Decay), Shield Charge
    -- on G, Shockwave on R. As on Arms: Charge on Shift-1, Avatar on
    -- Shift-2, Storm Bolt on Shift-4, Intervene on X, Heroic Throw on
    -- Shift-F, Berserker Rage on Meta-E, Wrecking Throw on F11. Taunt on
    -- Shift-Q (the other tanks use Ctrl-F). Interrupt Shift-E, Disrupting
    -- Shout Ctrl-E, Shield Wall on ` (the long defensive), Rallying Cry
    -- on Shift-`. Demolish has no key: every top M+ run is Mountain
    -- Thane (the sheet still covers Colossus). One layout for raid and
    -- M+.
    barLayout = {
        { slot = 1,  key = "1",       spellId = 23922,  note = "Shield Slam: on cooldown, most pressed (~17 a minute)" },
        { slot = 2,  key = "2",       spellId = 6343,   note = "Thunder Clap: becomes Thunder Blast (Mountain Thane)" },
        { slot = 3,  key = "3",       spellId = 6572,   note = "Revenge: spend Rage, Revenge! procs are free" },
        { slot = 4,  key = "4",       spellId = 163201, alt = { 281000 }, note = "Execute: ~8 a minute in raid, rare in M+" },
        { slot = 5,  key = "5",       spellId = 1160,   note = "Demoralizing Shout: every ~35s, 20% less damage taken" },
        { slot = 6,  key = "Q",       spellId = 190456, note = "Ignore Pain: spend Rage before it caps (~19 a minute in M+)" },
        { slot = 7,  key = "G",       spellId = 385952, note = "Shield Charge: every ~48s, in Avatar or Demoralizing Shout" },
        { slot = 8,  key = "E",       spellId = 2565,   note = "Shield Block: keep it up while tanking (~6 a minute)" },
        { slot = 67, key = "R",       spellId = 46968,  note = "Shockwave: stun a pack (99% of top M+ runs)" },
        { slot = 62, key = "Shift-2", spellId = 107574, note = "Avatar: every ~56s" },
        { slot = 63, key = "Shift-3", spellId = 23920,  note = "Spell Reflection: 20% magic damage reduction, reflects casts" },
        { slot = 12, key = "X",       macro = { name = "OB Intervene", spells = { 3411 }, mouseover = true },
          note = "Intervene (mouseover)" },
        { slot = 65, key = "Shift-5", spellId = 202168, note = "Impending Victory: self-heal, resets on a kill" },
        { slot = 64, key = "Shift-4", spellId = 107570, note = "Storm Bolt: stun" },
        { slot = 50, key = "Shift-E", spellId = 6552,   note = "Pummel: interrupt" },
        { slot = 53, key = "Meta-E",  spellId = 18499,  note = "Berserker Rage: breaks fear, sap and incapacitate" },
        { slot = 51, key = "Ctrl-E",  spellId = 386071, note = "Disrupting Shout: AoE interrupt and taunt (65% of top M+ runs)" },
        { slot = 59, key = "F11",     macro = { name = "OB Wrecking", spells = { 384110 }, alt = { 64382 }, mouseover = "harm" },
          note = "Wrecking Throw (Shattering Throw): breaks shields; enemy mouseover, else target" },
        { slot = 70, key = "F",       spellId = 6544,   note = "Heroic Leap: movement" },
        { slot = 71, key = "Shift-F", spellId = 57755,  note = "Heroic Throw: pulls and ranged taps (99% of top M+ runs)" },
        { slot = 66, key = "Shift-Q", spellId = 355,    note = "Taunt" },
        { slot = 61, key = "Shift-1", macro = { name = "OB Charge", spells = { 198304, 100 }, mouseover = { 198304 } },
          note = "Intercept on a friendly mouseover if you know it, else Charge" },
        { slot = 55, key = "`",       spellId = 871,    note = "Shield Wall: 40% less damage, use it often (~85s)" },
        { slot = 56, key = "Shift-`", spellId = 97462,  note = "Rallying Cry: raid / group defensive" },
    },

    -- The movable cheat sheet (/ob sheet). Method 12.1.7.
    rotationSheet = {
        { title = "Opener", lines = {
            { spellId = 100,    text = "Charge, Avatar, Shield Block" },
            { spellId = 1160,   text = "Demoralizing Shout" },
            { spellId = 436358, text = "Demolish (Colossus)" },
            { spellId = 385952, text = "Shield Charge, then the rotation" },
        } },
        { title = "Mountain Thane", unknown = { 436358 }, lines = {
            { spellId = 2565,   text = "Shield Block if it's down or about to cap" },
            { spellId = 190456, text = "Ignore Pain so Rage doesn't cap" },
            { spellId = 1160,   text = "Demoralizing Shout, Shield Charge" },
            { spellId = 435222, text = "Thunder Blast at 2 stacks" },
            { spellId = 23922,  text = "Shield Slam" },
            { spellId = 6343,   text = "Thunder Blast / Thunder Clap, Execute, Revenge" },
        } },
        { title = "Colossus", known = { 436358 }, lines = {
            { spellId = 2565,   text = "Shield Block if it's down or about to cap" },
            { spellId = 190456, text = "Ignore Pain so Rage doesn't cap" },
            { spellId = 1160,   text = "Demoralizing Shout, Demolish, Shield Charge" },
            { spellId = 23922,  text = "Shield Slam" },
            { spellId = 6572,   text = "Revenge, Thunder Clap, Execute" },
        } },
        { title = "Avatar", lines = {
            { spellId = 107574, text = "Resets Thunder Clap into Thunder Blast: clap into clap" },
            { spellId = 23922,  text = "Shield Slam on every reset (6-7 per Avatar)" },
        } },
        { title = "Defensives", lines = {
            { spellId = 2565,  text = "Shield Block up while tanking; don't starve your Rage" },
            { spellId = 871,   text = "Shield Wall often: ~90s with Anger Management" },
            { spellId = 23920, text = "Spell Reflection often, not with Spell Block" },
        } },
    },

    -- Method 12.1.7: Haste > Crit = Vers > Mastery.
    statPriority = { HASTE = 1, CRIT = 2, VERS = 2, MASTERY = 3 },

    -- Key Layout page. st / aoe tier: 1 = core (best keys), 2 = regular,
    -- 3 = cooldown, nil = unused. Rows you don't have talented are hidden.
    keyLayout = {
        { spellId = 23922,  st = 1, aoe = 1, note = "On cooldown, most pressed" },
        { spellId = 190456, st = 1, aoe = 1, note = "Spend Rage, off the GCD" },
        { spellId = 2565,   st = 1, aoe = 1, note = "Keep it up while tanking" },
        { spellId = 6572,   st = 1, aoe = 1, note = "Spend Rage, Revenge! procs" },
        { spellId = 6343,   st = 2, aoe = 1, alt = { 435222 }, note = "Becomes Thunder Blast" },
        { spellId = 163201, st = 2, aoe = 2, alt = { 281000 }, note = "Below 20%" },
        { spellId = 1160,   st = 2, aoe = 2, note = "Every ~35s" },
        { spellId = 385952, st = 2, aoe = 2, note = "Every ~48s" },
        { spellId = 436358, st = 2, aoe = 2, note = "Colossus only" },
        { spellId = 107574, st = 3, aoe = 3, note = "Every ~56s" },
        { spellId = 871,    st = 3, aoe = 3, note = "Defensive" },
        { spellId = 23920,  st = 3, aoe = 3, note = "Defensive, magic" },
        { spellId = 6552,   st = 2, aoe = 2, note = "Interrupt" },
    },
})
