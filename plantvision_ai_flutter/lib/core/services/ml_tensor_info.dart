/// Verified runtime tensor metadata returned after loading the `.tflite` model.
class LoadedTensorInfo {
  const LoadedTensorInfo({
    required this.inputShape,
    required this.inputType,
    required this.outputShape,
    required this.outputType,
    this.inputScale,
    this.inputZeroPoint,
    this.outputScale,
    this.outputZeroPoint,
    this.outputCount = 1,
    this.probabilitiesOutputIndex = 0,
    this.embeddingOutputIndex,
    this.embeddingShape,
    this.embeddingType,
  });

  final List<int> inputShape;
  final String inputType;
  final List<int> outputShape;
  final String outputType;
  final double? inputScale;
  final int? inputZeroPoint;
  final double? outputScale;
  final int? outputZeroPoint;

  /// Number of output tensors on the loaded TFLite model (1 = legacy, 2 = dual OOD).
  final int outputCount;

  /// Output slot index (0-based) for `[1, 38]` Softmax probabilities.
  /// Mapped dynamically by shape because TFLite can reorder multi-output tensors.
  final int probabilitiesOutputIndex;

  /// Output slot index (0-based) for `[1, 1024]` L2-normalized embedding, if present.
  final int? embeddingOutputIndex;
  final List<int>? embeddingShape;
  final String? embeddingType;

  bool get hasEmbeddingOutput =>
      embeddingOutputIndex != null && embeddingShape != null;
}

/// Output bundle returned by dual-output inference runtimes.
class MlInferenceOutput {
  const MlInferenceOutput({required this.probabilities, this.embedding});

  final List<double> probabilities;
  final List<double>? embedding;
}

/// Abstract runtime wrapper so Android uses `tflite_flutter_gdx_plus` (LiteRT)
/// while non-FFI platforms (such as App Studio's web-server preview) degrade
/// gracefully to `MlStatus.unavailable` without build failures.
abstract class MlModelRuntime {
  bool get isSupportedOnPlatform;
  bool get isLoaded;
  LoadedTensorInfo? get tensorInfo;

  Future<LoadedTensorInfo> loadFromAsset(String assetPath);

  /// Runs inference on NHWC `[1, 224, 224, 3]` float32 RGB `[0..255]` input
  /// and returns raw float32 output probabilities.
  Future<List<double>> runFloat32(
    List<List<List<List<double>>>> input4D,
    int outputClassCount,
  );

  void dispose();
}

/// Optional extension for runtimes that expose the 1024-d penultimate embedding
/// alongside class probabilities in a single forward pass.
abstract class EmbeddingMlModelRuntime extends MlModelRuntime {
  Future<MlInferenceOutput> runFloat32WithEmbedding(
    List<List<List<List<double>>>> input4D,
    int outputClassCount,
  );
}
