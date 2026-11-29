import '../widgets/account_sheet.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:provider/provider.dart';

import '../models/race_catalog.dart';
import '../widgets/data_status.dart';
import '../widgets/design.dart';
import '../models/transfer_models.dart';

class TransfersIndexScreen extends StatelessWidget {
  const TransfersIndexScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<RaceCatalog>();
    final offers = context.watch<OfferModel>();
    final state = dataScreenState(context, 'Попутки', [catalog, offers]);
    if (state != null) return state;
    final races = catalog.records;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Попутки'),
        actions: const [AccountButton(), SizedBox(width: 8)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const IntroPanel(
            label: 'ПОПУТЧИКИ',
            title: 'Одна дорога.\nОбщий старт.',
            description:
                'Выбери событие, найди место в машине или собери свою команду.',
          ),
          const SectionHeading('01', 'Куда отправимся?'),
          for (final race in races)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CutPanel(
                padding: EdgeInsets.zero,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(18),
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    child: const Icon(Icons.directions_car_outlined),
                  ),
                  title: Text(
                    race.city,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '${race.title}\n${race.date} · ${offers.records.where((o) => o.raceId == race.id).fold<int>(0, (n, o) => n + o.freeSeats)} свободных мест',
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/transfers/${race.id}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
