import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/plan_model.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});
  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 6, 14, 8),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
          decoration: BoxDecoration(
            color: s.surfaceContainerLow,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: s.outlineVariant.withValues(alpha: .6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .04),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              for (final (index, label, icon) in [
                (0, 'Главная', Icons.grid_view_rounded),
                (1, 'Забеги', Icons.calendar_today_rounded),
                (2, 'Попутки', Icons.directions_car_outlined),
                (3, 'Мой план', Icons.bookmark_outline_rounded),
                (4, 'Профиль', Icons.person_outline_rounded),
              ])
                Expanded(
                  child: Semantics(
                    selected: navigationShell.currentIndex == index,
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => navigationShell.goBranch(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: navigationShell.currentIndex == index
                              ? s.primaryContainer
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (index == 3)
                              Consumer<PlanModel>(
                                builder: (context, plan, child) => Badge(
                                  key: const Key('plan-badge'),
                                  isLabelVisible: plan.count > 0,
                                  label: Text('${plan.count}'),
                                  child: Icon(
                                    icon,
                                    size: 22,
                                    color: s.onSurface,
                                  ),
                                ),
                              )
                            else
                              Icon(
                                icon,
                                size: 22,
                                color: navigationShell.currentIndex == index
                                    ? s.onSurface
                                    : s.onSurfaceVariant,
                              ),
                            const SizedBox(height: 5),
                            Text(
                              label,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight:
                                    navigationShell.currentIndex == index
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: s.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
