import 'package:store/store.dart';

import '../sand_l10n.dart';

/// What was eaten on one day. Macros stay null when no entry reported them.
class DayEaten {
  const DayEaten({required this.kcal, this.proteinG, this.carbsG, this.fatG, required this.entries});

  final double kcal;
  final double? proteinG, carbsG, fatG;
  final List<FoodEntryRow> entries;

  bool get isEmpty => entries.isEmpty;
}

DayEaten eatenOf(List<FoodEntryRow> entries) {
  var kcal = 0.0;
  double? protein, carbs, fat;
  for (final e in entries) {
    kcal += e.kcal;
    if (e.proteinG != null) protein = (protein ?? 0) + e.proteinG!;
    if (e.carbsG != null) carbs = (carbs ?? 0) + e.carbsG!;
    if (e.fatG != null) fat = (fat ?? 0) + e.fatG!;
  }
  return DayEaten(kcal: kcal, proteinG: protein, carbsG: carbs, fatG: fat, entries: entries);
}

/// "1,450 of 2,300 kcal"
String eatenOfTarget(double eaten, double? target, String Function(int) thousands) {
  final e = thousands(eaten.round());
  if (target == null) return sandL10n.kcalAmount(e);
  return sandL10n.eatenOfTarget(e, thousands(target.round()));
}
