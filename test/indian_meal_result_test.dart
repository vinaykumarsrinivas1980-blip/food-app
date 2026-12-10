import 'package:flutter_test/flutter_test.dart';
import 'package:health/models/food_detection_result.dart';
import 'package:health/models/food_item.dart';
import 'package:health/models/indian_meal_result.dart';

void main() {
  group('IndianMealResult', () {
    test('parses food items and computes fallback totals from items', () {
      final result = IndianMealResult.fromMap({
        'success': true,
        'scale_reference': 'assumed_plate',
        'items': [
          {
            'name': 'Dal Tadka',
            'estimated_weight_g': 200,
            'calories_kcal': 240,
            'protein_g': 11,
            'carbs_g': 28,
            'fat_g': 8,
            'confidence': 0.91,
          },
          {
            'name': '2 Rotis',
            'estimated_weight_g': 80,
            'calories_kcal': 210,
            'protein_g': 6,
            'carbs_g': 40,
            'fat_g': 3,
          },
        ],
      });

      expect(result.success, isTrue);
      expect(result.isFood, isTrue);
      expect(result.items, hasLength(2));
      expect(result.totals.totalCaloriesKcal, 450);
      expect(result.totals.totalProteinG, 17);
      expect(result.totals.totalCarbsG, 68);
      expect(result.totals.totalFatG, 11);
    });

    test('handles non-food classification responses cleanly', () {
      final result = IndianMealResult.fromMap({
        'is_food': false,
        'success': false,
      });

      expect(result.success, isFalse);
      expect(result.isFood, isFalse);
      expect(result.items, isEmpty);
      expect(result.error, contains('No food detected'));
    });
  });

  group('FoodDetectionResult', () {
    test('prefers matched catalog metadata and supports copyWith', () {
      const item = FoodItem(
        id: 'idli',
        name: 'Idli',
        category: FoodCategory.breakfast,
        serving: '2 pieces',
        calories: 120,
        proteinGrams: 4,
        carbsGrams: 24,
        fatGrams: 1,
      );

      const initial = FoodDetectionResult(
        foodName: 'Steamed Idli',
        calories: 150,
        source: FoodDetectionSource.gemini,
      );

      expect(initial.hasCatalogMatch, isFalse);
      expect(initial.displayName, 'Steamed Idli');
      expect(initial.displayCalories, 150);
      expect(initial.source.label, 'Gemini AI');

      final matched = initial.copyWith(catalogMatch: item, isOffline: true);
      expect(matched.hasCatalogMatch, isTrue);
      expect(matched.displayName, 'Idli');
      expect(matched.displayCalories, 120);
      expect(matched.isOffline, isTrue);
    });
  });
}
