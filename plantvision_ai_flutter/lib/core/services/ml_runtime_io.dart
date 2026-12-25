import 'package:tflite_flutter_gdx_plus/tflite_flutter_gdx_plus.dart';

import 'ml_tensor_info.dart';

MlModelRuntime createPlatformMlRuntime() => _TfliteMlRuntime();

class _TfliteMlRuntime implements MlModelRuntime {
  Interpreter? _interpreter;
  LoadedTensorInfo? _tensorInfo;

  @override
  bool get isSupportedOnPlatform => true;

  @override
  bool get isLoaded => _interpreter != null;

  @override
  LoadedTensorInfo? get tensorInfo => _tensorInfo;

  @override
  Future<LoadedTensorInfo> loadFromAsset(String assetPath) async {
    _interpreter?.close();
    final options = InterpreterOptions()..threads = 2;
    final interpreter = await Interpreter.fromAsset(
      assetPath,
      options: options,
    );
    interpreter.allocateTensors();

    final inputTensor = interpreter.getInputTensor(0);
    final outputTensor = interpreter.getOutputTensor(0);

    final info = LoadedTensorInfo(
      inputShape: List<int>.unmodifiable(inputTensor.shape),
      inputType: inputTensor.type.name,
      outputShape: List<int>.unmodifiable(outputTensor.shape),
      outputType: outputTensor.type.name,
      inputScale: inputTensor.params.scale,
      inputZeroPoint: inputTensor.params.zeroPoint,
      outputScale: outputTensor.params.scale,
      outputZeroPoint: outputTensor.params.zeroPoint,
    );

    _interpreter = interpreter;
    _tensorInfo = info;
    return info;
  }

  @override
  Future<List<double>> runFloat32(
    List<List<List<List<double>>>> input4D,
    int outputClassCount,
  ) async {
    final interpreter = _interpreter;
    if (interpreter == null) {
      throw StateError('TFLite interpreter is not loaded.');
    }
    final outputBuffer = List.generate(
      1,
      (_) => List<double>.filled(outputClassCount, 0.0),
    );
    interpreter.run(input4D, outputBuffer);
    return outputBuffer.first;
  }

  @override
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _tensorInfo = null;
  }
}
