# Bundled Custom-Trained ML Model Provenance

- **Origin**: Custom fine-tuned in `E:\plantvision_ml` (replaces the prior Hugging Face `khhamid/plants-diseases-lite-model` asset)
- **Architecture**: `mobilenetv3_small_100` (`timm 1.0.32`, ImageNet pretrained backbone, unified 38-class head, `1,556,806` parameters)
- **Training Pipeline**: PyTorch `2.5.1+cu121` (CUDA 12.1, `bfloat16` AMP, NVIDIA RTX 4050 Laptop GPU), `best_model.pt` (Epoch 19 of 20)
- **Training Dataset**: Leak-free leaf-grouped 38-class PlantVillage augmented split (`train = 70,288` images / `36,675` groups, `valid = 17,579` images / `9,143` groups, `0` leaf-group overlap, `0` SHA-256 overlap, `0` confirmed D4 pixel leaks)
- **Export Pipeline**: PyTorch → ONNX (opset 17, PyTorch↔ONNX max abs diff `1.19e-07`) → `onnx2tf 1.27.10` SavedModel → TFLite FP16 (`tensorflow-cpu 2.19.1`)
- **Quantization / Size**: FP16 weight-quantized, `FLOAT32` I/O (`TFL3`, `3,148,772` bytes / `3.003 MB`)
- **SHA-256**: `38FA6FDF9E4CC759202F714313E495EE8FC44D7BE7E2C9F43084B1DBED732C91`
- **Verified Full-Validation Metrics (`17,579` unseen-leaf images)**:
  - Top-1 Accuracy: **`99.8407%`** (`100.00%` agreement with PyTorch)
  - Top-3 Set Agreement with PyTorch: **`98.80%`**
  - Macro F1: **`99.8383%`** (`+0.00%` delta vs PyTorch)
- **Scope**: 38-class PlantVillage crop/leaf-condition classifier (NOT a universal plant species identifier). Lab-background training images may exhibit lower accuracy on cluttered real-world phone photos.
- **Verified Tensor Contract**:
  - Input: `FLOAT32`, NHWC shape `[1, 224, 224, 3]`, raw RGB `[0.0, 255.0]` (NO quantization; do NOT pre-normalize!)
  - Built-in preprocessing: `((x / 255.0) - [0.485, 0.456, 0.406]) / [0.229, 0.224, 0.225]` embedded inside graph
  - Output: `FLOAT32`, shape `[1, 38]`, Softmax probabilities in `[0.0, 1.0]`, sum ≈ `1.0` (`max error <= 3.58e-07`)
  - Labels: `labels.txt` (38 classes, indices `0..37`, unchanged)
- **Original Model Backup**: `E:\plantvision_ml\outputs\backup\plant_classifier_original_khhamid.tflite` (`1,126,424` bytes, SHA-256 `4DB78869C94C58DC55FFCADA595F44D263CDE56B3D376370202E04C24459996D`)
