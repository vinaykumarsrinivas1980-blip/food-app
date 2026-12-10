import '../models/food_item.dart';
import 'catalog/curated_breakfast.dart';
import 'catalog/curated_curries.dart';
import 'catalog/curated_rice_and_breads.dart';
import 'catalog/curated_sides_and_global.dart';
import 'catalog/curated_snacks_and_desserts.dart';

/// Curated household-serving nutrition catalog (India-first core).
///
/// Extended CSV-imported entries live in `assets/data/food_catalog_extended.json`
/// and can be loaded asynchronously via `FoodCatalogService.loadExtendedCatalog()`.
const List<FoodItem> foodCatalogSeed = [
  ...curatedBreakfastFoods,
  ...curatedCurryFoods,
  ...curatedRiceAndBreadFoods,
  ...curatedSnackAndDessertFoods,
  ...curatedSideAndGlobalFoods,
];
