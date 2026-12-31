import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models/brew.dart';
import '../features/equipment/equipment_screen.dart';
import '../features/analytics/insights_screen.dart';
import '../features/brews/brew_detail_screen.dart';
import '../features/brews/brew_form_screen.dart';
import '../features/brews/brew_log_screen.dart';
import '../features/coffees/coffee_detail.dart';
import '../features/coffees/coffees_screen.dart';
import '../data/recipe_share.dart';
import '../features/recipes/recipes_screen.dart';
import '../features/roasters/roasters_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/timer/brew_assistant_screen.dart';
import '../l10n/l10n.dart';
import '../shared/responsive_scaffold.dart';

/// Ein Navigationsziel der Shell.
class NavDest {
  const NavDest(this.path, this.label, this.icon, this.selectedIcon, {this.short});
  final String path;
  final String label;
  final String? short;
  final IconData icon;
  final IconData selectedIcon;
}

/// Navigationsziele in Reihenfolge der Shell-Branches. Getter statt Liste,
/// damit die Bezeichnungen nach einem Sprachwechsel neu gelesen werden.
List<NavDest> get navDestinations => [
      NavDest('/coffees', l10n.coreNavCoffees, Icons.coffee_outlined, Icons.coffee, short: l10n.coreNavCoffeesShort),
      NavDest('/brew', l10n.coreNavTimer, Icons.timer_outlined, Icons.timer, short: l10n.coreNavTimerShort),
      NavDest('/log', l10n.coreNavLog, Icons.menu_book_outlined, Icons.menu_book, short: l10n.coreNavLogShort),
      NavDest('/recipes', l10n.coreNavRecipes, Icons.calculate_outlined, Icons.calculate),
      NavDest('/roasters', l10n.coreNavRoasters, Icons.storefront_outlined, Icons.storefront),
      NavDest('/insights', l10n.coreNavInsights, Icons.insights_outlined, Icons.insights),
      NavDest('/settings', l10n.coreNavSettings, Icons.settings_outlined, Icons.settings),
    ];

/// Auf dem Handy: diese Branches in der unteren Leiste, der Rest unter „Mehr“.
const phonePrimaryBranches = [0, 1, 2, 3, 5];
const phoneMoreBranches = [4, 6];

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/coffees',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ResponsiveScaffold(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/coffees',
              builder: (c, s) => CoffeesScreen(
                roasterId: s.uri.queryParameters['roaster'],
                initialView: s.uri.queryParameters['view'],
              ),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (c, s) => CoffeeDetailScreen(id: s.pathParameters['id']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/brew',
              builder: (c, s) => BrewAssistantScreen(
                key: ValueKey(s.uri.query),
                setup: AssistantSetup.fromQuery(s.uri.queryParameters),
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/log',
              builder: (c, s) => BrewLogScreen(coffeeId: s.uri.queryParameters['coffee']),
              routes: [
                GoRoute(
                  path: 'new',
                  builder: (c, s) => BrewFormScreen(
                    draft: s.extra is BrewDraft ? s.extra as BrewDraft : null,
                    coffeeId: s.uri.queryParameters['coffee'],
                  ),
                ),
                GoRoute(
                  path: ':id',
                  builder: (c, s) => BrewDetailScreen(id: s.pathParameters['id']!),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder: (c, s) => BrewFormScreen(editId: s.pathParameters['id']),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/recipes',
              builder: (c, s) => RecipesScreen(importPayload: s.uri.queryParameters[RecipeLink.param]),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/roasters',
              builder: (c, s) => RoastersScreen(selectedId: s.uri.queryParameters['selected']),
              routes: [
                GoRoute(path: ':id', builder: (c, s) => RoasterDetailScreen(id: s.pathParameters['id']!)),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/insights', builder: (c, s) => const InsightsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/settings',
              builder: (c, s) => const SettingsScreen(),
              routes: [GoRoute(path: 'equipment', builder: (c, s) => const EquipmentScreen())],
            ),
          ]),
        ],
      ),
    ],
  );
});
