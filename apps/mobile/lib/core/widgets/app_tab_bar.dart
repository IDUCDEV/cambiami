// archivo hipotético 'app_tab_bar.dart'
import 'package:material_ui/material_ui.dart';

class AppTabBar extends StatelessWidget {
  const AppTabBar({
    required this.currentIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    throw UnimplementedError();
  }
}
