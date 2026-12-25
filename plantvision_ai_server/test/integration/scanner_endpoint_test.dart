import 'dart:convert';
import 'dart:typed_data';

import 'package:plantvision_ai_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

ByteData _validJpegByteData() {
  final bytes = Uint8List(64);
  bytes[0] = 0xFF;
  bytes[1] = 0xD8;
  bytes[2] = 0xFF;
  bytes[3] = 0xE0;
  return ByteData.sublistView(bytes);
}

void main() {
  withServerpod('Given ScannerEndpoint', (sessionBuilder, endpoints) {
    late UuidValue userAId;
    late UuidValue userBId;
    late TestSessionBuilder userASession;
    late TestSessionBuilder userBSession;

    setUp(() async {
      final session = sessionBuilder.build();
      final userA = await AuthUser.db.insertRow(
        session,
        AuthUser(
          createdAt: DateTime.now().toUtc(),
          scopeNames: {},
          blocked: false,
        ),
      );
      final userB = await AuthUser.db.insertRow(
        session,
        AuthUser(
          createdAt: DateTime.now().toUtc(),
          scopeNames: {},
          blocked: false,
        ),
      );
      userAId = userA.id!;
      userBId = userB.id!;
      userASession = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          userAId.uuid,
          {},
        ),
      );
      userBSession = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          userBId.uuid,
          {},
        ),
      );
    });

    test('when unauthenticated then createScanUpload throws', () async {
      final unauthed = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.unauthenticated(),
      );
      await expectLater(
        endpoints.scanner.createScanUpload(unauthed, 'jpg'),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'when extension is unsupported then createScanUpload throws AppException',
      () async {
        await expectLater(
          endpoints.scanner.createScanUpload(userASession, 'exe'),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'INVALID_FILE_TYPE',
            ),
          ),
        );
      },
    );

    test(
      'when creating upload ticket then path is scoped to authenticated user',
      () async {
        final ticket = await endpoints.scanner.createScanUpload(
          userASession,
          'jpeg',
        );
        expect(ticket.scanId, isNotNull);
        expect(ticket.storageId, 'private');
        expect(ticket.path, startsWith('scans/${userAId.uuid}/'));
        expect(ticket.path, endsWith('.jpg'));
        expect(ticket.uploadDescription, isNotEmpty);
      },
    );

    test(
      'when linking scan to another user plant then createScanUpload throws NOT_FOUND',
      () async {
        final session = userBSession.build();
        final foreignPlant = await Plant.db.insertRow(
          session,
          Plant(
            authUserId: userBId,
            nickname: 'User B Fern',
            commonName: 'Boston Fern',
          ),
        );

        await expectLater(
          endpoints.scanner.createScanUpload(
            userASession,
            'jpg',
            plantId: foreignPlant.id,
          ),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'NOT_FOUND'),
          ),
        );
      },
    );

    test(
      'when analyzing unuploaded scan then throws UPLOAD_NOT_FOUND and marks failed',
      () async {
        final ticket = await endpoints.scanner.createScanUpload(
          userASession,
          'jpg',
        );

        await expectLater(
          endpoints.scanner.analyzeScan(
            userASession,
            ticket.scanId!,
            mlStatus: MlStatus.unavailable,
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'UPLOAD_NOT_FOUND',
            ),
          ),
        );

        final scan = await PlantScan.db.findById(
          userASession.build(),
          ticket.scanId!,
        );
        expect(scan?.status, ScanStatus.failed);
      },
    );

    test(
      'when uploading spoofed non-image bytes then analyzeScan rejects and marks failed',
      () async {
        final ticket = await endpoints.scanner.createScanUpload(
          userASession,
          'jpg',
        );
        final session = userASession.build();
        final fakeBytes = Uint8List.fromList(
          utf8.encode('This is plain text pretending to be a plant JPEG file.'),
        );
        await session.storage.storeFile(
          storageId: 'private',
          path: ticket.path,
          byteData: ByteData.sublistView(fakeBytes),
        );

        await expectLater(
          endpoints.scanner.analyzeScan(
            userASession,
            ticket.scanId!,
            mlStatus: MlStatus.unavailable,
          ),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'INVALID_IMAGE'),
          ),
        );

        final scan = await PlantScan.db.findById(session, ticket.scanId!);
        expect(scan?.status, ScanStatus.failed);
      },
    );

    test(
      'when valid JPEG uploaded in test mode then persists real ML and graceful unavailable AI',
      () async {
        final ticket = await endpoints.scanner.createScanUpload(
          userASession,
          'jpg',
        );
        final session = userASession.build();
        await session.storage.storeFile(
          storageId: 'private',
          path: ticket.path,
          byteData: _validJpegByteData(),
        );

        final result = await endpoints.scanner.analyzeScan(
          userASession,
          ticket.scanId!,
          mlStatus: MlStatus.ok,
          mlModelName: 'test_mobilenetv3',
          mlModelVersion: '1.0',
          mlTopLabel: 'Tomato___healthy',
          mlConfidence: 0.88,
          mlTopPredictions: [
            MlPredictionDto(label: 'Tomato___healthy', confidence: 0.88),
            MlPredictionDto(label: 'Tomato___Early_blight', confidence: 0.08),
          ],
        );

        expect(result.scan.status, ScanStatus.completed);
        expect(result.scan.mlStatus, MlStatus.ok);
        expect(result.scan.mlTopLabel, 'Tomato___healthy');
        expect(result.scan.mlConfidence, 0.88);
        expect(result.mlPredictions, hasLength(2));
        // test: environment has no geminiApiKey, so AI reports unavailable honestly.
        expect(result.scan.aiStatus, AiStatus.unavailable);
        expect(result.scan.healthScore, isNull);
        expect(result.isLowConfidence, isTrue);
        expect(result.warningMessage, isNotNull);
      },
    );

    test(
      'when another user accesses scan detail or deletes then throws NOT_FOUND',
      () async {
        final ticket = await endpoints.scanner.createScanUpload(
          userASession,
          'jpg',
        );

        await expectLater(
          endpoints.scanner.getScanDetail(userBSession, ticket.scanId!),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'NOT_FOUND'),
          ),
        );
        await expectLater(
          endpoints.scanner.deleteScan(userBSession, ticket.scanId!),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'NOT_FOUND'),
          ),
        );

        final userBHistory = await endpoints.scanner.getScanHistory(
          userBSession,
          limit: 20,
          offset: 0,
        );
        expect(userBHistory, isEmpty);

        final userAHistory = await endpoints.scanner.getScanHistory(
          userASession,
          limit: 20,
          offset: 0,
        );
        expect(userAHistory, hasLength(1));

        await endpoints.scanner.deleteScan(userASession, ticket.scanId!);
        final afterDelete = await endpoints.scanner.getScanHistory(
          userASession,
          limit: 20,
          offset: 0,
        );
        expect(afterDelete, isEmpty);
      },
    );
  });
}
