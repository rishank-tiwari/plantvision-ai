import 'ml_tensor_info.dart';

MlModelRuntime createPlatformMlRuntime() => _UnsupportedMlRuntime();

class _UnsupportedMlRuntime implements MlModelRuntime {
  @override
  bool get isSupportedOnPlatform => false;

  @override
  bool get isLoaded => false;

  @override
  LoadedTensorInfo? get tensorInfo => null;

  @override
  Future<LoadedTensorInfo> loadFromAsset(String assetPath) {
    throw UnsupportedError(
      'On-device TFLite inference is only supported on native Android/mobile builds.',
    );
  }

  @override
  Future<List<double>> runFloat32(
    List<List<List<List<double>>>> input4D,
    int outputClassCount,
  ) {
    throw UnsupportedError(
      'On-device TFLite inference is only supported on native Android/mobile builds.',
    );
  }

  @override
  void dispose() {}
}
