import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/data/food_log.dart';
import 'package:training_os/data/off_lookup.dart';
import 'package:store/store.dart';

void main() {
  test('parses per-100 g figures and a serving', () {
    final r = parseOffProduct('123', {
      'status': 1,
      'product': {
        'product_name': 'Porridge oats',
        'brands': 'Quaker, PepsiCo',
        'serving_quantity': 40,
        'nutriments': {'energy-kcal_100g': 370, 'proteins_100g': 11, 'carbohydrates_100g': 60, 'fat_100g': 8},
      },
    });
    expect(r.outcome, OffOutcome.ok);
    final p = r.product!;
    expect(p.label, 'Porridge oats');
    expect(p.brand, 'Quaker');
    expect(p.servingG, 40);
    expect(p.kcal, 370);
    expect(p.proteinG, 11);
    final portion = p.forPortion(40);
    expect(portion.kcal, closeTo(148, 0.01));
    expect(portion.proteinG, closeTo(4.4, 0.01));
  });

  test('rebases per-serving figures when per-100 g is missing', () {
    final r = parseOffProduct('9', {
      'product': {
        'product_name': 'Bar',
        'serving_quantity': 50,
        'nutriments': {
          'energy-kcal_serving': 200,
          'proteins_serving': 10,
          'carbohydrates_serving': 20,
          'fat_serving': 8,
        },
      },
    });
    expect(r.product!.kcal, closeTo(400, 0.01));
    expect(r.product!.proteinG, closeTo(20, 0.01));
  });

  test('missing product, empty name and status 0 are not found', () {
    expect(parseOffProduct('1', {'status': 0}).outcome, OffOutcome.notFound);
    expect(parseOffProduct('1', {'status': 1}).outcome, OffOutcome.notFound);
    expect(
      parseOffProduct('1', {
        'product': {'product_name': ''},
      }).outcome,
      OffOutcome.notFound,
    );
  });

  test('impossible kcal is dropped, the label stays', () {
    final r = parseOffProduct('1', {
      'product': {
        'product_name': 'Salt',
        'nutriments': {'energy-kcal_100g': 2500, 'proteins_100g': 0},
      },
    });
    expect(r.outcome, OffOutcome.ok);
    expect(r.product!.label, 'Salt');
    expect(r.product!.kcal, isNull);
    expect(r.product!.proteinG, 0);
  });

  test('numbers that arrived as strings still parse', () {
    final r = parseOffProduct('1', {
      'product': {
        'product_name_en': 'Milk',
        'nutriments': {'energy-kcal_100g': '64', 'proteins_100g': '3.3'},
      },
    });
    expect(r.product!.label, 'Milk');
    expect(r.product!.kcal, 64);
    expect(r.product!.proteinG, 3.3);
  });

  test('eaten of target uses thousands separators', () {
    expect(
      eatenOfTarget(1450, 2300, (n) => n >= 1000 ? '${n ~/ 1000},${(n % 1000).toString().padLeft(3, '0')}' : '$n'),
      '1,450 of 2,300 kcal',
    );
  });

  test('day eaten sums kcal and optional macros', () {
    FoodEntryRow row({required int id, required double kcal, double? protein}) =>
        FoodEntryRow(id: id, atUtc: 1, day: '2026-10-31', name: 'x', kcal: kcal, proteinG: protein);
    final d = eatenOf([row(id: 1, kcal: 300, protein: 10), row(id: 2, kcal: 200)]);
    expect(d.kcal, 500);
    expect(d.proteinG, 10);
    expect(d.carbsG, isNull);
  });
}
