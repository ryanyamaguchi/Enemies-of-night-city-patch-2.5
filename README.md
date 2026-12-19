# Enemies of Night City — Patch 2.51 (v2.5.6)

Updated community patch for **Enemies of Night City** on Cyberpunk 2077 **Patch 2.51 (2.5.1)** (`3.0.88.65183`), resolving gameplay/TweakDB bugs, adding Redscript scanner integration for Shock Immunity, and ensuring full compatibility with **Cyber Engine Tweaks 1.39.2**, **RED4ext 1.32.0**, **Native Settings UI 1.97**, and **Redscript 0.5.32+ / 1.0.5**.

See [`BUG_ANALYSIS_REPORT.md`](./BUG_ANALYSIS_REPORT.md) for the complete root-cause investigation of all 8 reported play-testing bugs (including editable fixes and WolvenKit remediation steps for binary `.archive` assets) and the dependency compatibility audit.

## Patch 2.51 / v2.5.6 Changes

- **Duplicated Scanner Attributes Fix (All Factions — `Modules/Base.lua`, `r6/scripts/ENC/ShockImmunityScanner.reds`):**
  - Fixed `addToList` in `Modules/Base.lua` to compare `TweakDBID`/`CName` userdata values against Lua strings (via `sameFlatEntry`) and deduplicate existing entries in-place before writing, preventing duplicate flat entries on CET mod reloads.
  - Converted custom single-ability group definitions (`Sandy*AbilityGrp`, `KerezAbilityGrp`, `Subdermal*AbilityGrp`, `ShockAbilityGrp`, `SmokeNadeAbilityGrp`, immunity/utility groups, and `BleedAbilityGrp` / `BleedAbilityPackage.effectors`) from `addToList` to idempotent `TweakDB:SetFlat(..., {...})`.
  - Updated `ShockImmunityScanner.reds` (`NPCPuppet.CompileScannerChunks`) to deduplicate scanner ability records by both `TweakDBID` and `Loc_key_name` across archetype groups and character-level ability lists.
- **Cyberware Disabling Restriction (Bosses & MaxTac Only, 7–15s Duration, 45s Cooldown — `Modules/Base.lua`, `r6/scripts/ENC/CyberwareDisableControl.reds`):**
  - Stripped `GLP.DeactivateCyberware*`, `GLP.DeactivateDangerousCyberware*`, `GLP.DeactivateCyberdeck`, `GLP.DeactivateDangerousPerks`, and `DisableStat*` cyberware-disable modifiers from elemental weapon application effects (`BurnApplicationEffect`, `ShockApplicationEffect`, `PoisonApplicationEffect`, `BleedApplicationEffect`) and non-CyberwareMalfunction quickhacks (`BurnQuickhackEffect`, `OverloadQuickhackEffect`, `MeltQuickhackEffect`, `ContagionQuickhackEffect`).
  - Removed `Ability.CanCyberwareMalfunctionQuickHack` from regular/elite netrunner ability groups (`T2Netrunner`, `T2NetrunnerIconOnly`, `T3Netrunner`, `T3FastNetrunner`), preserving it on `T3NetrunnerIconOnly` (used by Boss and MaxTac netrunners).
  - Updated `CyberwareMalfQuickhackEffect` duration from `20s` to `12s` and preserved each effect's base package alongside the deactivate packages (`CyberwareMalfQuickhackEffect`, `OdaCyberwareDeactivateEffect`, `SasquatchCyberwareDeactivateEffect`).
  - Updated `QuickhackCyberwareMalf` cooldown from `40s` to `45s`, gated `QuickhackCyberwareMalfAction` / `QuickhackCyberwareMalfCoverAction` behind `BossOrMaxTacOR` (`Condition.IsBossNPCRarity` / `Condition.IsMaxTacNPCRarity`), and attached `QuickhackCyberwareMalfActionCooldown` (`45s`) to `SmasherNewCyberwareMalfQuickhackAction`.
  - Added `r6/scripts/ENC/CyberwareDisableControl.reds` to enforce at runtime on `PlayerPuppet.OnStatusEffectApplied` that cyberware-disabling status effects only apply from Boss or MaxTac sources (explicitly excluding `MaxTac_NotPrevention`-tagged elites), enforce a **45-second cooldown**, and bound duration to **7–15 seconds**.

## Patch 2.51 / v2.5.5 Changes

- **NPC Archetype, Equipment & Resistance Group Fixes (PR `#2` by `@Damthe`):**
  - **Militech heavy melee (`Modules\Base.lua`):** Set `MilitechT3HeavyMeleeArchetypeType.enumName` to `"HeavyMeleeT3"` instead of `"ArchetypeType.HeavyMeleeT3"`.
  - **Zaria Hughes (`Modules\Base.lua`):** Resolved `PsychoZaria` archetype `type` from `Character.maelstrom_fast_fmelee3_mantis_wa_elite.archetypeData`'s `.type` (`FastMeleeT3`) instead of hardcoded `_inline7` (secondary equipment pool).
  - **Sweet Dreams Scavenger (`Modules\EnemyVariety.lua`):** Resolved `Character.mq036_scavenger_regular_smg_wa.primaryEquipment` from `Character.maelstrom_fast_fmelee3_mantis_wa_elite.primaryEquipment` instead of hardcoded `_inline2` (stat modifier group).
  - **Dogtown Scavengers & Militech grenadier (`Modules\Base.lua`):** Moved `"BleedImmuneAbilityGrp"` from `statModifierGroups` into `abilityGroups` on `ep1_scavenger_elite2_shotgun_igla_ma_inline0`, `ep1_scavenger_elite2_shotgun_tactician_ma_inline0`, `ep1_scavenger_elite3_sniper2_grad_ma_inline0`, and `militech_tech_grenadier2_omaha_ma_rare_inline0`.
  - **Orbital Air robot guard (`Modules\EnemyVariety.lua`):** Fixed `OARobotMelee` archetype `type` from `"ArchetypeData.AndroidMeleeT2"` to `"ArchetypeType.AndroidMeleeT2"`.
  - **Dogtown fight drone & miniboss (`Modules\EnemyVariety.lua`):** Appended `VDBResStatModifierGrp` / `VDBHackResStatModifierGrp` (`we_ep1_05_fight_drone`) and `ScavResStatModifierGrp` / `ScavHackResStatModifierGrp` (`we_ep1_17_miniboss`) to `.statModifierGroups` instead of `.statModifiers`.

## Patch 2.51 / v2.5.4 Changes

- **Sandevistan-vs-Sandevistan AI Fix (`Modules\Base.lua`):**
  - **Restored `Sandy2AbilityGrp` on `MaxtHeavyRanged` & `NUSAHeavyRanged`:** Binary inspection of `ep1\characters\entities\corpo\corpo__max_tac_mb.ent` and `corpo__ep1_max_tac_mb.ent` (`ep1_2_gamedata.archive`) confirmed both heavy entity templates include `man_big` Sandevistan locomotion animsets (`sandevistan = True`, `hmg_locomotion = True`), while lacking `chargejump`/`jump_attack`/`madness` (`SE_Madness`). Restored `"Sandy2AbilityGrp"` to `MaxtHeavyRanged` and `NUSAHeavyRanged` while keeping `T3HeavyRangedNoJumpAbilityGrp` (no Charge Jump), omitting `BerserkAbilityGrp`, and keeping `MaxtHeavyAbilityList` (no Dodge), eliminating heavy MaxTac/NUSA T-posing without stripping their Sandevistan counter-activation.
  - **Removed Lockouts on `HumanoidSandyVersusSandySelector`:** Removed `"Condition.NotStatusEffectTypeStun"`, `"Condition.NotStatusEffectDefeated"`, and `"Condition.NotWounded"` from `HumanoidSandyVersusSandySelector` so Sandevistan-equipped skull/boss NPCs react immediately when the player triggers Sandevistan or Kerenzikov instead of stalling during hit reactions/stuns (`ReactionsActions.SandevistanVersusSandevistan` and `SandyVSandyTier0..3Action` have `animData = 0x0`, running pure VFX + TimeDilation subactions in parallel inside `combat_root.behavior` with zero animation risk).

## Patch 2.51 / v2.5.3 Changes

- **Misdirected TweakDB Write Fixes (PR `#1` by `@Damthe`):**
  - **Scavengers (`Modules\Base.lua`):** Targeted `Character.ep1_scavenger_grunt1_melee1_pipewrench_wa_inline4` instead of overwriting `fists_wa_inline0` a second time.
  - **Oda (`Modules\Base.lua`):** Assigned `OdaDodgeLeftNoKerezAction.startupSubActions` instead of overwriting `OdaDodgeRightNoKerezAction.startupSubActions`.
  - **Chimera (`Modules\Base.lua`):** Fixed `Attacks.ChimeraMetalstormPhysicalExplodingBullet.NPCAttack` to `"Attacks.ChimeraMetalstormExplodingBulletProjectile"`.
  - **Kurt Hansen (`Modules\Base.lua`):** Assigned `KurtKrauserBoss.Combo01MeleeAttackLight02_TakedownDefinition.startupSubActions` instead of overwriting `Light01_TakedownDefinition` twice.
  - **Barghest (`Modules\EnemyVariety.lua`):** Fixed `BargQuasarPimpPrimaryPrimaryEquipItemPoolEntry` typo to `BargQuasarPimpPrimaryEquipItemPoolEntry` in `BargSecondaryEquipItemPool.pool`.

## Patch 2.51 / v2.5.2 Changes

- **Cyberpunk 2077 Patch 2.51 (`3.0.88.65183`) & CET `1.39.0` Compatibility:**
  - Verified live boot and initialization under **CET `1.39.0`** (`cet_1_39_0.zip`) with zero Lua errors (`"Enemies of Night City loaded"`). Audited CET `1.39.0`–`1.39.2` changes (`6cc0edd` TweakDB reload handling, `4e4bdc2` RED4ext.SDK 1.1.0, `03d530e` overlay fix): zero Lua/Redscript changes needed, ENC uses no SQLite `load_extension`/`ATTACH` and no `Override()` hooks, and `json.lua` is unchanged.
  - Verified **RED4ext `1.32.0`** compatibility and combined isolated Redscript compilation (`BreakHold.reds`, `ShockImmunityScanner.reds` alongside **ArchiveXL `1.29.0`**, **TweakXL `1.13.0`**, **Codeware `1.22.0`**, and **Always First Equip `2.2.3`**) against Patch 2.51 `final.redscripts.bk` (`ExitCode = 0`, 0 errors, 0 warnings).
- **Reload Selector Loop Fix (`Modules\Base.lua`):** Fixed `AutoreloaderSelectorList` loop variable typo (`elseif weapon == ...` -> `elseif v == ...`, where `weapon` was `nil`) so `Corpo_*` / `Gang_*` Rifle, Shotgun, and Sniper archetypes receive their intended reload actions instead of falling through to SMG reloads, and removed the redundant pre-branch assignment that referenced non-existent `GenericArchetype.CoverReloadRifle` / `CoverReloadSniper`.
- **Invalid Record Fix (`Modules\Base.lua`):** Fixed non-existent `"Character.generic_shotgun_fshotgun2_palica_wa_inline5"` -> `"Character.generic_shotgun_fshotgun2_palica_ma_inline5"` in `generic_shotgun_fshotgun2_palica_ma_inline4` and `prevention_bountyhunter_shotgun_mb_inline8`.

## Summary of Fixes in Patch 2.5.1

- **Bug 1 (T-Posing Fixes — refined in `v2.5.4`):** Added `T3HeavyRangedNoJumpAbilityGrp` and `MaxtHeavyAbilityList` so unpatched `maxtac-heavy` and `NUSAHeavyRanged` NPCs no longer trigger unsupported Charge Jump / Berserk / Dodge actions (while preserving `Sandy2AbilityGrp` in `v2.5.4`); added stun/defeated/wounded/equip/defend/hit-timeout guards to `BerserkRangedActivationAction`, `Consumable*Action`, `DodgeAfterHitReaction*`, and `GenericMeleeDodge*`; reverted `Items.Base_Katana_NPC_Stats_inline1` `CanGuardBreak` to `0`.
- **Bug 2 (Frozen / Stalled AI Fixes):** Added `WoundImmuneAbility` to `HitReactionNormalAbilityGrp` and `HitReactionLightAbilityGrp`; removed `<30%` HP lockouts from `CatchUpSelector` and `ShotgunStrafeAroundTarget*`; restored `LowHealthRetreatSelector` + `GenericArchetype.RingSelector` fallback before `HoldPosition`; bounded `ReflectQuickhackPhase` (`duration = 4`) and set `useDurationFromAnimSlot = false` on ChargeJump / Berserk phases.
- **Bug 3 (Legendary Weapon Scaling Fix):** Fixed `createLegendaryWeapon` to stop double-applying `Quality.LegendaryQualityModifier` (which pushed quality to `8+` -> `Common`), added `scaleToPlayer = true` and `"AutoScalingItem"`, and stripped inherited `Quality.BrokenItem`.
- **Bug 4 (Smasher Debug Symbols Fix):** Removed `"fallback"` and `"weakspot_weak"` VFX from Smasher status effects, cleared inherited `SmasherBlackwallEffect.uiData`, and restored `LocKey(1182ull)` on Smasher's Arasaka reinforcements.
- **Bug 5 (Delayed Enemy Blocking Fix):** Restored `CombatDecorator.MeleeBlockState_inline1.duration` (`BlockStateCooldown`) from `10s` back to vanilla `1s`, removed `Condition.NotInStatesAttack` from `MeleeActions.MeleeBlockCondition_inline1.AND`, and restored `MeleeActions.MeleeBlockCondition_inline3`.
- **Bugs 6 & 7 (Smasher Dialogue & Final Wave — Binary Assets):** Documented exact `.scene`, `.behavior`, and `.questphase` CR2W root causes and WolvenKit steps in [`BUG_ANALYSIS_REPORT.md`](./BUG_ANALYSIS_REPORT.md).
- **Bug 8 (Shock Immunity & Scanner Menu):** Preserved Short Circuit immunity (`Items.GroundingPlating_inline3` + dynamic immunity modifiers) while enabling `Ability.HasElectrocuteImmunity.showInCodex = true` and adding `r6/scripts/ENC/ShockImmunityScanner.reds` so static and dynamic shock-immune enemies display **Shock Immunity** in the scanner UI.
- **Dependency Compatibility (CET 1.38.0 / Native Settings UI 1.97 / Redscript 0.5.32):** Added `nativeSettings` nil-guard fallback, isolated `ENCSettings` namespace, `config.lua` nil/table guards, `defaultSettings` + `tryCreateConfig` + `backwardComp` ordering, `"Modules/"` casing normalization, `BreachAction` guard when Breach Protocol is disabled, and `KurtHP` (`4.7`) / `SniperSpeed` (`400`) UI description fixes.

## Installation

1. Ensure the following dependencies are installed and up to date:
   - **Cyber Engine Tweaks** (`1.39.2`+ for Patch 2.51)
   - **Native Settings UI** (`1.97`+, optional fallback supported)
   - **Redscript** (`0.5.32`+ / `1.0.5`+)
   - **RED4ext** (`1.32.0`+ for Patch 2.51, when loading Redscript mods)
   - **REDmod** (if required by your setup)
2. Extract the contents of `Enemies_of_Night_City_Patch_2.5_Fixed.zip` (`archive/`, `bin/`, `r6/`) directly into your `Cyberpunk 2077` root folder.
