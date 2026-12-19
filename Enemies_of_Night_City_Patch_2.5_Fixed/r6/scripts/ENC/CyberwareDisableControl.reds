// CyberwareDisableControl.reds — Restrict cyberware disabling to Bosses & MaxTac (7-15s duration, 45s cooldown)

@addField(PlayerPuppet)
private let m_encLastCyberwareDisableTime: Float;

@addField(PlayerPuppet)
private let m_encHasCyberwareDisableCooldown: Bool;

private func EncIsCyberwareDisableEffect(seID: TweakDBID) -> Bool {
  return seID == t"CyberwareMalfQuickhackEffect"
    || seID == t"OdaCyberwareDeactivateEffect"
    || seID == t"SasquatchCyberwareDeactivateEffect"
    || seID == t"SmasherCounterhackQuickhackEffect"
    || seID == t"AIQuickHackStatusEffect.HackCyberware"
    || seID == t"AIQuickHackStatusEffect.HackCyberware_Hard"
    || seID == t"AIQuickHackStatusEffect.HackCyberware_VeryHard"
    || seID == t"AIQuickHackStatusEffect.HackCyberware_MaxTac"
    || seID == t"BaseStatusEffect.CyberwareMalfunction"
    || seID == t"BaseStatusEffect.CyberwareMalfunctionLvl1"
    || seID == t"BaseStatusEffect.CyberwareMalfunctionLvl2"
    || seID == t"BaseStatusEffect.CyberwareMalfunctionLvl3"
    || seID == t"BaseStatusEffect.CyberwareMalfunctionLvl4"
    || seID == t"BaseStatusEffect.CyberwareMalfunctionLvl4PlusPlus"
    || seID == t"BaseStatusEffect.BossCyberwareMalfunction"
    || seID == t"BaseStatusEffect.BossCyberwareMalfunctionLvl1"
    || seID == t"BaseStatusEffect.BossCyberwareMalfunctionLvl2"
    || seID == t"BaseStatusEffect.BossCyberwareMalfunctionLvl3"
    || seID == t"BaseStatusEffect.BossCyberwareMalfunctionLvl4"
    || seID == t"BaseStatusEffect.BossCyberwareMalfunctionLvl4PlusPlus";
}

private func EncIsBossOnlyCyberwareEffect(seID: TweakDBID) -> Bool {
  return seID == t"OdaCyberwareDeactivateEffect"
    || seID == t"SasquatchCyberwareDeactivateEffect"
    || seID == t"SmasherCounterhackQuickhackEffect";
}

private func EncIsBossOrMaxTac(game: GameInstance, instigatorID: EntityID) -> Bool {
  let puppet: wref<NPCPuppet> = GameInstance.FindEntityByID(game, instigatorID) as NPCPuppet;
  if !IsDefined(puppet) {
    return false;
  };
  let rarity: gamedataNPCRarity = puppet.GetNPCRarity();
  let recID: TweakDBID = puppet.GetRecordID();
  return puppet.IsBoss()
    || puppet.IsMaxTac()
    || Equals(rarity, gamedataNPCRarity.Boss)
    || Equals(rarity, gamedataNPCRarity.MaxTac)
    || NPCManager.HasTag(recID, n"MaxTac_Prevention")
    || NPCManager.HasTag(recID, n"MaxTac")
    || NPCManager.HasTag(recID, n"Boss")
    || NPCManager.HasTag(recID, n"MiniBoss");
}

@wrapMethod(PlayerPuppet)
protected cb func OnStatusEffectApplied(evt: ref<ApplyStatusEffectEvent>) -> Bool {
  if IsDefined(evt) && IsDefined(evt.staticData) {
    let seID: TweakDBID = evt.staticData.GetID();
    if EncIsCyberwareDisableEffect(seID) {
      let game: GameInstance = this.GetGame();
      let instigatorPuppet: wref<NPCPuppet> = GameInstance.FindEntityByID(game, evt.instigatorEntityID) as NPCPuppet;
      let allowed: Bool = EncIsBossOrMaxTac(game, evt.instigatorEntityID);
      if !allowed && !IsDefined(instigatorPuppet) && EncIsBossOnlyCyberwareEffect(seID) {
        allowed = true;
      };
      if !allowed {
        StatusEffectHelper.RemoveStatusEffect(this, seID);
        return false;
      };

      let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(game));
      if this.m_encHasCyberwareDisableCooldown && now < this.m_encLastCyberwareDisableTime {
        this.m_encHasCyberwareDisableCooldown = false;
      };
      if this.m_encHasCyberwareDisableCooldown && (now - this.m_encLastCyberwareDisableTime) < 45.0 {
        StatusEffectHelper.RemoveStatusEffect(this, seID);
        return false;
      };

      this.m_encLastCyberwareDisableTime = now;
      this.m_encHasCyberwareDisableCooldown = true;

      let duration: Float = RandRangeF(7.0, 15.0);
      GameInstance.GetStatusEffectSystem(game).SetStatusEffectRemainingDuration(this.GetEntityID(), seID, duration);
    };
  };
  return wrappedMethod(evt);
}
