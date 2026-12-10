# 🧪 100-Image Food Weight & Macronutrient Benchmark Report

**Execution Date:** 2026-10-08T23:57:51.269162
**Dataset:** 100 Synthetic & Calibrated Indian Meal Dishes with Ground-Truth Scales

## Executive Summary Metrics

| Metric | Result | Target Benchmark |
|---|---|---|
| **Total Images Tested** | `100` | 100 |
| **Detection Success Rate** | `100%` | > 95% |
| **Average Weight Accuracy** | `66.2%` | > 85% |
| **Mean Absolute Error (MAE)** | `±55.8 g` | < 25g |
| **Predictions Within ±10% Margin** | `23 / 100` | > 75 |
| **Total Meal Calorie Error** | `10.8%` | < 10% |

## Per-Meal Detailed Verification Log (All 100 Samples)

| # | Meal Name | Category | GT Weight | AI Predicted | Error (g) | Accuracy | GT Cals | AI Cals |
|---|---|---|---|---|---|---|---|---|
| 1 | Steamed Basmati Rice | Rice | 110.0g | 137.6g | ±27.6g | **74.9%** | 143 | 83 |
| 2 | Yellow Dal Tadka (Lentil Curry) | Dal | 132.2g | 135.4g | ±3.2g | **97.6%** | 129 | 208 |
| 3 | Paneer Butter Masala / Shahi Paneer | Paneer | 144.0g | 54.8g | ±89.2g | **38.1%** | 252 | 162 |
| 4 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 135.9g | 51.8g | ±84.1g | **38.1%** | 190 | 153 |
| 5 | Whole Wheat Roti / Chapati | Roti | 38.8g | 58.1g | ±19.3g | **50.3%** | 115 | 172 |
| 6 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 92.1g | 135.5g | ±43.4g | **52.9%** | 69 | 176 |
| 7 | Tandoori Chicken / Grilled Meat | Chicken | 135.8g | 266.6g | ±130.8g | **3.7%** | 264 | 373 |
| 8 | Fresh Curd / Greek Yogurt (Raita) | Curd | 104.8g | 76.4g | ±28.4g | **72.9%** | 63 | 46 |
| 9 | Steamed Basmati Rice | Rice | 116.8g | 142.2g | ±25.4g | **78.3%** | 151 | 86 |
| 10 | Yellow Dal Tadka (Lentil Curry) | Dal | 141.5g | 137.9g | ±3.6g | **97.5%** | 138 | 212 |
| 11 | Paneer Butter Masala / Shahi Paneer | Paneer | 155.1g | 179.3g | ±24.2g | **84.4%** | 271 | 200 |
| 12 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 146.7g | 53.8g | ±92.9g | **36.7%** | 205 | 159 |
| 13 | Whole Wheat Roti / Chapati | Roti | 44.1g | 62.9g | ±18.8g | **57.4%** | 131 | 186 |
| 14 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 99.0g | 149.3g | ±50.3g | **49.2%** | 74 | 194 |
| 15 | Tandoori Chicken / Grilled Meat | Chicken | 145.8g | 273.1g | ±127.3g | **12.7%** | 284 | 382 |
| 16 | Fresh Curd / Greek Yogurt (Raita) | Curd | 120.0g | 76.4g | ±43.6g | **63.7%** | 73 | 46 |
| 17 | Steamed Basmati Rice | Rice | 129.7g | 148.3g | ±18.6g | **85.7%** | 168 | 90 |
| 18 | Yellow Dal Tadka (Lentil Curry) | Dal | 149.7g | 143.4g | ±6.3g | **95.8%** | 146 | 220 |
| 19 | Paneer Butter Masala / Shahi Paneer | Paneer | 163.3g | 184.2g | ±20.9g | **87.2%** | 285 | 206 |
| 20 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 160.5g | 56.9g | ±103.6g | **35.5%** | 224 | 169 |
| 21 | Whole Wheat Roti / Chapati | Roti | 48.3g | 65.3g | ±17.0g | **64.8%** | 143 | 193 |
| 22 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 106.7g | 147.6g | ±40.9g | **61.7%** | 80 | 191 |
| 23 | Tandoori Chicken / Grilled Meat | Chicken | 156.0g | 285.0g | ±129.0g | **17.3%** | 304 | 398 |
| 24 | Fresh Curd / Greek Yogurt (Raita) | Curd | 124.1g | 76.4g | ±47.7g | **61.6%** | 75 | 46 |
| 25 | Steamed Basmati Rice | Rice | 138.7g | 154.2g | ±15.5g | **88.8%** | 180 | 94 |
| 26 | Yellow Dal Tadka (Lentil Curry) | Dal | 160.0g | 148.4g | ±11.6g | **92.8%** | 156 | 228 |
| 27 | Paneer Butter Masala / Shahi Paneer | Paneer | 170.0g | 194.8g | ±24.8g | **85.4%** | 297 | 218 |
| 28 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 163.7g | 57.1g | ±106.6g | **34.9%** | 229 | 169 |
| 29 | Whole Wheat Roti / Chapati | Roti | 50.0g | 67.5g | ±17.5g | **65.0%** | 148 | 200 |
| 30 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 116.9g | 163.7g | ±46.8g | **60.0%** | 87 | 212 |
| 31 | Tandoori Chicken / Grilled Meat | Chicken | 164.0g | 293.6g | ±129.6g | **21.0%** | 319 | 411 |
| 32 | Fresh Curd / Greek Yogurt (Raita) | Curd | 132.2g | 76.4g | ±55.8g | **57.8%** | 80 | 46 |
| 33 | Steamed Basmati Rice | Rice | 147.3g | 160.3g | ±13.0g | **91.2%** | 191 | 97 |
| 34 | Yellow Dal Tadka (Lentil Curry) | Dal | 173.5g | 154.5g | ±19.0g | **89.0%** | 170 | 237 |
| 35 | Paneer Butter Masala / Shahi Paneer | Paneer | 177.6g | 190.8g | ±13.2g | **92.6%** | 310 | 213 |
| 36 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 176.6g | 335.2g | ±158.6g | **10.2%** | 247 | 469 |
| 37 | Whole Wheat Roti / Chapati | Roti | 55.0g | 67.5g | ±12.5g | **77.3%** | 163 | 200 |
| 38 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 124.6g | 161.6g | ±37.0g | **70.3%** | 93 | 210 |
| 39 | Tandoori Chicken / Grilled Meat | Chicken | 173.2g | 297.9g | ±124.7g | **28.0%** | 337 | 417 |
| 40 | Fresh Curd / Greek Yogurt (Raita) | Curd | 141.0g | 76.4g | ±64.6g | **54.2%** | 86 | 46 |
| 41 | Steamed Basmati Rice | Rice | 155.6g | 163.4g | ±7.8g | **95.0%** | 202 | 99 |
| 42 | Yellow Dal Tadka (Lentil Curry) | Dal | 178.6g | 157.7g | ±20.9g | **88.3%** | 175 | 242 |
| 43 | Paneer Butter Masala / Shahi Paneer | Paneer | 187.0g | 194.1g | ±7.1g | **96.2%** | 327 | 217 |
| 44 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 183.5g | 336.3g | ±152.8g | **16.7%** | 256 | 470 |
| 45 | Whole Wheat Roti / Chapati | Roti | 61.2g | 67.5g | ±6.3g | **89.7%** | 181 | 200 |
| 46 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 130.5g | 165.3g | ±34.8g | **73.3%** | 97 | 214 |
| 47 | Tandoori Chicken / Grilled Meat | Chicken | 178.1g | 298.3g | ±120.2g | **32.5%** | 347 | 522 |
| 48 | Fresh Curd / Greek Yogurt (Raita) | Curd | 153.2g | 76.4g | ±76.8g | **49.9%** | 93 | 46 |
| 49 | Steamed Basmati Rice | Rice | 170.4g | 173.5g | ±3.1g | **98.2%** | 221 | 105 |
| 50 | Yellow Dal Tadka (Lentil Curry) | Dal | 185.6g | 160.6g | ±25.0g | **86.5%** | 181 | 247 |
| 51 | Paneer Butter Masala / Shahi Paneer | Paneer | 202.0g | 207.3g | ±5.3g | **97.4%** | 353 | 232 |
| 52 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 191.6g | 348.7g | ±157.1g | **18.0%** | 268 | 488 |
| 53 | Whole Wheat Roti / Chapati | Roti | 67.0g | 67.5g | ±0.5g | **99.3%** | 199 | 200 |
| 54 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 140.5g | 170.6g | ±30.1g | **78.6%** | 105 | 221 |
| 55 | Tandoori Chicken / Grilled Meat | Chicken | 190.4g | 312.7g | ±122.3g | **35.8%** | 371 | 547 |
| 56 | Fresh Curd / Greek Yogurt (Raita) | Curd | 161.9g | 76.4g | ±85.5g | **47.2%** | 98 | 46 |
| 57 | Steamed Basmati Rice | Rice | 172.9g | 173.4g | ±0.5g | **99.7%** | 224 | 105 |
| 58 | Yellow Dal Tadka (Lentil Curry) | Dal | 197.8g | 166.2g | ±31.6g | **84.0%** | 193 | 255 |
| 59 | Paneer Butter Masala / Shahi Paneer | Paneer | 207.5g | 212.9g | ±5.4g | **97.4%** | 363 | 238 |
| 60 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 203.5g | 361.1g | ±157.6g | **22.6%** | 284 | 505 |
| 61 | Whole Wheat Roti / Chapati | Roti | 68.8g | 67.5g | ±1.3g | **98.1%** | 204 | 200 |
| 62 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 143.9g | 180.9g | ±37.0g | **74.3%** | 107 | 235 |
| 63 | Tandoori Chicken / Grilled Meat | Chicken | 198.7g | 316.7g | ±118.0g | **40.6%** | 387 | 554 |
| 64 | Fresh Curd / Greek Yogurt (Raita) | Curd | 168.4g | 76.4g | ±92.0g | **45.4%** | 102 | 46 |
| 65 | Steamed Basmati Rice | Rice | 187.6g | 179.8g | ±7.8g | **95.8%** | 243 | 109 |
| 66 | Yellow Dal Tadka (Lentil Curry) | Dal | 208.9g | 174.1g | ±34.8g | **83.3%** | 204 | 268 |
| 67 | Paneer Butter Masala / Shahi Paneer | Paneer | 220.3g | 219.3g | ±1.0g | **99.5%** | 385 | 245 |
| 68 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 214.3g | 368.8g | ±154.5g | **27.9%** | 300 | 516 |
| 69 | Whole Wheat Roti / Chapati | Roti | 75.5g | 67.5g | ±8.0g | **89.4%** | 224 | 200 |
| 70 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 151.3g | 179.0g | ±27.7g | **81.7%** | 113 | 232 |
| 71 | Tandoori Chicken / Grilled Meat | Chicken | 205.8g | 324.5g | ±118.7g | **42.3%** | 401 | 567 |
| 72 | Fresh Curd / Greek Yogurt (Raita) | Curd | 173.8g | 76.4g | ±97.4g | **44.0%** | 106 | 46 |
| 73 | Steamed Basmati Rice | Rice | 198.7g | 187.4g | ±11.3g | **94.3%** | 258 | 114 |
| 74 | Yellow Dal Tadka (Lentil Curry) | Dal | 216.2g | 176.5g | ±39.7g | **81.6%** | 211 | 271 |
| 75 | Paneer Butter Masala / Shahi Paneer | Paneer | 231.2g | 228.4g | ±2.8g | **98.8%** | 404 | 255 |
| 76 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 224.1g | 381.1g | ±157.0g | **29.9%** | 313 | 533 |
| 77 | Whole Wheat Roti / Chapati | Roti | 82.4g | 67.5g | ±14.9g | **81.9%** | 244 | 200 |
| 78 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 160.0g | 181.2g | ±21.2g | **86.8%** | 120 | 235 |
| 79 | Tandoori Chicken / Grilled Meat | Chicken | 215.6g | 330.7g | ±115.1g | **46.6%** | 420 | 578 |
| 80 | Fresh Curd / Greek Yogurt (Raita) | Curd | 186.4g | 76.4g | ±110.0g | **41.0%** | 113 | 46 |
| 81 | Steamed Basmati Rice | Rice | 208.5g | 194.2g | ±14.3g | **93.1%** | 271 | 118 |
| 82 | Yellow Dal Tadka (Lentil Curry) | Dal | 231.2g | 182.9g | ±48.3g | **79.1%** | 226 | 281 |
| 83 | Paneer Butter Masala / Shahi Paneer | Paneer | 241.1g | 230.9g | ±10.2g | **95.8%** | 421 | 258 |
| 84 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 237.4g | 400.3g | ±162.9g | **31.4%** | 332 | 560 |
| 85 | Whole Wheat Roti / Chapati | Roti | 84.0g | 67.5g | ±16.5g | **80.4%** | 249 | 200 |
| 86 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 167.4g | 192.1g | ±24.7g | **85.2%** | 125 | 249 |
| 87 | Tandoori Chicken / Grilled Meat | Chicken | 228.2g | 348.1g | ±119.9g | **47.5%** | 445 | 609 |
| 88 | Fresh Curd / Greek Yogurt (Raita) | Curd | 192.8g | 76.4g | ±116.4g | **39.6%** | 117 | 46 |
| 89 | Steamed Basmati Rice | Rice | 219.2g | 198.1g | ±21.1g | **90.4%** | 285 | 120 |
| 90 | Yellow Dal Tadka (Lentil Curry) | Dal | 236.2g | 187.6g | ±48.6g | **79.4%** | 231 | 288 |
| 91 | Paneer Butter Masala / Shahi Paneer | Paneer | 248.0g | 240.8g | ±7.2g | **97.1%** | 434 | 269 |
| 92 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 242.5g | 396.4g | ±153.9g | **36.5%** | 339 | 554 |
| 93 | Whole Wheat Roti / Chapati | Roti | 89.8g | 67.5g | ±22.3g | **75.2%** | 266 | 200 |
| 94 | Mixed Vegetable Sabzi (Palak/Peas) | Sabzi | 171.3g | 193.4g | ±22.1g | **87.1%** | 128 | 251 |
| 95 | Tandoori Chicken / Grilled Meat | Chicken | 233.6g | 360.2g | ±126.6g | **45.8%** | 455 | 630 |
| 96 | Fresh Curd / Greek Yogurt (Raita) | Curd | 204.1g | 76.4g | ±127.7g | **37.4%** | 124 | 46 |
| 97 | Steamed Basmati Rice | Rice | 228.4g | 205.8g | ±22.6g | **90.1%** | 296 | 125 |
| 98 | Yellow Dal Tadka (Lentil Curry) | Dal | 246.2g | 190.6g | ±55.6g | **77.4%** | 241 | 293 |
| 99 | Paneer Butter Masala / Shahi Paneer | Paneer | 253.7g | 292.6g | ±38.9g | **84.7%** | 444 | 512 |
| 100 | Dal Makhani / Creamy Black Lentils | Dal Makhani | 254.3g | 410.4g | ±156.1g | **38.6%** | 356 | 574 |
