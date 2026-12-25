import 'ml_tensor_info.dart';
import 'ml_runtime_stub.dart' if (dart.library.io) 'ml_runtime_io.dart' as impl;

export 'ml_tensor_info.dart';

MlModelRuntime createMlRuntime() => impl.createPlatformMlRuntime();
