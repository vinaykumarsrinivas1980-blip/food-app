# Training a Custom Food Detection Model in Google Colab vs. Vision LLMs

## 1. Quick Diagnosis: Why Food Detection is Failing Right Now

Before spending days collecting datasets and training models, verify the root cause in the current codebase:

- In `.env` (or `--dart-define=GEMINI_API_KEY=...`):
  ```env
  GEMINI_API_KEY=your_gemini_api_key_here
  ```
- **The Issue:** An invalid or missing key causes Gemini Vision requests to fail with HTTP 400 (`API_KEY_INVALID`).
- **Immediate Fix:** Generate an API key at [Google AI Studio](https://aistudio.google.com/) and set it in `.env` (never commit `.env`) or pass `--dart-define=GEMINI_API_KEY=...`. Gemini 2.5 Flash recognizes mixed Indian thalis and calculates portion macros automatically.

---

## 2. Training in Google Colab: Honest Trade-Offs

| Dimension | Custom Model in Google Colab (YOLOv8 / MobileNet) | Cloud Vision AI (Gemini 2.5 Flash) |
|---|---|---|
| **Inference Cost** | 100% Free (Runs offline on phone via TFLite) | Free tier (1,500 req/day), paid beyond |
| **Inference Latency** | 30ms - 80ms (Instant, on-device) | 1.5s - 3.5s (Network roundtrip) |
| **Offline Support** | Works without Internet | Requires Internet |
| **Multi-Dish / Thali** | Requires dense bounding box dataset | Zero-shot scene decomposition |
| **Curry / Gravy Accuracy**| Low (Dal makhani, sambar, rasam look identical) | High (Leverages multimodal context) |
| **Portion & Macro Calculation** | **Cannot calculate macros.** Only outputs bounding box + label. Requires manual lookup tables. | Estimates 3D volume, mass in grams, carbs, protein, fat. |
| **Maintenance** | High (Dataset gathering, labeling, retraining) | Zero maintenance |

---

## 3. Step-by-Step Guide: Training a Custom Model in Google Colab

If you want an on-device, offline model that detects Indian dishes, the best architecture is **YOLOv8n (Nano)** or **YOLO11n** exported to **TensorFlow Lite (TFLite)**.

### Step 1: Open Google Colab & Select GPU
1. Go to [Google Colab](https://colab.research.google.com/).
2. Change runtime: **Runtime** -> **Change runtime type** -> Select **T4 GPU**.

### Step 2: Install Ultralytics
```python
!pip install ultralytics roboflow
```

### Step 3: Download an Indian Food Dataset
Use an existing annotated dataset from Roboflow Universe or Kaggle:
```python
from roboflow import Roboflow

# Example: Using a public Indian Food dataset from Roboflow Universe
rf = Roboflow(api_key="YOUR_ROBOFLOW_API_KEY")
project = rf.workspace("indian-food-detection").project("indian-food-items")
version = project.version(1)
dataset = version.download("yolov8")
```

### Step 4: Train YOLOv8n (Nano)
```python
from ultralytics import YOLO

# Load lightweight pretrained nano model
model = YOLO("yolov8n.pt")

# Train on Colab GPU
results = model.train(
    data=f"{dataset.location}/data.yaml",
    epochs=50,
    imgsz=640,
    batch=16,
    device=0
)
```

### Step 5: Export to TFLite for Flutter
```python
# Export to TensorFlow Lite format with float32 or int8 quantization
model.export(format="tflite", int8=False)
```
This produces `best_float32.tflite` (approx 12-15 MB).

---

## 4. How to Integrate the Colab Model into Flutter

1. **Copy the Model:**
   Save `best_float32.tflite` and `labels.txt` into `health/assets/models/`.

2. **Add Pubspec Dependency:**
   ```yaml
   dependencies:
     tflite_flutter: ^0.10.4
     image: ^4.2.0
   ```

3. **Inference Pipeline:**
   - Preprocess camera image: Resize to `640x640`, normalize pixels to `[0.0, 1.0]`.
   - Run interpreter: Get output bounding boxes, class scores, and labels.
   - Map detected label to local nutrition catalog in [`food_catalog.dart`](file:///c:/Users/vinay/health2/health/lib/data/food_catalog.dart).

---

## 5. Recommended Hybrid Architecture

The most effective industry pattern for food trackers:

1. **Primary / Instant:** On-device model (or quick catalog search) for standalone single items (apple, banana, roti, samosa).
2. **Deep Meal Analyzer:** Gemini 2.5 Flash for complex plates, thalis, home-cooked curries, and automatic calorie/macro breakdown.
3. **User Confirmation:** Always display top-3 candidate suggestions with an editable portion slider so the user never gets locked into an incorrect prediction.
