import 'food_item.dart';

enum FoodServiceErrorType {
  invalidResponse,
  localInferenceError,
  remoteApiError,
}

class FoodServiceException implements Exception {
  const FoodServiceException(this.type, this.message);

  final FoodServiceErrorType type;
  final String message;

  @override
  String toString() => 'FoodServiceException($type, $message)';
}

enum FoodExpertType { basicFood, dish, hybrid }

extension FoodExpertTypeX on FoodExpertType {
  String get label => switch (this) {
    FoodExpertType.basicFood => 'Basic Food AI',
    FoodExpertType.dish => 'Dish AI',
    FoodExpertType.hybrid => 'Vision AI',
  };
}

class FoodPrediction {
  const FoodPrediction({
    required this.label,
    required this.formattedName,
    required this.confidence,
    required this.expert,
    this.catalogMatch,
    this.fallbackCatalogMatch = false,
    this.fallbackCalories,
    this.mergeScore,
    this.supportingExperts = const [],
  });

  final String label;
  final String formattedName;
  final double confidence;
  final FoodExpertType expert;
  final FoodItem? catalogMatch;
  final bool fallbackCatalogMatch;
  final double? fallbackCalories;
  final double? mergeScore;
  final List<FoodExpertType> supportingExperts;

  String get displayName => catalogMatch?.name ?? formattedName;

  double get displayCalories =>
      catalogMatch?.calories.toDouble() ?? fallbackCalories ?? 250.0;

  bool get hasCatalogMatch => catalogMatch != null;

  bool get isTrustedCatalogMatch => hasCatalogMatch && !fallbackCatalogMatch;

  List<FoodExpertType> get resolvedSupportingExperts {
    if (supportingExperts.isNotEmpty) {
      return supportingExperts;
    }
    return <FoodExpertType>[expert];
  }

  bool get isHybridAgreement {
    final experts = resolvedSupportingExperts;
    return experts.contains(FoodExpertType.basicFood) &&
        experts.contains(FoodExpertType.dish);
  }

  FoodPrediction copyWith({
    String? label,
    String? formattedName,
    double? confidence,
    FoodExpertType? expert,
    FoodItem? catalogMatch,
    bool? fallbackCatalogMatch,
    double? fallbackCalories,
    double? mergeScore,
    List<FoodExpertType>? supportingExperts,
  }) {
    return FoodPrediction(
      label: label ?? this.label,
      formattedName: formattedName ?? this.formattedName,
      confidence: confidence ?? this.confidence,
      expert: expert ?? this.expert,
      catalogMatch: catalogMatch ?? this.catalogMatch,
      fallbackCatalogMatch:
          fallbackCatalogMatch ?? this.fallbackCatalogMatch,
      fallbackCalories: fallbackCalories ?? this.fallbackCalories,
      mergeScore: mergeScore ?? this.mergeScore,
      supportingExperts: supportingExperts ?? this.supportingExperts,
    );
  }
}

class FoodAnalysisResult {
  const FoodAnalysisResult({
    required this.foodName,
    required this.calories,
    required this.rawCategory,
    required this.catalogMatched,
    required this.primaryExpert,
    required this.mergeReason,
    this.fallbackCatalogMatch = false,
    this.confidence,
    this.alternatives = const [],
    this.basicExpertPredictions = const [],
    this.dishExpertPredictions = const [],
  });

  final String foodName;
  final double calories;
  final String rawCategory;
  final bool catalogMatched;
  final FoodExpertType primaryExpert;
  final String mergeReason;
  final bool fallbackCatalogMatch;
  final double? confidence;
  final List<FoodPrediction> alternatives;
  final List<FoodPrediction> basicExpertPredictions;
  final List<FoodPrediction> dishExpertPredictions;

  static const double lowConfidenceThreshold = 0.50;
  static const double rejectionConfidenceThreshold = 0.08;

  bool get isTrustedCatalogMatch => catalogMatched && !fallbackCatalogMatch;

  bool get isLowConfidence =>
      !catalogMatched ||
      confidence == null ||
      confidence! < lowConfidenceThreshold ||
      (fallbackCatalogMatch && confidence! < 0.60);

  bool get shouldReject =>
      confidence != null &&
      confidence! < 0.22 &&
      !catalogMatched &&
      !strongBasicFoodNames.contains(FoodItem.normalizeSearchText(rawCategory));
}

const Set<String> strongBasicFoodNames = {
  'banana',
  'apple',
  'coffee',
  'orange',
  'egg',
  'milk',
};
