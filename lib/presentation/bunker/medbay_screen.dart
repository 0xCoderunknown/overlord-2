import 'package:material_ui/material_ui.dart';
import '../../core/app_theme.dart';
import '../../core/pixel_theme.dart';
import '../../data/game_database.dart';
import '../../domain/models.dart';
import '../../engine/bunker_manager.dart';
import '../widgets/terminal/terminal_button.dart';
import '../widgets/terminal/terminal_container.dart';
import 'widgets/overseer_widgets.dart';

/// Visual 3-Bed Vault Medbay:
/// - Displays up to 3 physical recovery cots holding face cards of scouts below 100% HP.
/// - Tapping an occupied bed opens the patient dossier with animated injection bars
///   for **Stimpak** (HP / injury / sickness) and **De-Addiction Kit** (Buffout).
class MedbayScreen extends StatefulWidget {
  final BunkerManager bunkerManager;

  const MedbayScreen({super.key, required this.bunkerManager});

  @override
  State<MedbayScreen> createState() => _MedbayScreenState();
}

class _MedbayScreenState extends State<MedbayScreen> {
  @override
  void initState() {
    super.initState();
    widget.bunkerManager.addListener(_onUpdate);
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.bunkerManager.removeListener(_onUpdate);
    super.dispose();
  }

  List<ScoutStarter> _patients() {
    return GameDatabase.starters.where((s) {
      if (!widget.bunkerManager.isStarterUnlocked(s)) return false;
      final st = widget.bunkerManager.statsFor(s.id);
      return !st.isAvailable ||
          st.savedHp != null ||
          st.condition != ScoutCondition.healthy;
    }).take(BunkerManager.maxMedbayBeds).toList();
  }

  void _openPatientDossier(ScoutStarter starter) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _PatientDossierDialog(
        bunker: widget.bunkerManager,
        starter: starter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bunker = widget.bunkerManager;
    final patients = _patients();
    final stimCount = bunker.getStashItemCount('c_medkit');
    final buffCount = bunker.getStashItemCount('c_buffout');

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: const BunkerAppBar(
        title: 'INFIRMARY • MEDBAY',
        titleColor: PixelTheme.elevatorCyan,
      ),
      body: SafeArea(
        left: false,
        right: false,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 6,
                children: [
                  Text(
                    'OCCUPIED BEDS: ${patients.length}/${BunkerManager.maxMedbayBeds}',
                    style: AppTheme.retroText(
                      color: patients.isNotEmpty
                          ? PixelTheme.warningAmber
                          : PixelTheme.neonGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'STIMPAK: $stimCount  •  DE-ADDICTION KIT: $buffCount',
                    style: AppTheme.retroText(
                      color: PixelTheme.elevatorCyan,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < BunkerManager.maxMedbayBeds; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: i < patients.length
                            ? _OccupiedBedCard(
                                starter: patients[i],
                                stats: bunker.statsFor(patients[i].id),
                                bedNumber: i + 1,
                                onTap: () => _openPatientDossier(patients[i]),
                              )
                            : _EmptyBedCard(bedNumber: i + 1),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Scouts below 100% HP heal +35% max HP per rested run, or tap a bed to inject a Stimpak instantly.',
                textAlign: TextAlign.center,
                style: AppTheme.retroText(
                  color: PixelTheme.textMuted,
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyBedCard extends StatelessWidget {
  final int bedNumber;
  const _EmptyBedCard({required this.bedNumber});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgBlack,
        border: Border.all(color: PixelTheme.borderPixel, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'BED 0$bedNumber',
            style: AppTheme.retroText(
              color: PixelTheme.borderPixel,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Icon(
            Icons.bed_outlined,
            color: PixelTheme.borderPixel,
            size: 40,
          ),
          const SizedBox(height: 10),
          Text(
            '[ EMPTY COT ]',
            style: AppTheme.retroText(
              color: PixelTheme.textMuted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _OccupiedBedCard extends StatelessWidget {
  final ScoutStarter starter;
  final CharacterStats stats;
  final int bedNumber;
  final VoidCallback onTap;

  const _OccupiedBedCard({
    required this.starter,
    required this.stats,
    required this.bedNumber,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hp = stats.displayHp(starter.maxHp);
    final ratio = starter.maxHp > 0 ? hp / starter.maxHp : 0.0;
    final isCrit = stats.condition == ScoutCondition.dead || ratio <= 0.25;
    final accent = isCrit
        ? PixelTheme.alertRed
        : (stats.condition == ScoutCondition.addicted
            ? PixelTheme.warningAmber
            : PixelTheme.elevatorCyan);
    final statusLabel = stats.condition != ScoutCondition.healthy
        ? stats.condition.name.toUpperCase()
        : 'BRUISED';

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.bgBlack,
          border: Border.all(color: accent, width: 1.5),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'BED 0$bedNumber',
                  style: AppTheme.retroText(
                    color: PixelTheme.textMuted,
                    fontSize: 9,
                  ),
                ),
                Text(
                  statusLabel,
                  style: AppTheme.retroText(
                    color: accent,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(6),
                color: PixelTheme.roomUnrevealed,
                child: Image.asset(
                  starter.portraitAsset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.none,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              starter.name.toUpperCase(),
              style: AppTheme.retroText(
                color: AppTheme.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              '$hp / ${starter.maxHp} HP',
              style: AppTheme.retroText(
                color: accent,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: PixelTheme.roomVoid,
              color: accent,
            ),
            const SizedBox(height: 6),
            Text(
              '[ TAP TO TREAT ]',
              style: AppTheme.retroText(
                color: PixelTheme.neonGreen,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientDossierDialog extends StatefulWidget {
  final BunkerManager bunker;
  final ScoutStarter starter;

  const _PatientDossierDialog({
    required this.bunker,
    required this.starter,
  });

  @override
  State<_PatientDossierDialog> createState() => _PatientDossierDialogState();
}

class _PatientDossierDialogState extends State<_PatientDossierDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _injectCtrl;
  String? _activeLabel;
  bool _isInjecting = false;
  String? _resultNote;

  @override
  void initState() {
    super.initState();
    _injectCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void dispose() {
    _injectCtrl.dispose();
    super.dispose();
  }

  Future<void> _runInjection({
    required String label,
    required bool Function() apply,
    required String successText,
  }) async {
    if (_isInjecting) return;
    setState(() {
      _isInjecting = true;
      _activeLabel = label;
      _resultNote = null;
    });
    await _injectCtrl.forward(from: 0.0);
    if (!mounted) return;
    final ok = apply();
    setState(() {
      _isInjecting = false;
      _activeLabel = null;
      _resultNote = ok ? successText : 'SUPPLY UNAVAILABLE.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final bunker = widget.bunker;
    final starter = widget.starter;
    final stats = bunker.statsFor(starter.id);
    final hp = stats.displayHp(starter.maxHp);
    final needsStim = stats.condition == ScoutCondition.injured ||
        stats.condition == ScoutCondition.sick ||
        (stats.condition == ScoutCondition.healthy && stats.savedHp != null);
    final needsDetox = stats.condition == ScoutCondition.addicted;
    final stimCount = bunker.getStashItemCount('c_medkit');
    final buffCount = bunker.getStashItemCount('c_buffout');

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: TerminalContainer(
          borderColor: PixelTheme.elevatorCyan,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    color: AppTheme.bgBlack,
                    child: Image.asset(
                      starter.portraitAsset,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.none,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          starter.name.toUpperCase(),
                          style: AppTheme.retroText(
                            color: AppTheme.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'HP: $hp/${starter.maxHp} • ${stats.condition.name.toUpperCase()}',
                          style: AppTheme.retroText(
                            color: PixelTheme.elevatorCyan,
                            fontSize: 10.5,
                          ),
                        ),
                        if (stats.recoveryRunsLeft > 0)
                          Text(
                            'REST ETA: ${stats.recoveryRunsLeft} RUN(S)',
                            style: AppTheme.retroText(
                              color: PixelTheme.warningAmber,
                              fontSize: 9.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_isInjecting) ...[
                Text(
                  _activeLabel ?? 'INJECTING...',
                  textAlign: TextAlign.center,
                  style: AppTheme.retroText(
                    color: PixelTheme.neonGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedBuilder(
                  animation: _injectCtrl,
                  builder: (_, _) => LinearProgressIndicator(
                    value: _injectCtrl.value,
                    minHeight: 10,
                    backgroundColor: AppTheme.bgBlack,
                    color: PixelTheme.neonGreen,
                  ),
                ),
              ] else ...[
                if (_resultNote != null) ...[
                  Text(
                    _resultNote!,
                    textAlign: TextAlign.center,
                    style: AppTheme.retroText(
                      color: PixelTheme.neonGreen,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (needsStim) ...[
                  TerminalButton(
                    text: 'INJECT STIMPAK ($stimCount IN STASH)',
                    borderColor: stimCount > 0
                        ? PixelTheme.neonGreen
                        : PixelTheme.borderPixel,
                    textColor: stimCount > 0
                        ? PixelTheme.neonGreen
                        : PixelTheme.borderPixel,
                    padding: 10,
                    onPressed: stimCount > 0
                        ? () => _runInjection(
                              label: 'INJECTING STIMPAK...',
                              apply: () => bunker.treatScoutInMedbay(starter.id),
                              successText:
                                  '${starter.name.toUpperCase()} RESTORED TO 100% HP!',
                            )
                        : null,
                  ),
                  const SizedBox(height: 8),
                ],
                if (needsDetox) ...[
                  TerminalButton(
                    text: 'DE-ADDICTION KIT ($buffCount IN STASH)',
                    borderColor: buffCount > 0
                        ? PixelTheme.warningAmber
                        : PixelTheme.borderPixel,
                    textColor: buffCount > 0
                        ? PixelTheme.warningAmber
                        : PixelTheme.borderPixel,
                    padding: 10,
                    onPressed: buffCount > 0
                        ? () => _runInjection(
                              label: 'ADMINISTERING DE-ADDICTION KIT...',
                              apply: () =>
                                  bunker.cureAddictionWithBuffout(starter.id),
                              successText:
                                  '${starter.name.toUpperCase()} CURED OF ADDICTION!',
                            )
                        : null,
                  ),
                  const SizedBox(height: 8),
                ],
                if (!needsStim && !needsDetox)
                  Text(
                    'PATIENT STABLE — READY FOR DEPLOYMENT.',
                    textAlign: TextAlign.center,
                    style: AppTheme.retroText(
                      color: PixelTheme.neonGreen,
                      fontSize: 10.5,
                    ),
                  ),
              ],
              const SizedBox(height: 10),
              TerminalButton(
                text: 'CLOSE',
                borderColor: AppTheme.grey,
                textColor: AppTheme.grey,
                padding: 6,
                onPressed: _isInjecting ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
