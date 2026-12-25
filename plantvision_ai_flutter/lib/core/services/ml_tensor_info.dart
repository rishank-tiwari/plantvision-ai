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
  });

  final List<int> inputShape;
  final String inputType;
  final List<int> outputShape;
  final String outputType;
  final double? inputScale;
  final int? inputZeroPoint;
  final double? outputScale;
  final int? outputZeroPoint;
}

/// Abstract runtime wrapper so Android uses `tflite_flutter_gdx_plus` (LiteRT)
/// while non-FFI platforms (such as App Studio's web-server preview) degrade
/// gracefully to `MlStatus.unavailable` without build failures.
abstract class MlModelRuntime {
  bool get isSupportedOnPlatform;
  bool get isLoaded;
  LoadedTensorInfo? get tensorInfo;

  Future<LoadedTensorInfo> loadFromAsset(String assetPath);

  /// Runs inference on flat NHWC `[1, 224, 224, 3]` float32 RGB `[0..255]` bytes
  /// and returns raw float32 output probabilities.
  Future<List<double>> runFloat32(
    List<List<List<List<double>>>> input4D,
    int outputClassCount,
  );

  void dispose();
}
