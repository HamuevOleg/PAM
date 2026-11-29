import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/race_catalog.dart';
import '../models/transfer_models.dart';
import '../models/profile_model.dart';
import '../widgets/data_status.dart';
import '../widgets/design.dart';
import '../widgets/distance_option.dart';
import '../widgets/race_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final catalog = context.watch<RaceCatalog>();
    final transfers = context.watch<OfferModel>();
    final profile = context.watch<ProfileModel>().profile;
    final state = dataScreenState(context, 'RUNBAZA', [catalog, transfers]);
    if (state != null) return state;
    final races = catalog.records;
    if (races.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const BrandMark()),
        body: const Center(child: Text('В календаре пока нет забегов.')),
      );
    }
    final featured = races.where((r) => r.previewDistance != null).toList()
      ..sort((a, b) => a.previewDistance!.compareTo(b.previewDistance!));
    final seats = transfers.records.fold<int>(0, (n, o) => n + o.freeSeats);
    return Scaffold(
      appBar: AppBar(
        title: const BrandMark(),
        actions: [
          IconButton(
            tooltip: 'Профиль',
            onPressed: () => context.go('/profile'),
            icon: CircleAvatar(
              radius: 18,
              backgroundColor: s.primaryContainer,
              child: Icon(Icons.person_outline, size: 20, color: s.primary),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([catalog.load(), transfers.load()]);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(
                    profile == null
                        ? 'ТВОЙ БЕГОВОЙ КЛУБ'
                        : 'ПРИВЕТ, ${profile.name.split(' ').first}',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Встретимся\nна старте.',
                    style: t.textTheme.displaySmall,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Новые маршруты. Свои люди. Твой темп.',
                    style: t.textTheme.bodyMedium?.copyWith(
                      color: s.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.calendar_month_outlined,
                          value:
                              '${catalog.count}${catalog.hasMore ? '+' : ''}',
                          label: 'забегов',
                          onTap: () => context.go('/races'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.directions_car_outlined,
                          value: '$seats',
                          label: 'мест в попутках',
                          onTap: () => context.go('/transfers'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SectionHeading('01', 'Выбор для старта'),
            RacePoster(
              race: races.first,
              onTap: () => context.push('/races/${races.first.id}'),
            ),
            const SectionHeading('02', 'Найди свою дистанцию'),
            LayoutBuilder(
              builder: (context, c) {
                final width = MediaQuery.textScalerOf(context).scale(14) > 20
                    ? c.maxWidth
                    : (c.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final race in featured)
                      SizedBox(
                        width: width,
                        child: DistanceOption(
                          race: race,
                          distance: race.previewDistance!,
                          onTap: () => context.push(
                            '/races/${race.id}/distance/${race.previewDistance!}',
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 22),
            CutPanel(
              color: s.tertiaryContainer,
              child: InkWell(
                onTap: () => context.go('/transfers'),
                child: Row(
                  children: [
                    Icon(
                      Icons.directions_car_rounded,
                      color: s.onTertiaryContainer,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'На старт вместе',
                            style: t.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 5),
                          const Text('Найди место или предложи поездку.'),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_outward, size: 20),
                  ],
                ),
              ),
            ),
            SectionHeading(
              '03',
              'В календаре',
              trailing: TextButton(
                onPressed: () => context.go('/races'),
                child: const Text('Все забеги'),
              ),
            ),
            for (final race in races.take(3))
              RaceCard(
                race: race,
                onTap: () => context.push('/races/${race.id}'),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final VoidCallback onTap;
  const _QuickTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return CutPanel(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 19, color: t.colorScheme.primary),
                  const Spacer(),
                  const Icon(Icons.north_east, size: 15),
                ],
              ),
              const SizedBox(height: 13),
              Text(value, style: t.textTheme.headlineMedium),
              const SizedBox(height: 3),
              Text(
                label,
                style: t.textTheme.bodySmall?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
