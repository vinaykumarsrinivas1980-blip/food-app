import '../models/food_item.dart';
import 'theseus/theseus_seed_01.dart';
import 'theseus/theseus_seed_02.dart';
import 'theseus/theseus_seed_03.dart';
import 'theseus/theseus_seed_04.dart';
import 'theseus/theseus_seed_05.dart';
import 'theseus/theseus_seed_06.dart';
import 'theseus/theseus_seed_07.dart';
import 'theseus/theseus_seed_08.dart';
import 'theseus/theseus_seed_09.dart';
import 'theseus/theseus_seed_10.dart';

// Broad fallback foods imported from the Theseus food-recognition project.
// These are intentionally lower-trust than the app-native dish and plain-food catalogs.
final List<FoodItem> theseusFoodSeed = [
  ...theseusFoodSeedPart01,
  ...theseusFoodSeedPart02,
  ...theseusFoodSeedPart03,
  ...theseusFoodSeedPart04,
  ...theseusFoodSeedPart05,
  ...theseusFoodSeedPart06,
  ...theseusFoodSeedPart07,
  ...theseusFoodSeedPart08,
  ...theseusFoodSeedPart09,
  ...theseusFoodSeedPart10,
];
