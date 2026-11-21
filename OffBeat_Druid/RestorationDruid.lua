local OffBeat = _G.OffBeat

-- Restoration Druid, Method 12.1.5, checked against the top 40 heroic
-- parses (by healing) on every Venomous Abyss boss (360) and the top timed
-- runs per Season 2 dungeon (199 runs; Warcraft Logs, Nov 2026). Spell IDs
-- as logged.
--
-- The top players are Wildstalker, as Method recommends for raid (357 of
-- 360 parses, 293 of 320 runs), with Convoke the Spirits (99%) rather than
-- casting Tree of Life (Reforestation procs it in raid). Raid takes
-- Flourish and Reforestation; M+ takes Grove Guardians and Improved
-- Ironbark. Efflorescence isn't cast by anyone any more.
--
-- What the top players do: Rejuvenation is most of it (~32 a minute in
-- raid with Germination, ~24 in M+), then Regrowth (~11 / ~7), Swiftmend
-- on cooldown (~5.5 / ~4.5) with Soul of the Forest's Rejuvenation after
-- it (94%), Wild Growth ~4, Lifebloom ~3.4 / ~4.5, Convoke and Nature's
-- Swiftness about once a minute (Regrowth follows Nature's Swiftness 95%
-- of the time). In M+ they do damage from caster form (~10 a minute:
-- Wrath, Starsurge, Sunfire, Starfire, Moonfire); cat-weaving is a
-- minority (Rake in 22% of runs).
--
-- No training window: Convoke and Tranquility are bursts the top players
-- fit to the damage, and what they cast after them matches any other
-- stretch. Healing is reactive, so there are no mistake rules either.
OffBeat:RegisterProfile({
    meta = {
        name = "Restoration Druid",
        specId = 105,
        version = 1,
        author = "OffBeat Defaults",
        source = "Method 12.1.5 + top 40 heroic parses per boss / top timed runs per dungeon (Nov 2026)",
    },

    rotationSpells = {
        { spellId = 774 },     -- Rejuvenation
        { spellId = 155777 },  -- Rejuvenation (Germination)
        { spellId = 8936 },    -- Regrowth
        { spellId = 18562 },   -- Swiftmend
        { spellId = 48438 },   -- Wild Growth
        { spellId = 33763 },   -- Lifebloom
        { spellId = 132158 },  -- Nature's Swiftness
        { spellId = 391528 },  -- Convoke the Spirits
        { spellId = 740 },     -- Tranquility
        { spellId = 102342 },  -- Ironbark
        { spellId = 29166 },   -- Innervate
        { spellId = 88423 },   -- Nature's Cure
        { spellId = 5176 },    -- Wrath
        { spellId = 197626 },  -- Starsurge
        { spellId = 197628 },  -- Starfire
        { spellId = 93402 },   -- Sunfire
        { spellId = 8921 },    -- Moonfire
    },

    -- Your own buffs (aura IDs from the top logs). 12.1 hides them in
    -- combat, so these show out of combat and whenever the game lets them
    -- through.
    trackedAuras = {
        { spellId = 114108, name = "Soul of the Forest",  baseDuration = 15, stacks = false },
        { spellId = 16870,  name = "Clearcasting",        baseDuration = 15, stacks = false },
        { spellId = 132158, name = "Nature's Swiftness",  baseDuration = 0,  stacks = false },
        { spellId = 207640, name = "Abundance",           baseDuration = 0,  stacks = true },
        { spellId = 33891,  name = "Tree of Life",        baseDuration = 10, stacks = false },
    },

    keyCooldown = {
        spellId = 391528,
        name = "Convoke the Spirits",
        duration = 4,
    },

    failNudges = {
        { error = "moving", spells = { 8936, 48438 }, name = "Cast while moving",
          text = "Moving: Rejuvenation, Swiftmend, Lifebloom, or Nature's Swiftness into Regrowth" },
    },

    -- On cooldown for the top players: Convoke and Nature's Swiftness about
    -- once a minute. Tranquility and Ironbark are held for damage.
    idleCooldowns = {
        { spellId = 391528, name = "Convoke the Spirits" },
        { spellId = 132158, name = "Nature's Swiftness" },
    },

    -- Method: Soul of the Forest always on Rejuvenation; Clearcasting and
    -- Nature's Swiftness on Regrowth.
    procTracking = {
        { procAura = 114108, consumeSpells = { 774, 155777 }, window = 0.5, name = "Soul of the Forest" },
        { procAura = 16870,  consumeSpells = { 8936 },        window = 0.5, name = "Clearcasting" },
        { procAura = 132158, consumeSpells = { 8936 },        window = 0.5, name = "Nature's Swiftness" },
    },

    -- Per-boss top-parse cast rates (casts per minute), { low, median, high }
    -- across the top 40 heroic parses (low/high = middle half); values follow
    -- the order of rates. Damage counts Wrath, Starsurge, Starfire, Sunfire,
    -- Moonfire and the cat spells; it has no number on the two bosses where
    -- the top raiders do almost none. Dungeons (by instance ID): the top
    -- timed runs, per minute in combat (Warcraft Logs' pulls).
    benchmarks = {
        source = "top 40 heroic parses per boss, top timed runs per dungeon (Warcraft Logs, Nov 2026)",
        rates = {
            { name = "Rotation casts", all = true },
            { name = "Rejuvenation",   spells = { 774, 155777 } },
            { name = "Regrowth",       spells = { 8936 } },
            { name = "Swiftmend",      spells = { 18562 } },
            { name = "Wild Growth",    spells = { 48438 } },
            { name = "Lifebloom",      spells = { 33763 } },
            { name = "Damage",         spells = { 5176, 197626, 197628, 93402, 8921, 1822, 5221, 1079, 22568, 106785 } },
        },
        encounters = {
            [3492] = { name = "Ula'tek", values = {
                { 59.0, 60.2, 62.3 }, { 28.3, 31.3, 33.4 }, { 8.9, 10.6, 14.6 }, { 5.1, 5.3, 5.6 }, { 3.7, 4.0, 4.4 }, { 2.9, 3.1, 3.9 }, { 2.3, 3.9, 4.8 } } },
            [3470] = { name = "Nek'zali the Soulcoiler", values = {
                { 59.6, 63.1, 66.7 }, { 26.5, 30.6, 37.0 }, { 9.3, 11.6, 16.6 }, { 5.4, 5.5, 5.7 }, { 3.8, 4.3, 4.6 }, { 2.8, 3.2, 4.2 }, { 0.4, 1.7, 3.1 } } },
            [3445] = { name = "Entombed Sentinels", values = {
                { 59.7, 62.1, 64.6 }, { 28.9, 32.8, 35.7 }, { 8.4, 11.1, 14.1 }, { 5.2, 5.4, 5.5 }, { 3.7, 4.1, 4.4 }, { 3.0, 3.4, 4.1 }, { 0.2, 1.5, 2.6 } } },
            [3455] = { name = "Vashnik the Malignant", values = {
                { 59.8, 62.7, 65.9 }, { 27.2, 30.1, 35.2 }, { 9.4, 11.9, 16.2 }, { 5.3, 5.5, 5.7 }, { 4.0, 4.3, 4.5 }, { 2.9, 3.2, 3.7 }, { 0.8, 1.5, 3.3 } } },
            [3497] = { name = "The Lost Explorers", values = {
                { 61.3, 63.9, 66.7 }, { 28.6, 34.0, 39.8 }, { 9.1, 11.0, 14.5 }, { 5.3, 5.7, 5.8 }, { 3.7, 4.0, 4.5 }, { 3.2, 3.6, 4.2 }, nil } },
            [3420] = { name = "Sszorak", values = {
                { 60.9, 63.3, 66.6 }, { 30.1, 33.4, 37.5 }, { 9.0, 12.4, 15.8 }, { 5.3, 5.6, 5.8 }, { 3.8, 4.2, 4.5 }, { 2.8, 3.1, 4.1 }, nil } },
            [3421] = { name = "The Twin Fangs", values = {
                { 60.5, 63.2, 66.2 }, { 29.8, 33.1, 38.3 }, { 8.1, 11.1, 15.4 }, { 5.2, 5.4, 5.6 }, { 3.6, 4.0, 4.5 }, { 3.1, 3.4, 3.8 }, { 0.7, 1.7, 3.3 } } },
            [3429] = { name = "The Coiled Altar", values = {
                { 60.0, 61.6, 63.6 }, { 28.0, 31.2, 32.5 }, { 9.4, 12.5, 15.3 }, { 5.4, 5.5, 5.7 }, { 4.1, 4.4, 4.5 }, { 3.0, 3.4, 4.0 }, { 2.1, 3.0, 4.1 } } },
            [3379] = { name = "Nymrissa Wavecaller", values = {
                { 57.6, 61.3, 65.5 }, { 28.6, 33.8, 38.4 }, { 7.4, 9.6, 12.7 }, { 5.0, 5.3, 5.6 }, { 3.5, 4.0, 4.3 }, { 3.0, 3.3, 3.9 }, { 0.2, 2.3, 3.9 } } },
        },
        overall = { name = "all heroic bosses", values = {
            { 59.6, 62.2, 65.5 }, { 28.2, 32.1, 36.5 }, { 8.8, 11.3, 15.1 }, { 5.3, 5.5, 5.7 }, { 3.7, 4.1, 4.5 }, { 2.9, 3.4, 4.0 }, { 0.4, 1.9, 3.5 } } },
        dungeons = {
            [2993] = { name = "Altar of Fangs", values = {
                { 52.7, 56.7, 59.1 }, { 21.0, 23.5, 26.8 }, { 6.4, 7.5, 9.1 }, { 4.1, 4.4, 4.8 }, { 3.0, 3.1, 3.5 }, { 4.0, 4.6, 5.1 }, { 8.2, 10.9, 13.0 } } },
            [2825] = { name = "Den of Nalorakk", values = {
                { 47.3, 51.2, 55.1 }, { 19.0, 22.2, 25.0 }, { 4.8, 6.0, 7.4 }, { 3.7, 4.2, 4.7 }, { 2.7, 3.2, 3.4 }, { 3.8, 4.2, 4.8 }, { 8.4, 10.9, 13.8 } } },
            [1762] = { name = "Kings' Rest", values = {
                { 52.7, 54.9, 56.4 }, { 21.1, 24.9, 27.1 }, { 5.5, 7.1, 8.4 }, { 4.0, 4.5, 4.6 }, { 2.9, 3.3, 3.7 }, { 4.2, 4.7, 5.0 }, { 8.0, 9.2, 13.1 } } },
            [2813] = { name = "Murder Row", values = {
                { 55.3, 57.2, 60.8 }, { 21.5, 25.6, 27.2 }, { 7.1, 8.0, 9.7 }, { 4.6, 4.9, 5.1 }, { 3.2, 3.6, 3.9 }, { 4.5, 4.9, 5.2 }, { 5.8, 9.4, 10.8 } } },
            [2521] = { name = "Ruby Life Pools", values = {
                { 55.0, 56.5, 58.6 }, { 22.2, 25.2, 27.6 }, { 5.4, 7.9, 9.7 }, { 3.9, 4.6, 5.0 }, { 3.1, 3.4, 3.8 }, { 4.0, 4.3, 5.0 }, { 6.7, 9.8, 12.0 } } },
            [1877] = { name = "Temple of Sethraliss", values = {
                { 52.4, 55.1, 58.0 }, { 21.8, 23.5, 25.7 }, { 6.7, 8.2, 9.1 }, { 4.2, 4.4, 5.1 }, { 3.2, 3.4, 3.6 }, { 4.1, 4.5, 5.4 }, { 6.5, 10.1, 11.9 } } },
            [2859] = { name = "The Blinding Vale", values = {
                { 55.4, 57.6, 59.0 }, { 21.8, 24.7, 26.8 }, { 6.0, 7.5, 8.9 }, { 4.3, 4.6, 4.8 }, { 3.3, 3.5, 3.8 }, { 4.2, 4.8, 5.1 }, { 8.9, 10.6, 12.9 } } },
            [2923] = { name = "Voidscar Arena", values = {
                { 46.4, 56.3, 58.7 }, { 20.5, 22.9, 26.0 }, { 6.2, 7.5, 9.1 }, { 4.4, 4.6, 4.9 }, { 2.9, 3.3, 3.5 }, { 4.3, 4.6, 4.8 }, { 8.4, 11.0, 12.4 } } },
        },
        -- Dummies with /ob mode mythic: all 199 runs together.
        dungeonOverall = { name = "all M+ dungeons", values = {
            { 51.2, 55.7, 58.3 }, { 20.5, 23.7, 26.4 }, { 5.8, 7.3, 8.9 }, { 4.1, 4.5, 5.0 }, { 3.0, 3.3, 3.7 }, { 4.0, 4.5, 5.0 }, { 7.9, 10.5, 12.8 } } },
    },

    -- Bars: same keys as the other OffBeat healers, on the main bar (caster
    -- form). Heals are mouseover macros that deal damage when the mouse
    -- isn't on a friend and you target an enemy, like Mistweaver's, so one
    -- layout covers raid and M+: Rejuvenation / Sunfire on 1, Regrowth /
    -- Wrath 2, Swiftmend / Starsurge 3, Wild Growth / Starfire 4, Lifebloom
    -- / Moonfire 5. Nature's Swiftness Q, Convoke G, Ironbark E, Innervate
    -- R, Tranquility Shift-1, Dash Meta-Q. Nature's Cure and Rebirth are
    -- left to your unit frames' click casting.
    barLayout = {
        { slot = 1,  key = "1",       macro = { name = "OB Rejuv", spells = { 774, 93402 }, mouseover = true },
          note = "Rejuvenation (mouseover): most pressed, 5+ out for Abundance; Sunfire on an enemy target" },
        { slot = 2,  key = "2",       macro = { name = "OB Regrowth", spells = { 8936, 5176 }, mouseover = true },
          note = "Regrowth (mouseover): on Clearcasting and spot healing; Wrath on an enemy target" },
        { slot = 3,  key = "3",       macro = { name = "OB Swiftmend", spells = { 18562, 197626 }, mouseover = true },
          note = "Swiftmend (mouseover): on cooldown, Rejuvenation after it; Starsurge on an enemy target" },
        { slot = 4,  key = "4",       macro = { name = "OB WildGrowth", spells = { 48438, 197628 }, mouseover = true },
          note = "Wild Growth (mouseover): often (~4 a minute); Starfire on an enemy target" },
        { slot = 5,  key = "5",       macro = { name = "OB Lifebloom", spells = { 33763, 8921 }, mouseover = true },
          note = "Lifebloom (mouseover): always up, refresh in its last 4.5s; Moonfire on an enemy target" },
        { slot = 6,  key = "Q",       spellId = 132158, note = "Nature's Swiftness: about once a minute, then Regrowth" },
        { slot = 7,  key = "G",       spellId = 391528, note = "Convoke the Spirits: about once a minute, spend Soul of the Forest first" },
        { slot = 8,  key = "E",       macro = { name = "OB Ironbark", spells = { 102342 }, mouseover = true },
          note = "Ironbark (mouseover): the tank, or whoever is about to take a hit" },
        { slot = 67, key = "R",       spellId = 29166,  note = "Innervate: early and often in M+" },
        { slot = 61, key = "Shift-1", spellId = 740,    note = "Tranquility: ramp Rejuvenations first, before the big hit" },
        { slot = 62, key = "Shift-2", macro = { name = "OB VortexR", spells = { 102793 }, cursor = true },
          note = "Ursol's Vortex at your cursor (72% of top M+ runs)" },
        { slot = 63, key = "Shift-3", spellId = 132469, note = "Typhoon: knock a pack back (M+)" },
        { slot = 64, key = "Shift-4", spellId = 2908,   note = "Soothe: enrage" },
        { slot = 66, key = "Shift-Q", spellId = 99,     note = "Incapacitating Roar: stop a pack (M+)" },
        { slot = 70, key = "F",       spellId = 102401, note = "Wild Charge: movement" },
        { slot = 71, key = "Shift-F", spellId = 106898, note = "Stampeding Roar: group speed" },
        { slot = 55, key = "`",       spellId = 22812,  note = "Barkskin: defensive" },
        { slot = 56, key = "Shift-`", spellId = 22842,  note = "Frenzied Regeneration: in Bear Form (98% of top M+ runs use it)" },
        -- Bear Form: survive a hit, as Guardian's bear bar does
        { slot = 97,  key = "1",       spellId = 33917,  note = "Mangle" },
        { slot = 98,  key = "2",       spellId = 77758,  note = "Thrash" },
        { slot = 99,  key = "3",       spellId = 8921,   note = "Moonfire" },
        { slot = 100, key = "4",       spellId = 213771, note = "Swipe: AoE" },
        { slot = 102, key = "Q",       spellId = 22842,  note = "Frenzied Regeneration: heal yourself through a hit" },
        { slot = 104, key = "E",       spellId = 192081, note = "Ironfur: against physical damage" },
        -- Cat Form: as Feral's cat bar
        { slot = 73,  key = "1",       spellId = 5221,   note = "Shred" },
        { slot = 74,  key = "2",       spellId = 22568,  note = "Ferocious Bite at 5 combo points" },
        { slot = 75,  key = "3",       spellId = 1822,   note = "Rake: keep it up" },
        { slot = 76,  key = "4",       spellId = 1079,   note = "Rip at 5 combo points, if talented" },
        { slot = 77,  key = "5",       spellId = 213764, note = "Swipe: AoE" },
        -- Prowl: the Cat Form bar again, so stealth doesn't blank it
        { slot = 85,  key = "1",       spellId = 5221,   note = "Shred" },
        { slot = 86,  key = "2",       spellId = 22568,  note = "Ferocious Bite at 5 combo points" },
        { slot = 87,  key = "3",       spellId = 1822,   note = "Rake: keep it up" },
        { slot = 88,  key = "4",       spellId = 1079,   note = "Rip at 5 combo points, if talented" },
        { slot = 89,  key = "5",       spellId = 213764, note = "Swipe: AoE" },
        -- Every Druid: Dash on Meta-Q, Prowl on Meta-E. Rebirth is a Shift-click on unit frames.
        { slot = 54,  key = "Meta-Q",  spellId = 1850,   alt = { 252216 }, note = "Dash (Tiger Dash if talented): movement" },
        { slot = 53,  key = "Meta-E",  spellId = 5215,   note = "Prowl: open from stealth" },
    },

    -- Forms: Meta-1 to Meta-4 on the stance bar's first four buttons, which
    -- the game fills with Bear, Cat, Travel, then Moonkin Form.
    stanceKeys = { "Meta-1", "Meta-2", "Meta-3", "Meta-4" },

    -- The movable cheat sheet (/ob sheet). Method 12.1.5, Wildstalker.
    rotationSheet = {
        { title = "Priority (Method)", lines = {
            { spellId = 33763,  text = "Lifebloom always up on one target, refresh in its last 4.5s" },
            { spellId = 18562,  text = "Swiftmend on cooldown, ideally on your Lifebloom target" },
            { spellId = 774,    text = "Soul of the Forest: Rejuvenation on someone with 2 others near" },
            { spellId = 48438,  text = "Wild Growth often, mind your mana" },
            { spellId = 774,    text = "Keep 5+ Rejuvenations out (Abundance); Symbiotic Bloom targets first" },
            { spellId = 8936,   text = "Regrowth on Clearcasting and for spot healing" },
        } },
        { title = "Cooldowns", lines = {
            { spellId = 391528, text = "Convoke about once a minute; spend Soul of the Forest first" },
            { spellId = 132158, text = "Nature's Swiftness into Regrowth for someone low" },
            { spellId = 740,    text = "Tranquility: ramp Rejuvenations, then before the big hit" },
            { spellId = 102342, text = "Ironbark the tank or a target about to take a hit" },
        } },
        { title = "M+", content = "dungeon", lines = {
            { spellId = 29166,  text = "Innervate early and often in big pulls" },
            { spellId = 93402,  text = "Damage between heals (~10 a minute): Sunfire, Moonfire" },
            { spellId = 5176,   text = "Wrath, Starsurge, Starfire: the heal keys cast them on an enemy target" },
            { spellId = 774,    text = "Pre-HoT before damage, Swiftmend and Wild Growth as it hits" },
        } },
    },

    -- Flourish is the raid build, Grove Guardians the M+ one (each under
    -- 15% in the other).
    contentTalents = { raid = { 197721 }, dungeon = { 1226140 } },

    -- Stats: Method. Raid: Haste = Mastery > Crit >= Vers. M+: Haste >
    -- Mastery > Vers > Crit.
    statPriority = { HASTE = 1, MASTERY = 1, CRIT = 3, VERS = 4 },
    contentStatPriorities = {
        raid    = { HASTE = 1, MASTERY = 1, CRIT = 3, VERS = 4 },
        dungeon = { HASTE = 1, MASTERY = 2, VERS = 3, CRIT = 4 },
    },

    keyLayoutLabels = { st = "Single", aoe = "Group", stLong = "Single Target", aoeLong = "Group Healing" },

    -- Key Layout page. st / aoe tier: 1 = core (best keys), 2 = regular,
    -- 3 = cooldown, nil = unused.
    keyLayout = {
        { spellId = 774,    st = 1, aoe = 1, note = "Most pressed" },
        { spellId = 8936,   st = 1, aoe = 2, note = "Spot heal, Clearcasting" },
        { spellId = 18562,  st = 1, aoe = 1, note = "On cooldown" },
        { spellId = 48438,           aoe = 1, note = "Group heal" },
        { spellId = 33763,  st = 1, aoe = 2, note = "Always up" },
        { spellId = 132158, st = 2, aoe = 2, note = "About once a minute" },
        { spellId = 391528, st = 2, aoe = 2, note = "About once a minute" },
        { spellId = 102342, st = 3,          note = "External" },
        { spellId = 740,             aoe = 3, note = "Raid cooldown" },
        { spellId = 29166,  st = 3, aoe = 3, note = "Mana" },
        { spellId = 22812,  st = 3, aoe = 3, note = "Defensive" },
    },
})
