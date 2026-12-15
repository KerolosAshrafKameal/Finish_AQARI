import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:http/http.dart' as http;

import '../state/aqari_app_state.dart';

class AqariPricePredictionInput {
  final String type;
  final String governorate;
  final String cityDistrict;
  final String compound;
  final String planType; // 'Ready' | 'Off-Plan'
  final double areaSqm;
  final int beds;
  final int baths;
  final bool isStudio;
  final double downPaymentEgp;
  final double downPaymentPercent;

  const AqariPricePredictionInput({
    required this.type,
    required this.governorate,
    required this.cityDistrict,
    required this.compound,
    required this.planType,
    required this.areaSqm,
    required this.beds,
    required this.baths,
    this.isStudio = false,
    this.downPaymentEgp = 0,
    this.downPaymentPercent = 0,
  });

  Map<String, dynamic> toJson() => {
    'type': type,
    'governorate': governorate,
    'city_district': cityDistrict,
    'compound': compound,
    'plan_type': planType,
    'area_sqm': areaSqm,
    'beds': beds,
    'baths': baths,
    'is_studio': isStudio,
    'down_payment_egp': downPaymentEgp,
    'down_payment_percent': downPaymentPercent,
  };
}

class AqariPricePredictionResult {
  final int estimatedPriceEgp;
  final double estimatedPriceMillions;
  final int pricePerSqmEgp;
  final int conservativeEgp;
  final double conservativeMillions;
  final int highBoundEgp;
  final double highBoundMillions;
  final String modelVersion;
  final bool fromMlServer;
  final String? serverNote;

  const AqariPricePredictionResult({
    required this.estimatedPriceEgp,
    required this.estimatedPriceMillions,
    required this.pricePerSqmEgp,
    required this.conservativeEgp,
    required this.conservativeMillions,
    required this.highBoundEgp,
    required this.highBoundMillions,
    required this.modelVersion,
    required this.fromMlServer,
    this.serverNote,
  });

  factory AqariPricePredictionResult.fromJson(Map<String, dynamic> json) {
    return AqariPricePredictionResult(
      estimatedPriceEgp: (json['estimated_price_egp'] as num).round(),
      estimatedPriceMillions:
          (json['estimated_price_millions'] as num).toDouble(),
      pricePerSqmEgp: (json['price_per_sqm_egp'] as num).round(),
      conservativeEgp: (json['conservative_egp'] as num).round(),
      conservativeMillions: (json['conservative_millions'] as num).toDouble(),
      highBoundEgp: (json['high_bound_egp'] as num).round(),
      highBoundMillions: (json['high_bound_millions'] as num).toDouble(),
      modelVersion: json['model_version']?.toString() ?? 'best_model.pkl',
      fromMlServer: true,
    );
  }
}

class AqariMlValidationException implements Exception {
  final String message;
  const AqariMlValidationException(this.message);

  @override
  String toString() => message;
}

class AqariAreaValidationResult {
  final bool isValid;
  final int maxBedrooms;
  final int maxBathrooms;
  final String? areaError;
  final String? bedsError;
  final String? bathsError;
  final String? generalError;

  const AqariAreaValidationResult({
    required this.isValid,
    required this.maxBedrooms,
    required this.maxBathrooms,
    this.areaError,
    this.bedsError,
    this.bathsError,
    this.generalError,
  });

  String? get firstError => areaError ?? bedsError ?? bathsError ?? generalError;
}

class AqariPricePredictionService {
  AqariPricePredictionService._();
  static final AqariPricePredictionService instance =
      AqariPricePredictionService._();

  static const int apiPort = 8000;

  List<String> get _candidateBaseUrls {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return ['http://10.0.2.2:$apiPort', 'http://127.0.0.1:$apiPort'];
    }
    return ['http://127.0.0.1:$apiPort'];
  }

  /// Calculates dynamic room maximums and validates the 75% usable-area allocation:
  /// `(bedrooms * 10) + (bathrooms * 3) <= (area_sqm * 0.75)`
  /// plus Studio rules (`bedrooms == 0` and `bathrooms <= 1`).
  static AqariAreaValidationResult validateAreaAllocation({
    required double? areaSqm,
    required int? beds,
    required int? baths,
    required bool isStudio,
    String type = 'Apartment',
  }) {
    final areaVal = (areaSqm == null || areaSqm.isNaN || areaSqm.isInfinite)
        ? -1.0
        : areaSqm;
    final rawBeds = isStudio ? 0 : (beds ?? -1);
    final rawBaths = baths ?? -1;

    final double safeArea = areaVal < 0 ? 0.0 : areaVal;
    final int safeBedsForCalc = rawBeds < 0 ? 0 : rawBeds;
    final int safeBathsForCalc = rawBaths < 0 ? 0 : rawBaths;

    final double usableArea = safeArea * 0.75;
    final int maxBedrooms = isStudio
        ? 0
        : ((usableArea - (safeBathsForCalc * 3)) / 10).floor().clamp(0, 20);
    final int maxBathrooms = isStudio
        ? (usableArea / 3).floor().clamp(0, 1)
        : ((usableArea - (safeBedsForCalc * 10)) / 3).floor().clamp(0, 20);

    String? areaError;
    String? bedsError;
    String? bathsError;

    if (areaVal < 20 || (type != 'Residential Land' && areaVal > 5000)) {
      areaError = tr(
        'Property area must be between 20 and 5000 m².',
        'المساحة يجب أن تكون بين 20 و5000 متر مربع.',
      );
    }

    if (!isStudio && (rawBeds < 0 || rawBeds > 20)) {
      bedsError = tr(
        'Bedrooms must be between 0 and 20.',
        'عدد الغرف يجب أن يكون بين 0 و20.',
      );
    } else if (isStudio && rawBeds != 0) {
      bedsError = tr(
        'Studio properties must have 0 bedrooms.',
        'وحدات الاستوديو يجب أن يكون عدد الغرف فيها 0.',
      );
    }

    if (rawBaths < 0 || rawBaths > 20) {
      bathsError = tr(
        'Bathrooms must be between 0 and 20.',
        'عدد الحمامات يجب أن يكون بين 0 و20.',
      );
    } else if (isStudio && rawBaths > 1) {
      bathsError = tr(
        'Studio properties cannot exceed 1 bathroom.',
        'عدد الحمامات في الاستوديو لا يمكن أن يتجاوز حماماً واحداً.',
      );
    }

    if (areaError == null && rawBeds >= 0 && rawBaths >= 0) {
      final consumed = (rawBeds * 10) + (rawBaths * 3);
      if (consumed > usableArea + 1e-6) {
        if (rawBeds > maxBedrooms && rawBaths > maxBathrooms) {
          final msg = tr(
            'Please reduce the number of bedrooms or bathrooms to fit ${safeArea.round()} m² (max $maxBedrooms beds / $maxBathrooms baths).',
            'يرجى تقليل عدد الغرف أو الحمامات لتتناسب مع مساحة ${safeArea.round()} م² (الحد: $maxBedrooms غرف / $maxBathrooms حمامات).',
          );
          bedsError ??= msg;
          bathsError ??= msg;
        } else if (rawBeds > maxBedrooms) {
          bedsError ??= tr(
            'The number of bedrooms exceeds the available property space (max $maxBedrooms for ${safeArea.round()} m²).',
            'عدد الغرف أكبر من المساحة المتاحة للعقار (الحد الأقصى $maxBedrooms غرف).',
          );
        } else {
          bathsError ??= tr(
            'The number of bathrooms is too high for this property area (max $maxBathrooms for ${safeArea.round()} m²).',
            'عدد الحمامات غير مناسب لمساحة العقار (الحد الأقصى $maxBathrooms حمامات).',
          );
        }
      }
    }

    final ok = areaError == null && bedsError == null && bathsError == null;
    return AqariAreaValidationResult(
      isValid: ok,
      maxBedrooms: maxBedrooms,
      maxBathrooms: maxBathrooms,
      areaError: areaError,
      bedsError: bedsError,
      bathsError: bathsError,
      generalError: areaError ?? bedsError ?? bathsError,
    );
  }

  /// Validates user inputs using the exact notebook cleaning bounds + dynamic room allocation.
  void validateInput(AqariPricePredictionInput input) {
    final res = validateAreaAllocation(
      areaSqm: input.areaSqm,
      beds: input.beds,
      baths: input.baths,
      isStudio: input.isStudio,
      type: input.type,
    );
    if (!res.isValid) {
      throw AqariMlValidationException(res.firstError!);
    }
    if (input.downPaymentEgp < 0) {
      throw AqariMlValidationException(
        tr(
          'Down payment cannot be negative.',
          'لا يمكن أن يكون المقدم قيمة سالبة.',
        ),
      );
    }
  }

  /// Fetches live Bayut district/compound/type metadata from `ml_price_prediction`.
  Future<Map<String, dynamic>?> fetchMetadata() async {
    for (final baseUrl in _candidateBaseUrls) {
      try {
        final res = await http
            .get(Uri.parse('$baseUrl/api/metadata'))
            .timeout(const Duration(seconds: 3));
        if (res.statusCode == 200) {
          final body = jsonDecode(utf8.decode(res.bodyBytes));
          if (body is Map<String, dynamic> &&
              body['metadata'] is Map<String, dynamic>) {
            return body['metadata'] as Map<String, dynamic>;
          }
        }
      } catch (_) {
        // Try next candidate URL
      }
    }
    return null;
  }

  /// Sends user inputs to `ml_price_prediction/api_server.py` (`best_model.pkl`),
  /// with clean local fallback if the Python server is offline.
  Future<AqariPricePredictionResult> predictPrice(
    AqariPricePredictionInput input,
  ) async {
    validateInput(input);

    String? lastError;
    for (final baseUrl in _candidateBaseUrls) {
      try {
        final res = await http
            .post(
              Uri.parse('$baseUrl/api/predict'),
              headers: const {'Content-Type': 'application/json; charset=utf-8'},
              body: jsonEncode(input.toJson()),
            )
            .timeout(const Duration(seconds: 8));
        final text = utf8.decode(res.bodyBytes);
        final decoded = jsonDecode(text) as Map<String, dynamic>;

        if (res.statusCode == 400 && decoded['error'] != null) {
          throw AqariMlValidationException(decoded['error'].toString());
        }
        if (res.statusCode == 200 &&
            decoded['success'] == true &&
            decoded['prediction'] is Map<String, dynamic>) {
          return AqariPricePredictionResult.fromJson(
            decoded['prediction'] as Map<String, dynamic>,
          );
        }
        lastError = decoded['error']?.toString() ?? 'HTTP ${res.statusCode}';
      } on AqariMlValidationException {
        rethrow;
      } catch (e) {
        lastError = e.toString();
      }
    }

    return _offlineFallbackEstimate(input, note: lastError);
  }

  AqariPricePredictionResult _offlineFallbackEstimate(
    AqariPricePredictionInput input, {
    String? note,
  }) {
    final areaRate = switch (input.cityDistrict) {
      'New Cairo' => 76000.0,
      'Sheikh Zayed' => 72000.0,
      'New Capital City' || 'New Capital' => 62000.0,
      'North Coast' => 84000.0,
      '6th of October' => 54000.0,
      'Maadi' => 58000.0,
      _ => 65000.0,
    };
    final typeMult = switch (input.type) {
      'Villa' => 1.08,
      'Penthouse' => 1.0,
      'Townhouse' => 0.94,
      'Duplex' => 0.92,
      _ => 0.86,
    };
    final planMult = input.planType == 'Off-Plan' ? 1.05 : 1.0;
    final effectiveBeds = input.isStudio ? 0 : input.beds;
    final base = input.areaSqm * areaRate * typeMult * planMult;
    final roomAdj = (effectiveBeds - 3) * 400000 + (input.baths - 3) * 200000;
    final raw = (base + roomAdj).clamp(1500000, 180000000).round();
    final rounded = ((raw / 50000).round() * 50000);
    final low = ((rounded * 0.93) / 50000).round() * 50000;
    final high = ((rounded * 1.07) / 50000).round() * 50000;

    return AqariPricePredictionResult(
      estimatedPriceEgp: rounded,
      estimatedPriceMillions: double.parse((rounded / 1e6).toStringAsFixed(2)),
      pricePerSqmEgp: (rounded / input.areaSqm).round(),
      conservativeEgp: low,
      conservativeMillions: double.parse((low / 1e6).toStringAsFixed(2)),
      highBoundEgp: high,
      highBoundMillions: double.parse((high / 1e6).toStringAsFixed(2)),
      modelVersion: tr(
        'Offline Preview (Start ML Server for best_model.pkl)',
        'معاينة محلية (شغّل خادم النموذج لتفعيل best_model.pkl)',
      ),
      fromMlServer: false,
      serverNote: note,
    );
  }
}
