import 'package:flutter_test/flutter_test.dart';
import 'package:health/services/food_catalog_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FoodCatalogService extended asset loader', () {
    test(
      'loads extended JSON catalog entries once without duplicating IDs',
      () async {
        final service = FoodCatalogService();
        final coreCount = service.totalFoods;
        expect(coreCount, greaterThanOrEqualTo(80));

        await service.loadExtendedCatalog();
        expect(service.totalFoods, greaterThan(10000));

        final ids = service.foods.map((food) => food.id).toSet();
        expect(ids.length, service.totalFoods);
      },
    );
  });
}
