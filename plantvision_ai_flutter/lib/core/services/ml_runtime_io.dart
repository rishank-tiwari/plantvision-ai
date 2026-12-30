import 'package:flutter/foundation.dart';
import 'package:tflite_flutter_gdx_plus/tflite_flutter_gdx_plus.dart';

import 'ml_tensor_info.dart';

MlModelRuntime createPlatformMlRuntime() => _TfliteMlRuntime();

class _TfliteMlRuntime implements EmbeddingMlModelRuntime {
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
    final outputTensors = interpreter.getOutputTensors();
    if (outputTensors.isEmpty) {
      interpreter.close();
      throw StateError('TFLite model has no output tensors.');
    }

    // Map multi-output tensors strictly by shape so TFLite output reordering
    // (e.g. output[0]=[1,1024], output[1]=[1,38]) can never silently swap buffers.
    var probIdx = 0;
    int? embIdx;
    if (outputTensors.length > 1) {
      for (var i = 0; i < outputTensors.length; i++) {
        final s = outputTensors[i].shape;
        if (s.length == 2 && s[0] == 1 && s[1] == 1024) {
          embIdx = i;
        } else if (s.length == 2 && s[0] == 1 && s[1] != 1024) {
          probIdx = i;
        }
      }
    }

    final probTensor = outputTensors[probIdx];
    final embTensor = embIdx != null ? outputTensors[embIdx] : null;

    final info = LoadedTensorInfo(
      inputShape: List<int>.unmodifiable(inputTensor.shape),
      inputType: inputTensor.type.name,
      outputShape: List<int>.unmodifiable(probTensor.shape),
      outputType: probTensor.type.name,
      inputScale: inputTensor.params.scale,
      inputZeroPoint: inputTensor.params.zeroPoint,
      outputScale: probTensor.params.scale,
      outputZeroPoint: probTensor.params.zeroPoint,
      outputCount: outputTensors.length,
      probabilitiesOutputIndex: probIdx,
      embeddingOutputIndex: embIdx,
      embeddingShape: embTensor != null
          ? List<int>.unmodifiable(embTensor.shape)
          : null,
      embeddingType: embTensor?.type.name,
    );

    _interpreter = interpreter;
    _tensorInfo = info;
    if (kDebugMode) {
      debugPrint('[PlantML] Loaded asset=$assetPath outputs=${info.outputCount} probIdx=${info.probabilitiesOutputIndex} ${info.outputShape} embIdx=${info.embeddingOutputIndex} ${info.embeddingShape}');
    }
    return info;
  }

  @override
  Future<List<double>> runFloat32(
    List<List<List<List<double>>>> input4D,
    int outputClassCount,
  ) async {
    final info = _tensorInfo;
    if (info != null && info.outputCount > 1) {
      final res = await runFloat32WithEmbedding(input4D, outputClassCount);
      return res.probabilities;
    }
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
  Future<MlInferenceOutput> runFloat32WithEmbedding(
    List<List<List<List<double>>>> input4D,
    int outputClassCount,
  ) async {
    final interpreter = _interpreter;
    final info = _tensorInfo;
    if (interpreter == null || info == null) {
      throw StateError('TFLite interpreter is not loaded.');
    }

    final probBuffer = List.generate(
      1,
      (_) => List<double>.filled(outputClassCount, 0.0),
    );

    final embIdx = info.embeddingOutputIndex;
    final embShape = info.embeddingShape;
    if (embIdx == null || embShape == null || embShape.length != 2) {
      interpreter.run(input4D, probBuffer);
      return MlInferenceOutput(probabilities: probBuffer.first);
    }

    final embDim = embShape[1];
    final embBuffer = List.generate(
      1,
      (_) => List<double>.filled(embDim, 0.0),
    );

    final outputs = <int, Object>{
      info.probabilitiesOutputIndex: probBuffer,
      embIdx: embBuffer,
    };
    final sw = Stopwatch()..start();
    interpreter.runForMultipleInputs([input4D], outputs);
    sw.stop();
    if (kDebugMode) {
      debugPrint('[PlantML] Dual inference finished in ${sw.elapsedMilliseconds}ms (probIdx=${info.probabilitiesOutputIndex}, embIdx=$embIdx)');
    }
    return MlInferenceOutput(
      probabilities: probBuffer.first,
      embedding: embBuffer.first,
    );
  }

  @override
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _tensorInfo = null;
  }
}
