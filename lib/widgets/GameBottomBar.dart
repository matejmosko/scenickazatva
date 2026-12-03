import 'package:material_ui/material_ui.dart';

/// Standard bottom bar with scaffold background color and top shadow.
/// Used for quiz navigation bar and live submit bar.
class GameBottomBar extends StatelessWidget {
  final Widget child;
  const GameBottomBar({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      // Keep the bar's content clear of the system gesture/navigation bar on
      // edge-to-edge displays (Android 15+, targetSdk 35+). The padding sits
      // inside the Container so the background still paints behind the inset.
      child: SafeArea(top: false, child: child),
    );
  }
}
