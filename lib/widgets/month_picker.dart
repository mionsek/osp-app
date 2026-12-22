import 'package:flutter/material.dart';

import '../core/utils/polish_text.dart';

/// Rok i miesiąc karty — drogowej albo pracy sprzętu.
typedef CardMonth = ({int year, int month});

/// Wybór miesiąca karty z listy miesięcy, w których coś jest wpisane.
///
/// Bieżący i poprzedni miesiąc są na liście zawsze, nawet puste: do „teraz"
/// trzeba móc wrócić z archiwum, a kartę drukuje się zwykle po zakończeniu
/// miesiąca — także tę bez przejazdów (feature/113).
Future<CardMonth?> pickCardMonth(
  BuildContext context, {
  required List<CardMonth> months,
  required CardMonth selected,
}) {
  final options = monthOptions(months, DateTime.now());

  return showModalBottomSheet<CardMonth>(
    context: context,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Wybierz miesiąc',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          for (final m in options)
            ListTile(
              title: Text(PolishText.monthLabel(m.month, m.year)),
              selected: m == selected,
              onTap: () => Navigator.pop(ctx, m),
            ),
        ],
      ),
    ),
  );
}

/// Miesiące do wyboru, od najnowszego.
@visibleForTesting
List<CardMonth> monthOptions(List<CardMonth> months, DateTime now) {
  final previous = DateTime(now.year, now.month - 1);
  return {
    ...months,
    (year: now.year, month: now.month),
    (year: previous.year, month: previous.month),
  }.toList()
    ..sort((a, b) => (b.year * 12 + b.month).compareTo(a.year * 12 + a.month));
}
