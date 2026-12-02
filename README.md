<p align="center">
  <img src="media/icon.svg" width="96" alt="OffBeat"/>
</p>

<h1 align="center">OffBeat</h1>

<p align="center">Buff and rotation tracker for World of Warcraft with shareable, data-driven profiles.</p>

---

## What it does

OffBeat is a single addon framework that tracks buffs on party members **or** your own rotation accuracy - depending on the profile loaded for your spec. Profiles are pure data: no code, just spell IDs and rules. Import and export them like WeakAura strings. It's meant to codify the guide from [method.gg](https://method.gg).

**Buff tracking** (e.g. Augmentation Evoker): countdown bars for party buffs, uptime percentages, Gantt-chart timeline, cast warnings. While the game hides other players' auras in combat, the bars keep what they had and your own casts (Prescience) put the buff on its target for its base duration.

**Rotation tracking** (e.g. Windwalker Monk, Frost DK, Ret Paladin): ability history strip, mistake detection, key cooldown alerts, proc tracking, cast log with export.

**Key Layout**: a settings tab that shows which spells deserve your best keys, for single target and AoE, next to your current keybinds.

**Rotation sheet** (every spec): a small movable panel with the guide's priority list, one line per spell with its icon and the key it's bound to.

**Training** (e.g. Demonology Warlock): coaching for your big cooldown windows, scored against goals and casts-per-minute benchmarks taken from top Warcraft Logs parses, with a report panel at the end of each session.

A profile can use any combination.

## Included profiles

| Addon | Spec | Type |
|-------|------|------|
| OffBeat_Evoker | Augmentation Evoker | Buff tracking, Rotation (Eruption / empowers / Breath of Eons inside Ebon Might), Breath of Eons countdown (Fire Breath, Upheaval ready), Key Layout; Training (Breath of Eons: Fire Breath + Upheaval; per-dungeon M+ benchmarks) |
| OffBeat_Evoker | Preservation Evoker | Rotation (Flameshaper), one bar layout for raid and M+ (mouseover heals), idle Temporal Anomaly / Dream Breath / Fire Breath, Key Layout; Training (Dream Breath loop: Temporal Anomaly + Echo / Emerald Blossom; per-dungeon M+ benchmarks) |
| OffBeat_Monk | Mistweaver Monk | Rotation (Conduit / Yu'lon raid, Conduit / Chi-Ji M+), one bar layout for raid and M+ (heal on mouseover, damage on an enemy target), idle Rushing Wind Kick / Rising Sun Kick / Celestial Conduit / Yu'lon, Key Layout; Training (Yu'lon ramp: Enveloping Mist + Rushing Wind Kick; Chi-Ji: Rising Sun Kick + Blackout Kick; per-dungeon M+ benchmarks) |
| OffBeat_Monk | Brewmaster Monk | Rotation (Shado-Pan raid, Master of Harmony M+; Blackout Combo), Invoke Niuzao countdown, bar layout, Key Layout; Training (Niuzao, raid: Breath of Fire + Keg Smash; per-dungeon M+ benchmarks) |
| OffBeat_Monk | Windwalker Monk | Rotation (Conduit of the Celestials, Combo Strikes; Dance of Chi-Ji and Blackout Kick! procs), Invoke Xuen countdown (Zenith ready), bar layout, Key Layout; Training (Zenith: Fists of Fury + Rising Sun Kick raid, Spinning Crane Kick M+; per-dungeon M+ benchmarks) |
| OffBeat_DeathKnight | Blood Death Knight | Rotation (San'layn and Deathbringer; Bone Shield, Runic Power, Crimson Scourge, Boiling Point), bar layout, Key Layout; per-boss and per-dungeon M+ benchmarks |
| OffBeat_DeathKnight | Frost Death Knight | Rotation (Rime, Breath with Pillar), Pillar countdown (runes, Runic Power), Key Layout; Training (Pillar of Frost: runes pooled, Obliterate / Frostscythe; per-dungeon M+ benchmarks) |
| OffBeat_DeathKnight | Unholy Death Knight | Rotation (San'layn; Dark Transformation, Sudden Doom), bar layout, Key Layout; Training (Dark Transformation; per-dungeon M+ benchmarks) |
| OffBeat_Paladin | Retribution Paladin | Rotation (Herald, Divine Toll inside wings), wings countdown (Execution Sentence, Divine Toll ready), bar layout, Key Layout; Training (wings: Final Verdict / Divine Storm + Hammer of Wrath; per-dungeon M+ benchmarks) |
| OffBeat_Paladin | Holy Paladin | Rotation (Herald raid, Lightsmith M+), one bar layout for raid and M+ (mouseover heals; Word of Glory / Eternal Flame heals a friend, Shield of the Righteous hits an enemy), idle Beacon of Virtue / Divine Toll / Avenging Wrath / Judgment, Key Layout; Training (Avenging Wrath: Eternal Flame + Holy Shock in raid, Holy Power spenders in M+; per-dungeon M+ benchmarks) |
| OffBeat_DemonHunter | Havoc Demon Hunter | Rotation (Aldrachi Reaver), Metamorphosis countdown (Eye Beam, Vengeful Retreat ready), bar layout, Key Layout; Training (Metamorphosis: Annihilation + Death Sweep, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_DemonHunter | Vengeance Demon Hunter | Rotation (Annihilator; Untethered Rage), bar layout, Key Layout; per-boss and per-dungeon M+ benchmarks |
| OffBeat_DemonHunter | Devourer Demon Hunter | Rotation (Void-Scarred or Annihilator, sheet per tree), bar layout, Key Layout; per-boss and per-dungeon M+ benchmarks |
| OffBeat_Shaman | Elemental Shaman | Rotation (Farseer; Flame Shock or Voltaic Blaze by boss), Ascendance countdown (Stormkeeper, Ancestral Swiftness ready), bar layout, Key Layout; Training (Ascendance: Lava Burst, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_Shaman | Enhancement Shaman | Rotation (Stormbringer, no Lava Lash in Ascendance), bar layout, Key Layout; Training (Ascendance: Windstrike + Maelstrom spenders, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_Shaman | Restoration Shaman | Rotation (Totemic; Farseer works too), one bar layout for raid and M+ (heal on mouseover, damage on an enemy target), idle Surging Totem / Nature's Swiftness / Unleash Life, Key Layout; Training (Ascendance in raid, Healing Tide Totem in M+; per-dungeon M+ benchmarks) |
| OffBeat_Warlock | Affliction, Demonology, Destruction | Rotation, Pet Spenders & Demonic Art / Fiendish Cruelty procs, bar layouts, Key Layout, pet warnings; Training (Darkglare, Tyrant, Infernal; per-dungeon M+ benchmarks) |
| OffBeat_Mage | Arcane Mage | Rotation (Sunfury), Arcane Surge countdown (Touch of the Magi ready), bar layout, Key Layout; Training (Arcane Surge: Barrage, Missiles, Prismatic Bolt; per-dungeon M+ benchmarks) |
| OffBeat_Mage | Fire Mage | Rotation (Sunfury, no Fireball in Combustion), Combustion countdown (Meteor, Fire Blast ready), bar layout, Key Layout; Training (Combustion: Pyroblast / Flamestrike + Fire Blast, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_Mage | Frost Mage | Rotation (Spellslinger on single-target bosses, Frostfire on cleave and M+), bar layout, Key Layout; Training (Frozen Orb: Ice Lance, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_Priest | Discipline Priest | Rotation (Voidweaver raid, Oracle M+, picked by your talents outside instances; Power of the Dark Side, Weal and Woe, Entropic Rift; no Ultimate Penitence without Mind Blast), bar layout (mouseover shields and heals; Flash Heal or Shadow Mend on one key), Key Layout; Training (Evangelism ramp: Flash Heal first in raid, Penance after, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_Priest | Holy Priest | Rotation (Oracle), bar layout (mouseover heals, one layout for raid and M+), Surge of Light, Key Layout; Training (Apotheosis: Serenity + Benediction, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_Priest | Shadow Priest | Rotation (Archon, as nearly every top raider; Voidweaver sheet when you don't know Halo; Mind Flay: Insanity), Voidform countdown (Halo, Power Infusion ready), bar layout (Power Infusion on yourself or a mouseover), Key Layout; Training (Voidform: Shadow Word: Madness + Void Volley, raid and M+; per-dungeon M+ benchmarks from the Archon runs) |
| OffBeat_Warrior | Arms Warrior | Rotation (Slayer, as every top player; Colossus sheet when you know Demolish; Sudden Death, Heroic Strike, Battlelord), Avatar countdown (Colossus Smash, Bladestorm ready), bar layout, Key Layout; Training (Colossus Smash: Mortal Strike + Bladestorm, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_Warrior | Protection Warrior | Rotation (Mountain Thane, as every top M+ run; Colossus sheet when you know Demolish; Shield Block, Ignore Pain, Revenge!, Violent Outburst, Thunder Blast), Avatar countdown (Demoralizing Shout, Shield Charge ready), bar layout, Key Layout; Training (Avatar: Shield Slams, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_Druid | Balance Druid | Rotation (Elune's Chosen, as the top players; Keeper of the Grove sheet when you know Force of Nature; Starweaver and Touch the Cosmos procs), Incarnation countdown (Fury of Elune ready), bar layout on the Moonkin Form bar, Key Layout; Training (Incarnation: Starsurge / Starfall + Fury of Elune, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_Druid | Feral Druid | Rotation (Wildstalker raid with Convoke, Druid of the Claw M+ with Incarnation; Apex Predator's Craving and Sudden Ambush procs), Berserk countdown (Tiger's Fury, Convoke ready), one bar layout for raid and M+ on the Cat Form and Prowl bars, Key Layout; Training (Berserk: Ferocious Bite + Convoke in raid, Incarnation: Ferocious Bite / Ravage + Primal Wrath in M+; per-dungeon M+ benchmarks) |
| OffBeat_Druid | Guardian Druid | Rotation (Elune's Chosen; Red Moon raid, Twin Moonfire M+; Galactic Guardian and Gore procs), Incarnation countdown (Lunar Beam ready), bar layout on the Bear Form bar, Key Layout; Training (Incarnation: Mangle + Thrash, raid and M+; per-dungeon M+ benchmarks) |
| OffBeat_Druid | Restoration Druid | Rotation (Wildstalker with Convoke; Soul of the Forest, Clearcasting and Nature's Swiftness procs), one bar layout for raid and M+ (heal on mouseover, damage on an enemy target), idle Convoke / Nature's Swiftness, Key Layout; per-boss and per-dungeon M+ benchmarks |

## Stat priority

The stat priority panel has moved to its own addon, **[Statisfaction](https://github.com/alde/statisfaction)**. OffBeat profiles can still set `statPriority` / `heroStatPriorities`; when Statisfaction is installed it uses them over its built-in table. `contentStatPriorities = { raid = {...}, dungeon = {...} }` sets one per content, following `/ob mode` (Mistweaver: Haste > Crit in raid, Haste > Mastery in M+, from the ratings top players wear).

## Installation

Install **OffBeat** (the core) plus whichever `OffBeat_<Class>` addons you need. Each class addon must be its own folder in `Interface/AddOns/` - the CurseForge packager handles this automatically via `move-folders`.

**From source** (development): clone the repo into your AddOns directory, then symlink the satellites so WoW can find them:

```bash
cd Interface/AddOns/OffBeat
./dev_install.sh        # macOS/Linux
.\dev_install.ps1       # Windows (creates junctions)
```

Panels ignore the mouse while OffBeat is locked, so clicks and camera drags go through to the world; their own buttons (close, `<` `>`) still work. Unlock to move them, or hold Shift and drag one while locked (out of combat only, so Shift keybinds in combat don't grab panels). The training report is the exception: it only opens when you ask for it, so it always takes clicks and can be dragged.

## Commands

| Command | Action |
|---------|--------|
| `/ob` | Open settings |
| `/ob show` | Toggle display panel |
| `/ob timeline` | Toggle timeline |
| `/ob lock` | Lock/unlock frames |
| `/ob profile <name>` | Switch profile |
| `/ob test` | Inject test data |
| `/ob training` | Toggle cooldown window coaching (stays on through /reload) |
| `/ob report` | Show the training report (the session so far while training is on) |
| `/ob bars` | Show this spec's bar layout; `/ob bars apply` puts the spells on your bars (out of combat); `/ob bars raid` / `mythic` for specs with both; `/ob bars clear 1-3` empties whole bars (Edit Mode numbers, 1-8; bar 1 with its form pages) |
| `/ob sheet` | Show or hide this spec's rotation cheat sheet |
| `/ob gear` | Check your enchants and gems against what top players of your spec use |
| `/ob pi` | Priests: who Power Infusion is pointed at; `/ob pi <name>` locks an assignment, `/ob pi auto` goes back to picking |
| `/ob specs` | Rotation complexity (1-5) of every installed spec, simplest first, with the reason |
| `/ob idledebug` | What the idle cooldown check sees right now for each tracked cooldown (ready or not, and whether it read the cooldown or fell back on your last cast) |
| `/ob mode` | Raid or Mythic+ advice: `auto` (by instance, the default), `raid` or `mythic` (everywhere, e.g. on a dummy before a key) |


## Creating a profile

A profile is a Lua table registered with `OffBeat:RegisterProfile({...})`. Create a new `OffBeat_<Class>` addon with a `.toc` that depends on OffBeat, and a single `.lua` file:

```lua
local OffBeat = _G.OffBeat

OffBeat:RegisterProfile({
    meta = {
        name = "My Spec",
        specId = 123,       -- WoW specialization ID
        version = 1,
        author = "You",
    },

    -- Pick the sections you need:

    -- Buff tracking (party buffs)
    trackedBuffs = { { spellId = 12345, name = "Buff", color = {1,1,1}, category = "primary", baseDuration = 10 } },
    alerts = { { type = "missing_buff", spellId = 12345, name = "Buff" } },
    castWarnings = { { castNames = {"Spell"}, requireBuff = 12345, buffName = "Buff" } },

    -- Rotation tracking (personal casts)
    rotationSpells = { { spellId = 11111 }, { spellId = 22222 } },
    mistakes = { { type = "repeat_cast", name = "Mastery Break" } },
    trackedAuras = { { spellId = 99999, name = "Proc", baseDuration = 15 } },
    keyCooldown = { spellId = 99999, name = "Big CD", duration = 20 },
    idleCooldowns = { { spellId = 55555, name = "Cooldown" } },
    procTracking = { { procAura = 99999, consumeSpells = { 11111 }, window = 0.5, name = "Proc" } },

    -- Key Layout page: tier per context, 1 = core, 2 = regular, 3 = cooldown, nil = unused
    keyLayout = { { spellId = 11111, st = 1, aoe = 2, note = "Filler", alt = { 11112 } } },
    keyLayoutLabels = { st = "ST", aoe = "AoE", stLong = "Single Target", aoeLong = "AoE" }, -- optional

    -- Training (see below)
    windows = { { name = "Big CD", trigger = 99999, duration = 20,
                  goals = { { name = "Spender", spells = { 22222 }, min = 6 } } } },
    benchmarks = { source = "top parses", rates = { { name = "Spender", spells = { 22222 } } },
        encounters = { [1234] = { name = "Some Boss", values = { { 10, 11, 12 } } } } },
})
```

Profiles can be exported as `!OB1!` strings from the settings panel and shared in chat or on the web.

## Bar layout

`/ob bars` shows a profile's `barLayout` (which spell goes on which key) and `/ob bars apply` puts them on your bars. An entry can be a macro that picks between spells two builds don't share, so one key works for both: `{ slot = 67, key = "R", macro = { name = "OB Havoc/Cata", spells = { 80240, 152108 } } }` becomes a per-character macro `/cast [known:Havoc] Havoc; Cataclysm`. Add `cursor = true` to cast at the mouse (`[@cursor]`), e.g. `macro = { name = "OB Rain", spells = { 5740 }, cursor = true }`.

Druid forms swap the main bar for a form page (Cat Form 73-84, Prowl 85-96, Bear Form 97-108, Moonkin Form 109-120), and the sheet and Key Layout read those slots under the main bar's keys. `formBars = { "bear" }` puts a profile's main bar entries (slots 1-12) on those pages too, so a key casts the same spell in or out of form: Feral uses Cat Form and Prowl, Balance Moonkin Form. Guardian lays out each page itself instead: tanking spells on Bear Form, heals on caster form (Resto's keys), cat spells on Cat Form (Feral's keys). Every Druid layout also puts Dash on Meta-Q. Combat res (Rebirth, Raise Ally, Soulstone) and friendly dispels stay off the bars: they're click-cast from the unit frames.

The stance bar fills itself with the forms you know, so instead of placing them a profile can bind keys to its buttons: `stanceKeys = { "Meta-1", "Meta-2", "Meta-3", "Meta-4" }` puts Meta-1 on stance button 1 and so on when you `/ob bars apply`. The Druid profiles do this, which gives Bear, Cat, Travel and (when you know it) Moonkin Form on Meta-1 to Meta-4.

Every layout also puts your race's active racial on T (slot 68, bottom left bar button 8) unless the profile uses that slot; Gift of the Naaru goes there as a mouseover macro, like the heals below.

Healers can use mouseover macros: `macro = { name = "OB Vivify", spells = { 116670 }, mouseover = true }` becomes `/cast [@mouseover,help,nodead][help,nodead][@player] Vivify` (the unit under the mouse, else your target if it's friendly, else you, so it still heals while you target an enemy). `mouseover = { ids }` puts only those spells on a friendly mouseover and falls through to the next: Arms' `spells = { 198304, 100 }, mouseover = { 198304 }` becomes `/cast [@mouseover,help,nodead,known:Intercept] Intercept; Charge`. `mouseover = "harm"` does the same for enemies: Warriors' `spells = { 384110 }, alt = { 64382 }, mouseover = "harm"` becomes `/cast [@mouseover,harm,nodead][] Wrecking Throw` (or Shattering Throw if that's the one you took): the enemy under the mouse, else your target.

A layout can differ between raid and Mythic+: entries with `content = "raid"` or `"dungeon"` belong to that layout only (the rest to both), so a slot can hold Vivify in raid and Spinning Crane Kick in a key. The content mode decides which (`/ob mode`; dungeons and delves are Mythic+), and when it changes (entering a raid, a key or a delve, `/ob mode`, or swapping to a raid / M+ talent loadout outside instances) OffBeat asks whether to swap the layout on your bars (out of combat; off on the Keys & Bars tab). Or pick one with `/ob bars raid apply` / `/ob bars mythic apply`. No profile uses it any more: every spec has one layout for raid and M+, so a key does the same thing in both. Where the builds' buttons differ, healers' heal keys deal damage when you target an enemy and the mouse isn't on a friend (`spells = { 116670, 100780 }, mouseover = true` becomes `/cast [@mouseover,help,nodead][help,nodead] Vivify; [harm,nodead] Tiger Palm; [@player] Vivify`), and a spell only one build takes keeps its key while the other build skips it. Macros cast what a talent turned a spell into (Word of Glory is Eternal Flame for Herald), and `alt = { ids }` on a mouseover macro stands in for a heal you don't know (Shadow Mend for Flash Heal).

## Rotation sheet

Profiles with a `rotationSheet` get a movable cheat sheet panel: sections (e.g. single target, AoE) of lines, each with the spell's icon, your keybind for it (read from your bars, `--` when it isn't on one) and a short instruction. Lines for spells you don't know are hidden.

```lua
rotationSheet = {
    { title = "Single target", lines = {
        { spellId = 445468, alt = { 348 }, text = "Wither: keep it up" },
        { text = "A tip with no spell" },
    } },
}
```

A section can be limited to a talent build or a kind of content: `known = { ids }` shows it only when you know one of those spells, `unknown = { ids }` only when you know none, and `content = "raid"` / `"dungeon"` only for that content. Destruction uses this for Hellcaller vs Diabolist and raid cleave vs M+ packs, Mistweaver for its raid and M+ playstyles.

Which content applies is the **content mode** (`/ob mode`, or the "Raid or Mythic+" card on your spec's Overview tab). `auto` reads the instance: raid sections in a raid, dungeon sections in a dungeon or a delve (where you'd play your M+ build). Outside instances it follows your talents when the profile names tell-tale ones (`contentTalents = { raid = { 322118 }, dungeon = { 325197 } }`: Mistweaver's Yu'lon vs Chi-Ji), so swapping loadouts swaps the sheet, idle alerts, stat priority and offers the matching bar layout; otherwise both apply. `raid` and `mythic` pick one everywhere, so you can practise the M+ sheet on a dummy. Idle cooldowns take the same field (`{ spellId = 443028, name = "Celestial Conduit", content = "raid" }`), and fights outside a boss or key are compared with `benchmarks.dungeonOverall` when the mode is Mythic+.

`/ob sheet` (or your spec's Overview tab in `/ob`) shows or hides it per spec, and it can hide itself in combat. Drag it while frames are unlocked; locked, it lets clicks through to the world. Filled in for every spec.

## Settings

`/ob` opens the settings window. The sidebar has three entries:

- **Your current spec**, with tabs: **Overview** (profile, what OffBeat does for this spec, rotation sheet, Blizzard's next-spell icon), **Alerts** (main cooldown and countdown, mistakes and procs, idle cooldowns, moving and pet warnings), **Training**, **Keys & Bars** (the bar layout with a button that puts it on your bars, and the key layout) and **Gear**. A spec only gets the tabs its profile uses.
- **Panels**: how each on-screen element looks, shared by every spec: ability history, main cooldown icon, warning text, next spell icon, timelines, buff panel, and the border and background of all panels (a flat 1px line by default).
- **General**: behaviour, slash commands, profile import / export.

## Key Layout

Profiles with a `keyLayout` section get a key layout on the **Keys & Bars** tab in settings (`/ob`). It lists the guide's rotation spells grouped by how often you press them (core, regular, cooldown), marks whether each is used in single target, AoE or both, and shows your current keybind so you can see what's on a bad key: red means a core or regular spell is unbound, amber means a core spell sits behind a modifier. Spells you haven't talented are hidden by default, and hero-tree replacements (Immolate -> Wither) collapse into one row. `alt` lists fallback IDs for spells that have changed ID.

`keyLayoutLabels` renames the two contexts, e.g. `{ st = "Single", aoe = "Group", stLong = "Single Target", aoeLong = "Group Healing" }` for a healer; without it they're ST / AoE.

Filled in for every spec.

## Training

Training coaches your big cooldown windows and compares your casting with top players. It's off by default and never saved: `/ob training` (or the toggle on your spec's **Training** tab) turns it on until you turn it off or log out. A `/reload` keeps it on, along with the session so far.

Only combat counts, and in a raid only boss encounters count (setting on the Training tab), so you can leave it on for a whole raid night: trash is ignored, and the report groups the session boss by boss. Outside raids (target dummies) every fight counts. A Mythic+ run counts as one fight: every pull folds into it, its length is time in combat, and the report marks it timed, over time or abandoned. Every profile with benchmarks has dungeon numbers too (the top 40 timed runs per dungeon, Oct 2026), so a run is compared with that dungeon's top runs.

How to use it:

1. Turn it on and fight a target dummy (or a boss).
2. When you press the window's cooldown, OffBeat checks your setup (for Demonology: 5 Soul Shards pooled) and a counter shows the casts that matter inside the window against a goal.
3. Each window ends with a scorecard in chat; each fight ends with a summary and your casts per minute against the profile's benchmarks.
4. Turn training off and a **report panel** sums up the session, one page per pull (marked kill or wipe). `<` and `>` step through them, and clicking the page counter lists every pull to jump to. Each page has one bar per window against its goal (with the top players' median for that boss) and one bar per benchmark spell over that boss's top players' middle half. `/ob report` shows the session so far while training is on (opening on the latest pull), otherwise the last report.

Goals can be adjusted per spec on the Training tab, so you can start with one you can reach and raise it as you improve.

Training also turns on combat logging for the session (setting on the Training tab), so it can be uploaded to Warcraft Logs and compared afterwards. It only turns off a log it started itself, and warns if Advanced Combat Logging is off, which Warcraft Logs needs.

### Windows

Casting `trigger` opens a window for `duration` seconds. `setup` checks are judged when you press the trigger (same conditions as mistake rules); a check the game won't let OffBeat read shows as `?`, never as a miss. `goals` count casts inside the window. `note` is shown on the Training tab. If combat ends before the window runs out (the boss dies), the window only counts when you had already reached the goal; otherwise it's left out of the score and shown greyed out as "early". `content = "raid"` / `"dungeon"` limits a window to that content, so two windows can share a trigger (Holy Paladin's wings: Eternal Flame in raid, Holy Power spenders in M+).

```lua
windows = { {
    name = "Tyrant", trigger = 265187, duration = 25,
    note = "Pool shards and cores, then spend everything on Hand of Gul'dan.",
    setup = { { name = "5 Soul Shards", when = { power = "SoulShards", min = 5 } } },
    goals = { { name = "Hand of Gul'dan", spells = { 105174 }, min = 8 } },
} }
```

### Benchmarks

Casts per minute from top parses, per boss. `rates` says what is measured; each encounter (keyed by its encounter ID, the boss ID Warcraft Logs uses) lists `{ low, median, high }` per rate, where low/high are the middle half. `window` is the top players' median goal count per window on that boss. `overall` covers fights that aren't a boss encounter, like target dummies. A boss without data gets no comparison rather than another boss's numbers. `all = true` counts every `rotationSpells` cast; a fight reaches a benchmark when your rate is at least `low`.

`dungeons` does the same for Mythic+ runs (and `dungeonOverall` for dummies with `/ob mode mythic`), keyed by instance ID (the 8th return of `GetInstanceInfo`, which is also Warcraft Logs' zone ID for the dungeon), with rates per minute in combat. A rate with no number (`nil` in its place) is left out for that boss or dungeon, so one profile can measure raid and M+ spells.

```lua
benchmarks = {
    source = "top heroic parses per boss",
    rates = {
        { name = "Rotation casts",  all = true },
        { name = "Hand of Gul'dan", spells = { 105174 } },
    },
    encounters = {
        [3492] = { name = "Ula'tek", window = 8, values = { { 40.5, 41.5, 42.7 }, { 12.7, 13.1, 13.6 } } },
    },
    overall = { name = "all heroic bosses", values = { { 42, 44, 46 }, { 13, 14, 15 } } },
}
```

Demonology's goals and benchmarks come from the top Demonology parses for every heroic boss in The Venomous Abyss on Warcraft Logs (October 2026).

### Pet

Specs with a permanent pet (`pet = { quickSummon = 333889 }`) get a warning when the pet dies in combat, when a pull starts without one, and when it drops under 35% health, with a reminder to use the quick-summon spell (Fel Domination) first if you know it. Each can be turned off on your spec's Alerts tab. While training, every fight's report page shows how many times the pet died and how long you were without one.

Healer specs get neither idle cooldown alerts nor the moving nudge below while you're not in a group or raid: with nobody to heal they'd only be noise. `/ob idledebug` says when that's why it's quiet.

### While moving

A profile can list spells that are worth casting on the move (`movingCasts = { { spellId = 264178, name = "Demonbolt" } }`). When you've been moving for 1.5 seconds without casting and one of them is instant and usable right now (Demonbolt with a Demonic Core), OffBeat flashes "Moving: Demonbolt is instant", once per stretch of movement. Delay, sound and on/off are on your spec's Alerts tab.

### Keep it up

A profile with `upkeep` nags when a buff you should keep up drops:

```lua
upkeep = { { aura = 192081, name = "Ironfur", tanking = true } }
```

In combat the buff counts as up when the game shows it on you, else by its `castAuras` model (see below), which the profile has to have. Once it has been down for a second, "Ironfur down: E" flashes with your key for it and a sound plays, then again every 3 seconds until it's back. It only nags in a raid or a running Mythic+ key, so questing, dummies and normal dungeons stay quiet. `tanking` keeps it quiet unless you're tanking something (an off-tank in raid isn't nagged); when the game won't say, it nags. On/off and the sound are on your spec's Alerts tab. Filled in for Guardian Druid: the top Guardians keep Ironfur up 97% of the fight.

### Failed presses

A profile with `failNudges` says what to press instead when a press fails, e.g. Obliterate with no runes:

```lua
failNudges = {
    { error = "runes", spells = { 49020, 207230 }, name = "Obliterate with no runes",
      text = "No runes: Howling Blast on Rime, else Frost Strike" },
    { error = "range", spells = { 49020, 49143 }, name = "Melee out of range",
      text = "Out of range: Howling Blast on Rime, Glacial Advance" },
}
```

`error` is `"runes"` (Not enough runes), `"range"` (Out of range), `"essence"` (Not enough essence) or `"moving"` (Can't do that while moving). The hint flashes in the text warning frame at most every few seconds while you keep pressing, and each stretch of failed presses counts once (as `name`) in the training report. It reads the game's own error message, so it works while combat information is hidden. On/off is on your spec's Alerts tab.

### Countdown

A profile with `prep` gets a small panel in combat that counts down to its main cooldown and shows what you should be holding when it comes up, green when you have it, red when you don't (? when the game won't say):

```lua
prep = {
    spellId = 51271, name = "Pillar", cooldown = 45, lead = 5,
    hint = "Hold runes: Frost Strike, Obliterate only on Killing Machine",
    checks = {
        { name = "Runes", power = "Runes", min = 3 },
        -- only shown when this cooldown comes up with it (Breath turns)
        { name = "Runic Power", power = "RunicPower", min = 60,
          with = { spellId = 1249658, name = "Breath", cooldown = 90 },
          -- the same press casts Reaper's Mark (+20) first, when it's ready
          credit = { spellId = 439843, amount = 20, cooldown = 45 } },
        -- a spell that should be off cooldown too: green when it will be
        -- ready in time, red with how many seconds late (hidden if unknown)
        { name = "Fire Breath", ready = 357208, cooldown = 30 },
    },
}
```

It shows from `lead` seconds before the spell is ready until you cast it. Time left comes from the cooldown when the game reveals it, otherwise from your last cast plus `cooldown`. On/off and the number of seconds are on your spec's Alerts tab; unlock frames to move it. Filled in for Frost Death Knight (Pillar of Frost), Augmentation Evoker (Breath of Eons, with Fire Breath and Upheaval ready) Elemental Shaman (Ascendance, with Stormkeeper and Ancestral Swiftness ready), Fire Mage (Combustion, with Meteor and Fire Blast ready), Arcane Mage (Arcane Surge, with Touch of the Magi ready), Havoc Demon Hunter (Metamorphosis, with Eye Beam and Vengeful Retreat ready) Windwalker Monk (Invoke Xuen, with Zenith ready), Brewmaster Monk (Invoke Niuzao), Shadow Priest (Voidform, with Halo and Power Infusion ready), Arms Warrior (Avatar, with Colossus Smash and Bladestorm ready) Protection Warrior (Avatar, with Demoralizing Shout and Shield Charge ready) Balance Druid (Incarnation, with Fury of Elune ready), Feral Druid (Berserk, with Tiger's Fury and Convoke ready) and Guardian Druid (Incarnation, with Lunar Beam ready).

## Power Infusion target (Priests)

Discipline and Holy point their `OB PI` macro (Shift-2 in their bar layouts) at a DPS for you. After every pull (boss pulls only in a raid: trash doesn't tell you who to buff on the boss) and on a ready check, OffBeat reads Blizzard's damage meter and picks by damage, weighted by how often top priests Power Infuse that spec when it's in the group: the top 40 heroic parses per boss for raid, the top 40 timed runs per dungeon for M+ (Warcraft Logs, November 2026; Enhancement, Marksmanship and the Warlocks lead, Shadow and Augmentation are almost never picked). The macro becomes `/cast [@mouseover,help,nodead][@Name,help,nodead][] Power Infusion`, so mouseover still wins, and chat says who and which of their cooldowns top priests pair it with ("Zap (Arcane Mage, #2 in damage; with Arcane Surge / Touch of the Magi)"). Shadow's `OB PI` is left alone: top Shadow priests cast it on themselves with Voidform, so it stays `[@mouseover,help,nodead][]`.

The game hides other players' damage in combat and macros can't change in combat, so the pick is made between pulls and holds for the whole pull. `/ob pi <name>` locks an assignment, `/ob pi auto` goes back to picking; the toggle is on the spec's Overview tab. About half of top priests' Power Infusions go on themselves; OffBeat leaves that call to you.

## Rotation complexity

Every profile gets a 1-5 rating of how much its rotation asks of you, shown on your spec's Overview tab and, for all installed specs at once, with `/ob specs` (simplest first). It's worked out from the profile itself, so every spec is judged the same way:

- **Buttons**: spells on the Key Layout's core and regular tiers
- **Pace**: the top players' rotation casts a minute (the benchmarks)
- **Conditions**: cheat-sheet priority lines that hang on a proc, a stack count or a threshold, for one playthrough (one hero tree, one kind of content; the opener doesn't count)
- **Juggling**: idle-alert cooldowns, countdown checks and buffs you keep on allies
- **Splits**: separate sheets per hero tree, separate raid / M+ bars

Each factor is scaled over the range the current profiles span and weighted (conditions most, splits least); the cut points (in `Complexity.lua`) split the October 2026 profiles into roughly equal fifths, so 1 means among the simplest rotations OffBeat covers and 5 among the most demanding. The line after the score names what drives it, e.g. "Fire Mage: 3/5 Moderate: 71 casts a minute, but only 7 buttons in the rotation". It reads what top players do, so it says how much the rotation asks, not how forgiving the spec is when you play it badly. A profile can override it: `complexity = { score = 3, note = "why" }`.

## Gear

The **Gear** tab in settings (and `/ob gear`) lists, for every spec, the enchants and gems the top 15 heroic Ula'tek players of that spec use (healers ranked by healing), with how many of them use each, and checks them against what you have on: OK, a different enchant, missing, or empty sockets. The data is in `GearData.lua`, generated from Warcraft Logs.

## Buffs from your casts

Since 12.1 the game hides aura data in combat, your own buffs included. A profile can say how a buff follows from your casts, and OffBeat uses that whenever it can't see the real aura (mistake rules, window setup, cast warnings, the buff panel):

```lua
castAuras = {
    { aura = 395296, cast = 395152, duration = 14, max = 20, grace = 4,   -- Ebon Might
      extend = { { spell = 395160, by = 1.4 }, { spell = 357208, by = 1.5 } } },
}
```

Casting `cast` puts `aura` up for `duration` seconds (a recast while it's up adds to what's left, at most `max` from now); while it's up each `extend` spell adds `by` seconds. It still counts as up for `grace` seconds past the estimate, so a rough estimate can hide a mistake but not invent one. `talents = { { spell = 393611, by = 2 } }` lengthens `duration` and `max` while you know that talent (Guardian's Ironfur with Ursoc's Endurance). `/ob auradebug` shows what the game reports and what the estimate says.

## Mistake types

| Type | Rule | Example |
|------|------|---------|
| `repeat_cast` | Same spell cast twice in a row | Windwalker mastery break |
| `bad_cast` | One of `spells` cast while every condition in `when` holds | Frost Strike at 2 Killing Machine, Heart Strike at 75+ Runic Power |

`when` is one condition or a list of them (all must hold). Six kinds:

```lua
{ aura = 264173, minStacks = 4 }              -- aura up, optional stack range; absent = true for "not up"
{ power = "RunicPower", min = 75 }            -- Enum.PowerType name or number, min and/or max
{ combat = true }                             -- in or out of combat
{ hardcast = true }                           -- the cast had a cast bar (not instant)
{ moving = false }                            -- standing still when you pressed it
{ recent = 51271, within = 12, absent = true } -- you did (or, absent, didn't) cast this in the last N seconds
{ recent = 190319, within = 10, after = 1.5 } -- ... and at least `after` seconds ago
```

Conditions are judged when the cast is sent, so costs and consumed procs don't skew the result, and only casts that succeed are counted. A value the game won't reveal (secret) never matches, so it can hide a mistake but never invent one; that includes "aura not up" while the game hides auras. Prefer `hardcast` over "proc aura absent" for instant-on-proc spells: it doesn't depend on reading auras. `recent` is read from your own casts and judged when the cast completes, so it also works while auras are hidden, and the earlier spells of a macro have counted by then (Frost: "Breath without Pillar").

With training on, each pull's mistakes are counted and shown on the training report page (and in the chat summary).

## License

MIT
