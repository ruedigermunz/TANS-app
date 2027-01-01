// A barcode, looked up against Open Food Facts.
//
// Ported and adapted from OpenStrap Edge (AGPL-3.0, github.com/OpenStrap/edge
// lib/data/off_lookup.dart). One GET per scan, a real User-Agent (their terms
// require it), and per-100 g figures. Offline or not found falls back to
// typing the numbers. Open Food Facts data is ODbL; show [kOffAttribution]
// wherever those numbers appear.

import 'dart:convert';

import 'package:http/http.dart' as http;

/// Required wherever Open Food Facts numbers are shown.
const kOffAttribution = 'Contains information from Open Food Facts, available under the Open Database License.';

const _userAgent = 'SAND/0.2.0 (+https://github.com/ruedigermunz/sand-app; food barcode lookup)';

enum OffOutcome { ok, notFound, unreachable }

/// One product. Every nutrient is per 100 g.
class OffProduct {
  const OffProduct({
    required this.barcode,
    required this.label,
    this.brand = '',
    this.servingG,
    this.kcal,
    this.proteinG,
    this.carbsG,
    this.fatG,
  });

  final String barcode;
  final String label;
  final String brand;

  /// One serving in grams, when the record states a plausible mass.
  final double? servingG;
  final double? kcal, proteinG, carbsG, fatG;

  double get defaultPortionG => servingG ?? 100;

  /// The figures scaled to [grams]. Absent stays absent.
  ({double? kcal, double? proteinG, double? carbsG, double? fatG}) forPortion(double grams) {
    final f = grams / 100;
    double? s(double? v) => v == null ? null : v * f;
    return (kcal: s(kcal), proteinG: s(proteinG), carbsG: s(carbsG), fatG: s(fatG));
  }
}

class OffResult {
  const OffResult(this.outcome, [this.product]);
  final OffOutcome outcome;
  final OffProduct? product;
}

/// Energy from a pure fat, per 100 g. Nothing edible exceeds it.
const _maxKcal100 = 900.0;

/// Sum of protein + carbohydrate + fat, per 100 g, with slack for rounding.
const _maxMacroSum = 105.0;

/// One `api/v2/product` body → a product. Pure, so tests need no network.
OffResult parseOffProduct(String barcode, Map<String, Object?> body) {
  if (body['status'] == 0) return const OffResult(OffOutcome.notFound);
  final p = body['product'];
  if (p is! Map) return const OffResult(OffOutcome.notFound);

  final label = _text(p['product_name']).isNotEmpty ? _text(p['product_name']) : _text(p['product_name_en']);
  if (label.isEmpty) return const OffResult(OffOutcome.notFound);

  final brand = _text(p['brands']).split(',').first.trim();
  final servingG = _plausibleServing(_number(p['serving_quantity']));

  final n = p['nutriments'];
  final nut = n is Map ? n : const {};

  double? at(String key, String suffix) => _number(nut['$key$suffix']);
  var have100 = false;
  for (final k in const ['energy-kcal', 'proteins', 'carbohydrates', 'fat']) {
    if (at(k, '_100g') != null) {
      have100 = true;
      break;
    }
  }
  // Per 100 g if it is there; otherwise per serving rebased, which needs the
  // serving's mass. A number whose basis we cannot name is left absent.
  final double? rebase = have100 ? 1 : (servingG != null && servingG > 0 ? 100 / servingG : null);
  final suffix = have100 ? '_100g' : '_serving';

  double? kcal, protein, carbs, fat;
  if (rebase != null) {
    kcal = _scaled(at('energy-kcal', suffix), rebase);
    protein = _scaled(at('proteins', suffix), rebase);
    carbs = _scaled(at('carbohydrates', suffix), rebase);
    fat = _scaled(at('fat', suffix), rebase);
  }

  kcal = _gateKcal(kcal);
  protein = _gateMacro(protein);
  carbs = _gateMacro(carbs);
  fat = _gateMacro(fat);
  if (protein != null && carbs != null && fat != null && protein + carbs + fat > _maxMacroSum) {
    protein = carbs = fat = null;
  }

  return OffResult(
    OffOutcome.ok,
    OffProduct(
      barcode: barcode,
      label: label,
      brand: brand,
      servingG: servingG,
      kcal: kcal,
      proteinG: protein,
      carbsG: carbs,
      fatG: fat,
    ),
  );
}

double? _scaled(double? v, double rebase) => v == null ? null : v * rebase;

double? _gateKcal(double? v) {
  if (v == null || !v.isFinite || v < 0 || v > _maxKcal100) return null;
  return v;
}

double? _gateMacro(double? v) {
  if (v == null || !v.isFinite || v < 0 || v > 100) return null;
  return v;
}

double? _plausibleServing(double? g) => (g != null && g.isFinite && g >= 1 && g <= 2000) ? g : null;

String _text(Object? v) => v is String ? v.trim() : '';

double? _number(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.trim());
  return null;
}

/// One GET, one barcode. [client] is for tests.
Future<OffResult> fetchOffProduct(String barcode, {http.Client? client}) async {
  final code = barcode.trim();
  if (code.isEmpty || code.length > 20) {
    return const OffResult(OffOutcome.notFound);
  }
  final owned = client == null;
  final c = client ?? http.Client();
  try {
    final res = await c
        .get(
          Uri.parse(
            'https://world.openfoodfacts.org/api/v2/product/$code'
            '?fields=product_name,product_name_en,brands,serving_quantity,serving_size,nutriments',
          ),
          headers: const {'User-Agent': _userAgent},
        )
        .timeout(const Duration(seconds: 12));
    if (res.statusCode == 404) return const OffResult(OffOutcome.notFound);
    if (res.statusCode != 200) return const OffResult(OffOutcome.unreachable);
    final decoded = jsonDecode(res.body);
    if (decoded is! Map) return const OffResult(OffOutcome.unreachable);
    return parseOffProduct(code, Map<String, Object?>.from(decoded));
  } catch (_) {
    return const OffResult(OffOutcome.unreachable);
  } finally {
    if (owned) c.close();
  }
}
