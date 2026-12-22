import 'package:material_ui/material_ui.dart';
import '../../core/app_theme.dart';
import '../../core/pixel_theme.dart';
import '../../engine/bunker_manager.dart';
import '../widgets/terminal/terminal_container.dart';
import 'widgets/overseer_widgets.dart';
import 'widgets/trader_panel.dart';

/// Dedicated Vault 42 **Shady Trader** screen (`100C` Stimpak, 5-slot hourly
/// mystery shelf, and seeded hourly Trader Mission + Rescue).
class TraderScreen extends StatefulWidget {
  final BunkerManager bunkerManager;

  const TraderScreen({super.key, required this.bunkerManager});

  @override
  State<TraderScreen> createState() => _TraderScreenState();
}

class _TraderScreenState extends State<TraderScreen> {
  @override
  void initState() {
    super.initState();
    widget.bunkerManager.addListener(_onUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.bunkerManager.ensureTraderHourCurrent();
    });
  }

  void _onUpdate() => setState(() {});

  @override
  void dispose() {
    widget.bunkerManager.removeListener(_onUpdate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bunker = widget.bunkerManager;
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: const BunkerAppBar(
        title: 'SHADY TRADER',
        titleColor: PixelTheme.chestGold,
      ),
      body: SafeArea(
        left: false,
        right: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: TerminalContainer(
            borderColor: PixelTheme.chestGold,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'CAPS: ${bunker.caps}',
                  textAlign: TextAlign.right,
                  style: AppTheme.retroText(
                    color: PixelTheme.neonGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TraderPanel(bunker: bunker),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
