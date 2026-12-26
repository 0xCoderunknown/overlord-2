part of 'exploration_controller.dart';

extension ExplorationCombatExtension on ExplorationController {
  /// Ensures the hidden Power Strike threshold is rolled (`5–8` hits).
  void _recordPowerStrikeCharge() {
    if (player.powerStrikeArmed) return;
    if (player.powerStrikeTarget <= 0) {
      player.powerStrikeTarget = 5 + generator.rng.nextInt(4); // 5..8
    }
    player.powerStrikeHits++;
    if (player.powerStrikeHits >= player.powerStrikeTarget) {
      player.powerStrikeArmed = true;
    }
  }

  /// Unleashes the armed Power Strike (`2.0×–3.5×` random damage) on the active enemy.
  Future<int> triggerPowerStrike() async {
    if (!canTriggerPowerStrike) return 0;
    final combat = activeCombat!;
    final mult = 2.0 + generator.rng.nextDouble() * 1.5; // 2.0x..3.5x
    final pDmg = combat.executePlayerStrike(damageMultiplier: mult);
    player.powerStrikeArmed = false;
    player.powerStrikeHits = 0;
    player.powerStrikeTarget = 5 + generator.rng.nextInt(4); // fresh 5..8
    sessionPowerStrikes++;

    final roomEpoch = _roomEpoch;
    final combatEpoch = _combatEpoch;
    final label = 'POWER -$pDmg';

    if (combat.enemy.isDead) {
      _isProcessingRound = false;
      isAutoCombatActive = false;
      _combatEpoch++;
      isAttackingHero = true;
      isShakingEnemy = true;
      enemyDamagePopup = label;
      lastEventLog = '"POWER STRIKE! (${mult.toStringAsFixed(1)}x) -$pDmg DMG!"';
      _notify();

      if (!await _wait(const Duration(milliseconds: 500), roomEpoch: roomEpoch)) {
        return pDmg;
      }
      isAttackingHero = false;
      isShakingEnemy = false;
      activeBanter = null;
      isHeroReplyingToBanter = false;
      isEnemyLyingOnGround = true;
      _notify();

      if (!await _wait(const Duration(milliseconds: 1000), roomEpoch: roomEpoch)) {
        return pDmg;
      }
      isEnemyLyingOnGround = false;
      await _handleCombatVictory();
      return pDmg;
    }

    isAttackingHero = true;
    isShakingEnemy = true;
    enemyDamagePopup = label;
    lastEventLog = '"POWER STRIKE! (${mult.toStringAsFixed(1)}x) -$pDmg DMG!"';
    _notify();

    await _wait(
      const Duration(milliseconds: 400),
      roomEpoch: roomEpoch,
      combatEpoch: combatEpoch,
    );
    isAttackingHero = false;
    isShakingEnemy = false;
    _notify();
    return pDmg;
  }

  // --------------------------------------------------------------------------
  // AUTO-BATTLER ENGINE & CADENCE WITH DEATH ANIMATIONS
  // --------------------------------------------------------------------------
  void startAutoCombat() {
    if (activeCombat == null ||
        activeCombat!.status != CombatStatus.inProgress) {
      return;
    }
    if (isAutoCombatActive) return;
    isAutoCombatActive = true;
    _runAutoCombatLoop();
    _notify();
  }

  void pauseAutoCombat() {
    isAutoCombatActive = false;
    _combatEpoch++;
    _notify();
  }

  void toggleAutoCombat() {
    if (isAutoCombatActive) {
      pauseAutoCombat();
    } else {
      startAutoCombat();
    }
  }

  Future<void> _playBanterCallAndResponse(
    BanterExchange exchange, {
    required int roomEpoch,
    required int combatEpoch,
  }) async {
    activeBanter = exchange;
    isHeroReplyingToBanter = false;
    _notify();

    if (!await _wait(
      const Duration(milliseconds: 2000),
      roomEpoch: roomEpoch,
      combatEpoch: combatEpoch,
    )) {
      return;
    }
    if (activeBanter != exchange) return;
    isHeroReplyingToBanter = true;
    _notify();

    await _wait(
      const Duration(milliseconds: 1400),
      roomEpoch: roomEpoch,
      combatEpoch: combatEpoch,
    );
  }

  Future<void> _playHeroDeathSequence({required int roomEpoch}) async {
    if (!await _wait(
      const Duration(milliseconds: 500),
      roomEpoch: roomEpoch,
    )) {
      return;
    }
    isHeroLyingOnGround = true;
    _notify();

    if (!await _wait(
      const Duration(milliseconds: 1000),
      roomEpoch: roomEpoch,
    )) {
      return;
    }
    isDefeatScreenVisible = true;
    _notify();
  }

  Future<void> _runAutoCombatLoop() async {
    final roomEpoch = _roomEpoch;
    final combatEpoch = _combatEpoch;

    bool combatStillValid() =>
        !_disposed &&
        roomEpoch == _roomEpoch &&
        combatEpoch == _combatEpoch &&
        activeCombat != null &&
        activeCombat!.status == CombatStatus.inProgress;

    // Wait for cross-room walk-in before enemy aggros
    if (isScoutWalking) {
      if (!await _wait(
            Duration(milliseconds: walkDurationMs),
            roomEpoch: roomEpoch,
            combatEpoch: combatEpoch,
          ) ||
          !combatStillValid()) {
        return;
      }
    }

    isEnemyAggroed = true;
    if (activeCombat!.enemy.isBoss) {
      isBossIntroActive = true;
    }
    _notify();

    // Wait for boss intro banner (1250ms) or brief room breathing space (450ms)
    final entryDelay = activeCombat!.enemy.isBoss ? 1250 : 450;
    if (!await _wait(
          Duration(milliseconds: entryDelay),
          roomEpoch: roomEpoch,
          combatEpoch: combatEpoch,
        ) ||
        !combatStillValid()) {
      isBossIntroActive = false;
      _notify();
      return;
    }
    if (isBossIntroActive) {
      isBossIntroActive = false;
      _notify();
    }

    await _playBanterCallAndResponse(
      BanterEngine.buildExchange(
        enemy: activeCombat!.enemy,
        round: 1,
        isLowHp: player.currentHp <= (player.maxHp * 0.25).ceil(),
        seed: currentFloorIndex * 7 + currentRoomIndex,
        scoutName: player.name,
        usedLines: _usedBanterLines,
      ),
      roomEpoch: roomEpoch,
      combatEpoch: combatEpoch,
    );
    if (!combatStillValid()) return;

    while (isAutoCombatActive && combatStillValid()) {
      if (_isProcessingRound) return;
      _isProcessingRound = true;

      final nextRound = activeCombat!.roundCount + 1;
      if (nextRound >= 2) {
        await _playBanterCallAndResponse(
          BanterEngine.buildExchange(
            enemy: activeCombat!.enemy,
            round: nextRound,
            isLowHp: player.currentHp <= (player.maxHp * 0.25).ceil(),
            seed: currentFloorIndex * 7 + currentRoomIndex,
            scoutName: player.name,
            usedLines: _usedBanterLines,
          ),
          roomEpoch: roomEpoch,
          combatEpoch: combatEpoch,
        );
        if (!combatStillValid()) {
          _isProcessingRound = false;
          return;
        }
      } else {
        // Phase 1: Player's Turn anticipation
        if (!await _wait(
              const Duration(milliseconds: 1000),
              roomEpoch: roomEpoch,
              combatEpoch: combatEpoch,
            ) ||
            !combatStillValid()) {
          _isProcessingRound = false;
          return;
        }
      }

      final pDmg = activeCombat!.executePlayerStrike();
      _recordPowerStrikeCharge();
      final hitLabel = activeCombat!.lastPlayerStrikeCrit
          ? 'CRIT -$pDmg'
          : (activeCombat!.lastPlayerStrikePest ? 'PEST -$pDmg' : '-$pDmg');

      // Check if enemy reached 0 HP: 0.5s standing -> 1.0s lying on ground -> scrap
      if (activeCombat!.enemy.isDead) {
        _isProcessingRound = false;
        isAutoCombatActive = false;
        isAttackingHero = true;
        isShakingEnemy = true;
        enemyDamagePopup = hitLabel;
        _notify();

        if (!await _wait(
          const Duration(milliseconds: 500),
          roomEpoch: roomEpoch,
          combatEpoch: combatEpoch,
        )) {
          return;
        }
        isAttackingHero = false;
        isShakingEnemy = false;
        activeBanter = null;
        isHeroReplyingToBanter = false;
        lastEventLog = null;
        isEnemyLyingOnGround = true;
        _notify();

        if (!await _wait(
          const Duration(milliseconds: 1000),
          roomEpoch: roomEpoch,
          combatEpoch: combatEpoch,
        )) {
          return;
        }
        isEnemyLyingOnGround = false;

        await _handleCombatVictory();
        return;
      }

      isAttackingHero = true;
      isShakingEnemy = true;
      enemyDamagePopup = hitLabel;
      _notify();

      if (!await _wait(
        const Duration(milliseconds: 400),
        roomEpoch: roomEpoch,
        combatEpoch: combatEpoch,
      )) {
        _isProcessingRound = false;
        return;
      }
      isAttackingHero = false;
      isShakingEnemy = false;
      _notify();

      // 3-second tactical gap before Enemy's turn
      _isProcessingRound = false;
      if (!await _wait(
            const Duration(seconds: 3),
            roomEpoch: roomEpoch,
            combatEpoch: combatEpoch,
          ) ||
          !combatStillValid()) {
        return;
      }
      _isProcessingRound = true;

      // Phase 2: Enemy's Turn anticipation
      if (!await _wait(
            const Duration(milliseconds: 1000),
            roomEpoch: roomEpoch,
            combatEpoch: combatEpoch,
          ) ||
          !combatStillValid()) {
        _isProcessingRound = false;
        return;
      }

      final result = activeCombat!.executeEnemyStrike(pDmg);
      isAttackingEnemy = true;
      isShakingHero = !result.heroDodged;
      heroDamagePopup = result.heroDodged
          ? 'DODGE!'
          : (result.enemyDamageDealt > 0
              ? '-${result.enemyDamageDealt}'
              : 'BLOCKED');
      _notify();

      if (!await _wait(
        const Duration(milliseconds: 400),
        roomEpoch: roomEpoch,
        combatEpoch: combatEpoch,
      )) {
        _isProcessingRound = false;
        return;
      }
      isAttackingEnemy = false;
      isShakingHero = false;
      _notify();

      // Check if hero reached 0 HP: 0.5s standing -> 1.0s lying on ground -> defeat
      if (result.status == CombatStatus.defeat) {
        _isProcessingRound = false;
        isAutoCombatActive = false;
        _notify();
        await _playHeroDeathSequence(roomEpoch: roomEpoch);
        return;
      }

      // 3-second tactical gap before Player's next turn
      _isProcessingRound = false;
      if (!await _wait(
        const Duration(seconds: 3),
        roomEpoch: roomEpoch,
        combatEpoch: combatEpoch,
      )) {
        return;
      }
    }
  }

  Future<void> _handleCombatVictory() async {
    final targetRoom = currentRoom;
    isAutoCombatActive = false;
    isEnemyAggroed = false;
    isShakingEnemy = false;
    isAttackingHero = false;
    isAttackingEnemy = false;
    activeBanter = null;
    isHeroReplyingToBanter = false;

    final slain = targetRoom.enemy;
    if (slain != null) {
      sessionKills++;
      if (slain.kind == EnemyKind.mutatedRat) sessionRatsKilled++;
      if (slain.isBoss) sessionBossesKilled++;
    }

    targetRoom.scrapPile = generator.generateScrapPile(
      (currentFloorIndex - building.groundFloorIndex).abs(),
      unlockedIds: building.unlockedIds,
      isHaunted: building.isHaunted,
      maxLootTier: building.maxLootTier,
      bonusLootChance: player.trait == ScoutTrait.scavenger ? 10 : 0,
    );
    targetRoom.state = RoomState.cleared;
    _revealAdjacentRooms(currentFloorIndex, currentRoomIndex);
    _checkFallenScoutRescue();
    _resetIdleTimer();
    _notify();
  }

  void executeCombatRound() {
    if (activeCombat == null || player.isDead || isDefeatScreenVisible) return;
    final result = activeCombat!.executeRound();
    lastEventLog = result.narrative;
    if (result.status == CombatStatus.victory) {
      _handleCombatVictory();
    } else if (result.status == CombatStatus.defeat) {
      isAutoCombatActive = false;
      _playHeroDeathSequence(roomEpoch: _roomEpoch);
    }
    _notify();
  }
}
