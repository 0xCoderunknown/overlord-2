import 'package:material_ui/material_ui.dart';
import '../../core/app_theme.dart';
import '../../engine/bunker_manager.dart';
import 'widgets/overseer_widgets.dart';
import 'widgets/workshop_panel.dart';

/// Dedicated Vault 42 Market & Workshop room: spend Caps (instant vendor) or
/// Scrap (+ optional Medbay materials) to stock tools, Stimpaks, and chems.
class WorkshopScreen extends StatefulWidget {
  final BunkerManager bunkerManager;

  const WorkshopScreen({super.key, required this.bunkerManager});

  @override
  State<WorkshopScreen> createState() => _WorkshopScreenState();
}

class _WorkshopScreenState extends State<WorkshopScreen> {
  @override
  void initState() {
    super.initState();
    widget.bunkerManager.addListener(_onUpdate);
  }

  void _onUpdate() => setState(() {});

  @override
  void dispose() {
    widget.bunkerManager.removeListener(_onUpdate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: const BunkerAppBar(title: 'MARKET & WORKSHOP'),
      body: SafeArea(
        left: false,
        right: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: WorkshopPanel(bunker: widget.bunkerManager),
        ),
      ),
    );
  }
}
