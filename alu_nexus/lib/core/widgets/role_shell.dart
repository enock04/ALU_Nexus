import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which tab each role's [RoleShell] currently shows. External state (rather
/// than the shell's own private state) so other screens — Home's category
/// row jumping to the Opportunities tab — can switch tabs programmatically.
final studentShellIndexProvider = StateProvider<int>((ref) => 0);
final founderShellIndexProvider = StateProvider<int>((ref) => 0);
final adminShellIndexProvider = StateProvider<int>((ref) => 0);

/// Persistent bottom-navigation shell shared by all three roles. Each tab's
/// widget keeps its own `Scaffold`/`AppBar`; this shell only owns the
/// `NavigationBar` and preserves every tab's state via [IndexedStack] so
/// switching tabs never rebuilds or loses scroll position/local state.
class RoleShell extends ConsumerWidget {
  const RoleShell({super.key, required this.tabs, required this.destinations, required this.indexProvider});

  final List<Widget> tabs;
  final List<NavigationDestination> destinations;
  final StateProvider<int> indexProvider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(indexProvider);
    return Scaffold(
      body: IndexedStack(index: index, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (next) => ref.read(indexProvider.notifier).state = next,
        destinations: destinations,
      ),
    );
  }
}
