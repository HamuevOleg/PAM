import 'package:flutter/material.dart';

import '../data/race.dart';
import 'design.dart';
import 'race_motif.dart';
import 'status_badge.dart';

class RaceCard extends StatelessWidget {
  final Race race;
  final VoidCallback? onTap;
  final String? reminder;
  const RaceCard({super.key, required this.race, this.onTap, this.reminder});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: CutPanel(
        padding: EdgeInsets.zero,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 54,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: s.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Text(
                              race.date.split('.').first,
                              style: t.textTheme.headlineMedium,
                            ),
                            Text(
                              race.date.substring(3),
                              style: t.textTheme.labelSmall?.copyWith(
                                fontSize: 8,
                                letterSpacing: 0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Eyebrow('${race.type} · ${race.country.code}'),
                            const SizedBox(height: 6),
                            Text(race.title, style: t.textTheme.titleLarge),
                            const SizedBox(height: 7),
                            Text(
                              race.city,
                              style: t.textTheme.bodySmall?.copyWith(
                                color: s.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        reminder == null
                            ? Icons.arrow_outward_rounded
                            : Icons.bookmark_rounded,
                        size: 20,
                        color: s.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${race.distanceLabel} км',
                          style: t.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '${race.fee} ${race.currency}',
                        style: t.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  StatusBadge(status: race.status),
                  if (reminder != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: s.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(reminder!, style: t.textTheme.bodySmall),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RacePoster extends StatelessWidget {
  final Race race;
  final VoidCallback? onTap;
  const RacePoster({super.key, required this.race, this.onTap});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return CutPanel(
      color: ink,
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${race.code} · ${race.type.toUpperCase()}',
                        style: const TextStyle(
                          color: volt,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                    Text(
                      race.country.code,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  race.title,
                  style: t.textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    const Opacity(opacity: .25, child: TrackArt(height: 175)),
                    Theme(
                      data: t.copyWith(
                        colorScheme: t.colorScheme.copyWith(primary: volt),
                      ),
                      child: RaceEmblem(motif: motifForRace(race), height: 175),
                    ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            race.date,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${race.city} · ${race.time}',
                            style: const TextStyle(
                              color: Color(0xFFC7D5CC),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${race.distanceLabel} км',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: volt,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (onTap != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: volt,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Открыть забег',
                            style: TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_forward_rounded, color: ink, size: 20),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
