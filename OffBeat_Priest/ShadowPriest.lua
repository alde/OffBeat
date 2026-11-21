local OffBeat = _G.OffBeat

-- Shadow Priest, Method 12.1.5, checked against the top 40 heroic parses
-- on every Venomous Abyss boss (360) and the top 40 ranked runs per Season
-- 2 dungeon (320; Warcraft Logs, Nov 2026). Spell IDs as logged.
--
-- Hero trees: Archon in raid (352 of 360 parses), split in M+ (195 Archon,
-- 125 Voidweaver). The sheet picks by Halo (Archon) and the bars put Void
-- Torrent on Halo's key when you don't have it; the benchmarks are
-- Archon's, since Voidweaver casts Void Blast twice as often as Archon
-- casts Mind Blast and a mixed median fits neither.
--
-- What the top players do: Voidform every ~2 min (125s raid, 130s M+)
-- with Power Infusion (82% within 3s in raid, 96% in M+), Halo every ~62s
-- with every other one landing just before Voidform (90%). In each 20s
-- Voidform: 5 Shadow Word: Madness and 5 Void Volleys, in raid and M+.
--
-- Priority (Archon): Halo, Voidform + Power Infusion, Shadow Word: Madness
-- when it's not up or you'd cap Insanity, Tentacle Slam before it caps on
-- charges or when Vampiric Touch is missing, Mind Blast, Mind Flay:
-- Insanity while Madness is up, Shadow Word: Death below 20%, Void Volley,
-- Mind Flay.
OffBeat:RegisterProfile({
    meta = {
        name = "Shadow Priest",
        specId = 258,
        version = 1,
        author = "OffBeat Defaults",
        source = "Method 12.1.5 + top 40 heroic parses per boss / ranked runs per dungeon (Nov 2026)",
    },

    -- What the top players press (IDs as logged): both hero trees.
    rotationSpells = {
        { spellId = 335467 },  -- Shadow Word: Madness
        { spellId = 8092 },    -- Mind Blast
        { spellId = 450983 },  -- Void Blast (Voidweaver, replaces Mind Blast)
        { spellId = 1242173 }, -- Void Volley
        { spellId = 1227280 }, -- Tentacle Slam
        { spellId = 391403 },  -- Mind Flay: Insanity
        { spellId = 15407 },   -- Mind Flay
        { spellId = 589 },     -- Shadow Word: Pain
        { spellId = 34914 },   -- Vampiric Touch
        { spellId = 32379 },   -- Shadow Word: Death
        { spellId = 120644 },  -- Halo (Archon)
        { spellId = 263165 },  -- Void Torrent (Voidweaver)
        { spellId = 228260 },  -- Voidform
        { spellId = 10060 },   -- Power Infusion
    },

    -- 12.1 hides these in combat; they show out of combat and whenever the
    -- game lets them through.
    trackedAuras = {
        { spellId = 194249, name = "Voidform",            baseDuration = 20, stacks = false },
        { spellId = 391401, name = "Mind Flay: Insanity", baseDuration = 30, stacks = false },
        { spellId = 10060,  name = "Power Infusion",      baseDuration = 15, stacks = false },
    },

    keyCooldown = {
        spellId = 228260,
        name = "Voidform",
        duration = 20,
    },

    failNudges = {
        { error = "moving", spells = { 8092, 15407, 391403, 34914, 120644, 228260 }, name = "Cast while moving",
          text = "Moving: Shadow Word: Madness, Tentacle Slam, Shadow Word: Pain or Death" },
    },

    -- Countdown to Voidform: Halo just before it, Power Infusion with it.
    -- Halo is hidden for Voidweaver (you don't know it).
    prep = {
        spellId = 228260, name = "Voidform", cooldown = 120, lead = 5,
        hint = "Halo, then Voidform and Power Infusion together",
        checks = {
            { name = "Halo",           ready = 120644, cooldown = 60 },
            { name = "Power Infusion", ready = 10060,  cooldown = 120 },
        },
    },

    -- On cooldown for the top players: Voidform every ~2 min, Halo every
    -- ~62s (Archon), Void Torrent every ~31s (Voidweaver). Idle alerts
    -- skip spells you haven't talented.
    idleCooldowns = {
        { spellId = 228260, name = "Voidform" },
        { spellId = 120644, name = "Halo" },
        { spellId = 263165, name = "Void Torrent" },
    },

    procTracking = {
        { procAura = 391401, consumeSpells = { 391403 }, window = 0.5, name = "Mind Flay: Insanity" },
    },

    -- Coaching: Voidform (20s, +20% spell damage). The top players press 5
    -- Shadow Word: Madness and 5 Void Volleys in it (medians, raid and M+
    -- alike; 64% / 68% of raid windows reach 5). Dots go out before it.
    windows = {
        {
            name = "Voidform",
            trigger = 228260,
            duration = 20,
            note = "Dots up before it, Power Infusion with it, then Madness and Void Volley on every "
                .. "chance. Top players: 5 of each.",
            goals = {
                { name = "Shadow Word: Madness", spells = { 335467 }, min = 5 },
                { name = "Void Volley", spells = { 1242173 }, min = 5 },
            },
        },
    },

    -- Per-boss top-parse cast rates (casts per minute), { low, median, high }
    -- across the top 40 heroic parses (low/high = middle half); values follow
    -- the order of rates. window = median Shadow Word: Madness per Voidform.
    -- Dungeons (by instance ID): the Archon runs among the top 40 ranked
    -- runs (19-28 per dungeon), per minute in combat (Warcraft Logs' pulls).
    benchmarks = {
        source = "top 40 heroic parses per boss, Archon runs in the top 40 ranked runs per dungeon (Warcraft Logs, Nov 2026)",
        rates = {
            { name = "Rotation casts",        all = true },
            { name = "Shadow Word: Madness",  spells = { 335467 } },
            { name = "Mind Blast / Void Blast", spells = { 8092, 450983 } },
            { name = "Void Volley",           spells = { 1242173 } },
            { name = "Tentacle Slam",         spells = { 1227280 } },
            { name = "Mind Flay",             spells = { 15407, 391403 } },
        },
        encounters = {
            [3492] = { name = "Ula'tek", window = 4, values = {
                { 41.6, 43.4, 44.4 }, { 7.7, 7.8, 8.0 }, { 5.3, 5.6, 6.0 }, { 6.7, 6.9, 7.0 }, { 4.9, 5.0, 5.1 }, { 8.7, 9.7, 10.7 } } },
            [3470] = { name = "Nek'zali the Soulcoiler", window = 5, values = {
                { 48.4, 50.2, 51.4 }, { 8.9, 9.3, 9.4 }, { 6.7, 7.2, 7.7 }, { 7.1, 7.4, 7.6 }, { 5.0, 5.2, 5.4 }, { 12.1, 13.1, 15.4 } } },
            [3445] = { name = "Entombed Sentinels", window = 5, values = {
                { 49.2, 51.1, 51.8 }, { 9.3, 9.6, 9.9 }, { 6.5, 6.9, 7.4 }, { 7.0, 7.4, 7.6 }, { 5.2, 5.3, 5.4 }, { 12.0, 12.8, 14.2 } } },
            [3455] = { name = "Vashnik the Malignant", window = 5, values = {
                { 47.7, 49.8, 51.3 }, { 9.1, 9.4, 9.7 }, { 6.9, 7.2, 7.7 }, { 6.9, 7.3, 7.5 }, { 5.0, 5.3, 5.4 }, { 12.9, 14.1, 15.6 } } },
            [3497] = { name = "The Lost Explorers", window = 6, values = {
                { 51.9, 53.0, 54.2 }, { 9.9, 10.3, 10.6 }, { 6.8, 7.5, 8.0 }, { 7.6, 7.7, 8.0 }, { 5.4, 5.5, 5.5 }, { 13.4, 14.5, 15.7 } } },
            [3420] = { name = "Sszorak", window = 5, values = {
                { 48.4, 50.4, 52.3 }, { 9.1, 9.4, 9.6 }, { 7.2, 7.6, 8.3 }, { 7.7, 7.7, 7.9 }, { 5.3, 5.4, 5.4 }, { 12.5, 13.7, 15.3 } } },
            [3421] = { name = "The Twin Fangs", window = 5, values = {
                { 48.7, 49.8, 51.0 }, { 9.2, 9.4, 9.6 }, { 6.9, 7.2, 7.7 }, { 7.4, 7.5, 7.6 }, { 5.2, 5.3, 5.3 }, { 12.3, 13.4, 14.8 } } },
            [3429] = { name = "The Coiled Altar", window = 5, values = {
                { 47.7, 48.5, 49.8 }, { 8.7, 8.9, 9.0 }, { 6.8, 7.1, 7.3 }, { 6.9, 7.2, 7.3 }, { 5.2, 5.2, 5.3 }, { 12.6, 13.3, 14.7 } } },
            [3379] = { name = "Nymrissa Wavecaller", window = 5, values = {
                { 46.0, 47.9, 49.0 }, { 9.0, 9.4, 9.6 }, { 6.2, 6.9, 7.4 }, { 7.2, 7.4, 7.6 }, { 5.0, 5.1, 5.3 }, { 12.1, 13.3, 14.9 } } },
        },
        overall = { name = "all heroic bosses", window = 5, values = {
            { 47.5, 49.6, 51.5 }, { 8.9, 9.3, 9.7 }, { 6.5, 7.1, 7.6 }, { 7.0, 7.4, 7.7 }, { 5.1, 5.2, 5.4 }, { 11.9, 13.3, 14.9 } } },
        dungeons = {
            [2993] = { name = "Altar of Fangs", window = 5, values = {
                { 41.8, 44.6, 45.6 }, { 8.0, 8.3, 8.6 }, { 5.1, 5.9, 9.1 }, { 6.5, 6.7, 6.8 }, { 4.8, 4.9, 5.0 }, { 9.8, 11.5, 12.8 } } },
            [2825] = { name = "Den of Nalorakk", window = 5, values = {
                { 40.7, 43.5, 44.1 }, { 7.8, 8.2, 8.3 }, { 5.4, 5.9, 8.9 }, { 6.6, 6.8, 6.9 }, { 4.8, 5.0, 5.0 }, { 9.0, 10.9, 12.1 } } },
            [1762] = { name = "Kings' Rest", window = 5, values = {
                { 42.9, 45.1, 46.7 }, { 8.2, 8.4, 8.7 }, { 5.5, 6.0, 6.9 }, { 6.7, 6.9, 6.9 }, { 5.0, 5.1, 5.1 }, { 9.9, 11.1, 13.3 } } },
            [2813] = { name = "Murder Row", window = 5, values = {
                { 42.3, 44.0, 45.5 }, { 8.2, 8.4, 8.6 }, { 5.8, 6.2, 6.7 }, { 6.6, 6.8, 6.8 }, { 4.8, 4.9, 5.0 }, { 10.0, 11.7, 12.8 } } },
            [2521] = { name = "Ruby Life Pools", window = 5, values = {
                { 41.3, 43.0, 45.3 }, { 8.4, 8.5, 8.7 }, { 5.4, 5.7, 6.2 }, { 6.7, 6.8, 6.8 }, { 4.9, 5.0, 5.1 }, { 10.8, 11.4, 12.4 } } },
            [1877] = { name = "Temple of Sethraliss", window = 5, values = {
                { 40.4, 41.8, 44.7 }, { 7.8, 8.1, 8.2 }, { 4.9, 5.5, 6.0 }, { 6.6, 6.7, 6.8 }, { 4.9, 4.9, 5.0 }, { 9.4, 11.0, 13.0 } } },
            [2859] = { name = "The Blinding Vale", window = 5, values = {
                { 42.8, 45.1, 46.3 }, { 8.4, 8.5, 8.8 }, { 5.7, 6.8, 10.0 }, { 6.7, 6.9, 7.0 }, { 4.9, 5.0, 5.1 }, { 9.5, 11.2, 12.8 } } },
            [2923] = { name = "Voidscar Arena", window = 5, values = {
                { 42.1, 43.2, 45.6 }, { 8.3, 8.5, 8.7 }, { 5.3, 5.9, 6.3 }, { 6.8, 6.9, 7.0 }, { 5.0, 5.1, 5.1 }, { 10.5, 11.3, 12.3 } } },
        },
        -- Dummies with /ob mode mythic: all 195 Archon runs together.
        dungeonOverall = { name = "all M+ dungeons", window = 5, values = {
            { 41.7, 43.7, 45.6 }, { 8.1, 8.4, 8.6 }, { 5.3, 5.9, 7.0 }, { 6.6, 6.8, 6.9 }, { 4.9, 5.0, 5.1 }, { 9.8, 11.1, 12.8 } } },
    },

    -- /ob bars: role for role on the keys your other casters use (binds
    -- are account-wide): the spender on 1, Mind Blast on 2, Mind Flay
    -- (filler) on 3, dots on 4 and R, execute on 5. Voidform on Q, since
    -- the button turns into Void Volley and is pressed ~7 times a minute;
    -- Halo on G (just before it), Tentacle Slam on E (AoE). The rest sits
    -- where Discipline keeps it: Power Infusion on Shift-2, Dispel Magic
    -- Shift-5, Psychic Scream Shift-Q, Fade F, Angelic
    -- Feather Shift-F, Desperate Prayer `. Silence on Shift-E, Dispersion
    -- on Shift-`, Mass Dispel out of the way on F5. Purify Disease is left
    -- to your unit frames' click casting. One layout for raid
    -- and M+.
    barLayout = {
        { slot = 1,  key = "1",       spellId = 335467, note = "Shadow Word: Madness: the spender, most pressed (~9 a minute)" },
        { slot = 2,  key = "2",       spellId = 8092,   note = "Mind Blast: on cooldown; Void Blast in Entropic Rift (Voidweaver)" },
        { slot = 3,  key = "3",       spellId = 15407,  note = "Mind Flay: filler, Mind Flay: Insanity while Madness is up" },
        { slot = 4,  key = "4",       spellId = 589,    note = "Shadow Word: Pain: keep it up (Invoked Nightmare)" },
        { slot = 5,  key = "5",       spellId = 32379,  note = "Shadow Word: Death: below 20%, and on absorb shields" },
        { slot = 6,  key = "Q",       spellId = 228260, note = "Voidform: every ~2 min; turns into Void Volley (~7 a minute)" },
        { slot = 7,  key = "G",       spellId = 120644, alt = { 263165 }, note = "Halo: every ~62s, just before Voidform (Voidweaver: Void Torrent)" },
        { slot = 8,  key = "E",       spellId = 1227280, note = "Tentacle Slam: Vampiric Touch on everything nearby, don't cap charges" },
        { slot = 67, key = "R",       spellId = 34914,  note = "Vampiric Touch: extra targets Tentacle Slam missed" },
        { slot = 61, key = "Shift-1", spellId = 15286,  note = "Vampiric Embrace: group healing (all top M+ runs)" },
        { slot = 62, key = "Shift-2", macro = { name = "OB PI", spells = { 10060 }, mouseover = true },
          note = "Power Infusion with Voidform: on yourself, or a friendly mouseover" },
        { slot = 63, key = "Shift-3", macro = { name = "OB PWShield", spells = { 17 }, mouseover = true },
          note = "Power Word: Shield (mouseover)" },
        { slot = 64, key = "Shift-4", macro = { name = "OB LeapOfFaith", spells = { 73325 }, mouseover = true },
          note = "Leap of Faith (mouseover)" },
        { slot = 65, key = "Shift-5", spellId = 528,    note = "Dispel Magic: purge an enemy (M+)" },
        { slot = 66, key = "Shift-Q", spellId = 8122,   note = "Psychic Scream (M+)" },
        { slot = 50, key = "Shift-E", spellId = 15487,  note = "Silence: interrupt" },
        { slot = 70, key = "F",       spellId = 586,    note = "Fade: short defensive, ~1.3 a minute in top M+ runs" },
        { slot = 71, key = "Shift-F", spellId = 121536, note = "Angelic Feather: movement" },
        { slot = 25, key = "F5",      macro = { name = "OB MassDispel", spells = { 32375 }, cursor = true },
          note = "Mass Dispel at the cursor: out of the way on purpose" },
        { slot = 55, key = "`",       spellId = 19236,  note = "Desperate Prayer: defensive" },
        { slot = 56, key = "Shift-`", spellId = 47585,  note = "Dispersion: the big defensive" },
    },

    -- The movable cheat sheet (/ob sheet). Method 12.1.5, Archon when you
    -- know Halo, Voidweaver otherwise.
    rotationSheet = {
        { title = "Opener (Archon)", known = { 120644 }, lines = {
            { spellId = 8092,    text = "Mind Blast, Tentacle Slam, Shadow Word: Pain" },
            { spellId = 120644,  text = "Halo, Void Volley" },
            { spellId = 228260,  text = "Voidform + Power Infusion (potion, trinket)" },
            { spellId = 335467,  text = "Shadow Word: Madness, Void Volley" },
        } },
        { title = "Opener (Voidweaver)", unknown = { 120644 }, lines = {
            { spellId = 1227280, text = "Tentacle Slam, Shadow Word: Pain" },
            { spellId = 228260,  text = "Voidform + Power Infusion (potion, trinket)" },
            { spellId = 335467,  text = "Shadow Word: Madness, Void Volley" },
            { spellId = 263165,  text = "Void Torrent, Void Blast x2" },
        } },
        { title = "Priority (Archon)", known = { 120644 }, lines = {
            { spellId = 120644,  text = "Halo, then Voidform + Power Infusion" },
            { spellId = 335467,  text = "Madness: not up, about to drop, or Insanity capping" },
            { spellId = 1227280, text = "Tentacle Slam at 2 charges or Vampiric Touch missing" },
            { spellId = 8092,    text = "Mind Blast, Mind Flay: Insanity while Madness is up" },
            { spellId = 32379,   text = "Shadow Word: Death below 20%" },
            { spellId = 15407,   text = "Void Volley, then Mind Flay" },
        } },
        { title = "Priority (Voidweaver)", unknown = { 120644 }, lines = {
            { spellId = 228260,  text = "Voidform + Power Infusion" },
            { spellId = 335467,  text = "Madness: not up, about to drop, or Insanity capping" },
            { spellId = 1242173, text = "Void Volley, Void Blast while Madness is up" },
            { spellId = 263165,  text = "Void Torrent for Entropic Rift, Tentacle Slam before capping" },
            { spellId = 8092,    text = "Mind Blast, Shadow Word: Death below 20%, Mind Flay" },
        } },
        { title = "Voidform (20s)", lines = {
            { spellId = 335467,  text = "5 Shadow Word: Madness" },
            { spellId = 1242173, text = "5 Void Volleys (3, +2 Improved Voidform)" },
            { spellId = 1242173, text = "After it: one more Void Volley within 30s (Crushing Void)" },
            { text = "Dots out before it, not inside it" },
        } },
        { title = "AoE and M+", lines = {
            { spellId = 1227280, text = "Tentacle Slam dots 6-12 targets" },
            { spellId = 34914,   text = "Vampiric Touch the rest: 4-5 more, all of them if Voidform is ready" },
            { text = "Same priority otherwise: everything cleaves (Psychic Link)" },
        } },
    },

    -- Stats: Method: Haste >= Mastery > Crit > Versatility. Single target:
    -- Archon Mastery > Crit > Haste, Voidweaver Mastery > Haste > Crit.
    statPriority = { HASTE = 1, MASTERY = 1, CRIT = 2, VERS = 3 },
    heroStatPriorities = {
        ["Archon"]     = { MASTERY = 1, CRIT = 2, HASTE = 3, VERS = 4 },
        ["Voidweaver"] = { MASTERY = 1, HASTE = 2, CRIT = 3, VERS = 4 },
    },

    -- Key Layout page. st / aoe tier: 1 = core (best keys), 2 = regular,
    -- 3 = cooldown, nil = unused. Rows you don't have talented are hidden.
    keyLayout = {
        { spellId = 335467,  st = 1, aoe = 1, note = "Spender, most pressed" },
        { spellId = 8092,    st = 1, aoe = 1, alt = { 450983 }, note = "On cooldown / Void Blast" },
        { spellId = 228260,  st = 1, aoe = 1, note = "Becomes Void Volley" },
        { spellId = 15407,   st = 1, aoe = 2, alt = { 391403 }, note = "Filler / Insanity" },
        { spellId = 1227280, st = 2, aoe = 1, note = "Spreads Vampiric Touch" },
        { spellId = 589,     st = 2, aoe = 2, note = "Keep it up" },
        { spellId = 34914,   st = 2, aoe = 1, note = "Targets Tentacle Slam missed" },
        { spellId = 32379,   st = 2, aoe = 2, note = "Below 20%" },
        { spellId = 120644,  st = 2, aoe = 2, alt = { 263165 }, note = "Every ~62s / Void Torrent ~31s" },
        { spellId = 10060,   st = 3, aoe = 3, note = "With Voidform" },
        { spellId = 15487,   st = 2, aoe = 2, note = "Interrupt" },
    },
})
