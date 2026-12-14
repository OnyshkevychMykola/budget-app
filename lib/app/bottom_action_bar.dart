import 'package:material_ui/material_ui.dart';

/// The yellow main button at the bottom of a form, lifted above the
/// keyboard so it is always reachable.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          child: Padding(padding: const EdgeInsets.fromLTRB(48, 8, 48, 16), child: child),
        ),
      );
}
