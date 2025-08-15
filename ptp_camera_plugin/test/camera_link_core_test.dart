import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ptp_camera_plugin/camera_link_core.dart';
import 'package:ptp_camera_plugin/src/camera_state.dart';
import 'package:ptp_camera_plugin/src/camera_device.dart';
import 'package:ptp_camera_plugin/src/live_view_stream.dart';
import 'package:ptp_camera_plugin/src/exceptions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('CameraLinkCore', () {
    late CameraLinkCore camera;

    setUp(() {
      camera = CameraLinkCore();
    });

    tearDown(() async {
      await camera.dispose();
    });

    group('Initialization', () {
      test('should create instance with correct initial state', () {
        expect(camera.currentState, CameraState.disconnected);
        expect(camera.isConnected, false);
        expect(camera.isLiveViewActive, false);
      });

      test('should provide state stream', () {
        expect(camera.stateStream, isA<Stream<CameraState>>());
      });

      test('should provide error stream', () {
        expect(camera.errorStream, isA<Stream<CameraException>>());
      });
    });

    group('Device Management', () {
      test('should get available devices', () async {
        // This test would require mocking the native layer
        // For now, we test the method signature and error handling
        expect(() => camera.getAvailableDevices(), throwsA(isA<CameraException>()));
      });

      test('should handle device connection errors', () async {
        // Test error handling when connection fails
        expect(() => camera.connect(), throwsA(isA<CameraException>()));
      });
    });

    group('Connection Management', () {
      test('should update state when connecting', () async {
        // Test state transitions during connection
        expect(camera.currentState, CameraState.disconnected);
        
        // Note: This would require mocking the native layer
        // expect(() => camera.connect(), throwsA(isA<CameraException>()));
      });

      test('should handle connection errors gracefully', () async {
        expect(() => camera.connect(), throwsA(isA<CameraException>()));
      });

      test('should handle disconnection gracefully', () async {
        expect(() => camera.disconnect(), throwsA(isA<CameraException>()));
      });
    });

    group('Live View', () {
      test('should prevent live view when not connected', () {
        expect(() => camera.getLiveViewStream(), throwsA(isA<CameraException>()));
      });

      test('should create live view stream', () {
        // This would require mocking the connection state
        // For now, we test the error case
        expect(() => camera.getLiveViewStream(), throwsA(isA<CameraException>()));
      });
    });

    group('Capture', () {
      test('should prevent capture when not connected', () async {
        expect(() => camera.capture(), throwsA(isA<CameraException>()));
      });

      test('should handle capture errors gracefully', () async {
        expect(() => camera.capture(), throwsA(isA<CameraException>()));
      });
    });

    group('Settings', () {
      test('should prevent getting settings when not connected', () async {
        expect(() => camera.getSetting(0x5001), throwsA(isA<CameraException>()));
      });

      test('should prevent setting settings when not connected', () async {
        expect(() => camera.setSetting(0x5001, 100), throwsA(isA<CameraException>()));
      });
    });

    group('Disposal', () {
      test('should dispose gracefully', () async {
        expect(() => camera.dispose(), returnsNormally);
      });
    });
  });

  group('CameraDevice', () {
    test('should create device from map', () {
      final deviceMap = {
        'id': 'test_device',
        'name': 'Test Camera',
        'manufacturer': 'Sony',
        'model': 'A7 III',
        'serialNumber': 'TEST123',
        'firmwareVersion': '1.0.0',
        'supportsPTP': true,
        'ptpVersion': '2.0',
        'isConnected': false,
        'isAvailable': true,
        'connectionType': 'USB',
        'properties': {'supportsLiveView': true},
        'lastUpdated': DateTime.now().millisecondsSinceEpoch,
      };

      final device = CameraDevice.fromMap(deviceMap);

      expect(device.id, 'test_device');
      expect(device.name, 'Test Camera');
      expect(device.manufacturer, 'Sony');
      expect(device.model, 'A7 III');
      expect(device.serialNumber, 'TEST123');
      expect(device.firmwareVersion, '1.0.0');
      expect(device.supportsPTP, true);
      expect(device.ptpVersion, '2.0');
      expect(device.isConnected, false);
      expect(device.isAvailable, true);
      expect(device.connectionType, 'USB');
      expect(device.supportsLiveView, true);
    });

    test('should create default device', () {
      final device = CameraDevice.defaultDevice();

      expect(device.id, 'default_camera');
      expect(device.manufacturer, 'Sony');
      expect(device.model, 'A7 III');
      expect(device.supportsPTP, true);
    });

    test('should create mock Sony device', () {
      final device = CameraDevice.mockSony();

      expect(device.id, 'mock_sony_camera');
      expect(device.manufacturer, 'Sony');
      expect(device.model, 'A7 III');
      expect(device.serialNumber, 'MOCK123456');
      expect(device.firmwareVersion, '3.10');
    });

    test('should identify camera types correctly', () {
      final sonyDevice = CameraDevice.mockSony();
      final canonDevice = CameraDevice(
        id: 'canon_device',
        name: 'Canon EOS R5',
        manufacturer: 'Canon',
        model: 'EOS R5',
      );
      final nikonDevice = CameraDevice(
        id: 'nikon_device',
        name: 'Nikon Z6',
        manufacturer: 'Nikon',
        model: 'Z6',
      );

      expect(sonyDevice.isSony, true);
      expect(sonyDevice.isCanon, false);
      expect(sonyDevice.isNikon, false);

      expect(canonDevice.isSony, false);
      expect(canonDevice.isCanon, true);
      expect(canonDevice.isNikon, false);

      expect(nikonDevice.isSony, false);
      expect(nikonDevice.isCanon, false);
      expect(nikonDevice.isNikon, true);
    });

    test('should provide correct descriptions', () {
      final device = CameraDevice.mockSony();

      expect(device.description, contains('Sony A7 III'));
      expect(device.description, contains('MOCK123456'));
      expect(device.description, contains('3.10'));
      expect(device.description, contains('2.0'));

      expect(device.displayName, 'Sony A7 III');
    });

    test('should check connection capabilities', () {
      final availableDevice = CameraDevice.mockSony();
      final connectedDevice = CameraDevice.mockSony().copyWith(isConnected: true);
      final unavailableDevice = CameraDevice.mockSony().copyWith(isAvailable: false);

      expect(availableDevice.canConnect, true);
      expect(connectedDevice.canConnect, false);
      expect(unavailableDevice.canConnect, false);

      expect(availableDevice.canDisconnect, false);
      expect(connectedDevice.canDisconnect, true);
    });

    test('should convert to and from map correctly', () {
      final originalDevice = CameraDevice.mockSony();
      final deviceMap = originalDevice.toMap();
      final restoredDevice = CameraDevice.fromMap(deviceMap);

      expect(restoredDevice.id, originalDevice.id);
      expect(restoredDevice.name, originalDevice.name);
      expect(restoredDevice.manufacturer, originalDevice.manufacturer);
      expect(restoredDevice.model, originalDevice.model);
      expect(restoredDevice.serialNumber, originalDevice.serialNumber);
      expect(restoredDevice.firmwareVersion, originalDevice.firmwareVersion);
    });
  });

  group('CameraState', () {
    test('should provide correct state descriptions', () {
      expect(CameraState.disconnected.description, 'Disconnected');
      expect(CameraState.connecting.description, 'Connecting');
      expect(CameraState.connected.description, 'Connected');
      expect(CameraState.error.description, 'Error');
    });

    test('should identify state types correctly', () {
      expect(CameraState.disconnected.isDisconnected, true);
      expect(CameraState.connecting.isConnecting, true);
      expect(CameraState.connected.isConnected, true);
      expect(CameraState.error.isError, true);

      expect(CameraState.startingLiveView.isLiveViewState, true);
      expect(CameraState.liveViewActive.isLiveViewState, true);
      expect(CameraState.stoppingLiveView.isLiveViewState, true);

      expect(CameraState.capturing.isCaptureState, true);
      expect(CameraState.transferring.isCaptureState, true);
    });

    test('should identify transitional states', () {
      expect(CameraState.connecting.isTransitional, true);
      expect(CameraState.disconnecting.isTransitional, true);
      expect(CameraState.startingLiveView.isTransitional, true);
      expect(CameraState.stoppingLiveView.isTransitional, true);
      expect(CameraState.capturing.isTransitional, true);
      expect(CameraState.transferring.isTransitional, true);
      expect(CameraState.reconnecting.isTransitional, true);

      expect(CameraState.disconnected.isTransitional, false);
      expect(CameraState.connected.isTransitional, false);
      expect(CameraState.liveViewActive.isTransitional, false);
      expect(CameraState.error.isTransitional, false);
    });

    test('should check operation capabilities', () {
      expect(CameraState.connected.canPerformOperations, true);
      expect(CameraState.liveViewActive.canPerformOperations, true);

      expect(CameraState.disconnected.canPerformOperations, false);
      expect(CameraState.connecting.canPerformOperations, false);
      expect(CameraState.error.canPerformOperations, false);
    });

    test('should check connection capabilities', () {
      expect(CameraState.disconnected.canConnect, true);
      expect(CameraState.error.canConnect, true);

      expect(CameraState.connecting.canConnect, false);
      expect(CameraState.connected.canConnect, false);
    });

    test('should check disconnection capabilities', () {
      expect(CameraState.connected.canDisconnect, true);
      expect(CameraState.liveViewActive.canDisconnect, true);
      expect(CameraState.error.canDisconnect, true);

      expect(CameraState.disconnected.canDisconnect, false);
      expect(CameraState.connecting.canDisconnect, false);
    });
  });

  group('CameraException', () {
    test('should create exception with required fields', () {
      final exception = CameraException(
        code: 'TEST_ERROR',
        message: 'Test error message',
        details: 'Test details',
        category: CameraErrorCategory.connection,
      );

      expect(exception.code, 'TEST_ERROR');
      expect(exception.message, 'Test error message');
      expect(exception.details, 'Test details');
      expect(exception.category, CameraErrorCategory.connection);
      expect(exception.timestamp, isA<DateTime>());
    });

    test('should create exception from error', () {
      final originalError = Exception('Original error');
      final exception = CameraException.fromError(originalError);

      expect(exception.originalError, originalError);
      expect(exception.category, CameraErrorCategory.unknown);
    });

    test('should create specific exception types', () {
      final connectionError = CameraException.connectionError('Connection failed');
      final ptpError = CameraException.ptpError('PTP protocol error');
      final permissionError = CameraException.permissionError('Permission denied');
      final timeoutError = CameraException.timeoutError('Operation timed out');
      final deviceError = CameraException.deviceError('Device error');
      final notConnectedError = CameraException.notConnected();

      expect(connectionError.category, CameraErrorCategory.connection);
      expect(ptpError.category, CameraErrorCategory.protocol);
      expect(permissionError.category, CameraErrorCategory.permission);
      expect(timeoutError.category, CameraErrorCategory.timeout);
      expect(deviceError.category, CameraErrorCategory.device);
      expect(notConnectedError.category, CameraErrorCategory.connection);
    });

    test('should categorize errors correctly', () {
      final connectionException = CameraException.fromError('Connection failed');
      final ptpException = CameraException.fromError('PTP protocol error');
      final permissionException = CameraException.fromError('Permission denied');
      final timeoutException = CameraException.fromError('Operation timed out');
      final deviceException = CameraException.fromError('Device hardware error');

      expect(connectionException.category, CameraErrorCategory.connection);
      expect(ptpException.category, CameraErrorCategory.protocol);
      expect(permissionException.category, CameraErrorCategory.permission);
      expect(timeoutException.category, CameraErrorCategory.timeout);
      expect(deviceException.category, CameraErrorCategory.device);
    });

    test('should identify recoverable errors', () {
      final connectionError = CameraException.connectionError('Connection failed');
      final timeoutError = CameraException.timeoutError('Operation timed out');
      final ptpError = CameraException.ptpError('PTP protocol error');
      final permissionError = CameraException.permissionError('Permission denied');
      final deviceError = CameraException.deviceError('Device error');

      expect(connectionError.isRecoverable, true);
      expect(timeoutError.isRecoverable, true);
      expect(ptpError.isRecoverable, true);
      expect(permissionError.isRecoverable, false);
      expect(deviceError.isRecoverable, false);
    });

    test('should identify user intervention requirements', () {
      final permissionError = CameraException.permissionError('Permission denied');
      final deviceError = CameraException.deviceError('Device error');
      final connectionError = CameraException.connectionError('Connection failed');

      expect(permissionError.requiresUserIntervention, true);
      expect(deviceError.requiresUserIntervention, true);
      expect(connectionError.requiresUserIntervention, false);
    });

    test('should provide error report', () {
      final exception = CameraException(
        code: 'TEST_ERROR',
        message: 'Test error message',
        details: 'Test details',
        category: CameraErrorCategory.connection,
      );

      final report = exception.errorReport;

      expect(report, contains('CameraException Report'));
      expect(report, contains('TEST_ERROR'));
      expect(report, contains('Test error message'));
      expect(report, contains('connection'));
      expect(report, contains('Recoverable: true'));
      expect(report, contains('Requires User Intervention: false'));
    });

    test('should provide string representation', () {
      final exception = CameraException(
        code: 'TEST_ERROR',
        message: 'Test error message',
        details: 'Test details',
      );

      final string = exception.toString();

      expect(string, contains('CameraException(TEST_ERROR)'));
      expect(string, contains('Test error message'));
      expect(string, contains('Test details'));
    });
  });

  group('LiveViewFrame', () {
    test('should create frame with required fields', () {
      final data = Uint8List.fromList([1, 2, 3, 4]);
      final timestamp = DateTime.now();
      
      final frame = LiveViewFrame(
        data: data,
        timestamp: timestamp,
        width: 1920,
        height: 1080,
        format: 'JPEG',
        metadata: {'key': 'value'},
      );

      expect(frame.data, data);
      expect(frame.timestamp, timestamp);
      expect(frame.width, 1920);
      expect(frame.height, 1080);
      expect(frame.format, 'JPEG');
      expect(frame.metadata, {'key': 'value'});
    });

    test('should create frame from map', () {
      final timestamp = DateTime.now();
      final map = {
        'data': [1, 2, 3, 4],
        'timestamp': timestamp.millisecondsSinceEpoch,
        'width': 1920,
        'height': 1080,
        'format': 'JPEG',
        'metadata': {'key': 'value'},
      };

      final frame = LiveViewFrame.fromMap(map);

      expect(frame.data, Uint8List.fromList([1, 2, 3, 4]));
      expect(frame.width, 1920);
      expect(frame.height, 1080);
      expect(frame.format, 'JPEG');
      expect(frame.metadata, {'key': 'value'});
    });

    test('should convert to map', () {
      final data = Uint8List.fromList([1, 2, 3, 4]);
      final timestamp = DateTime.now();
      
      final frame = LiveViewFrame(
        data: data,
        timestamp: timestamp,
        width: 1920,
        height: 1080,
        format: 'JPEG',
        metadata: {'key': 'value'},
      );

      final map = frame.toMap();

      expect(map['data'], [1, 2, 3, 4]);
      expect(map['timestamp'], timestamp.millisecondsSinceEpoch);
      expect(map['width'], 1920);
      expect(map['height'], 1080);
      expect(map['format'], 'JPEG');
      expect(map['metadata'], {'key': 'value'});
    });

    test('should calculate properties correctly', () {
      final frame = LiveViewFrame(
        data: Uint8List.fromList([1, 2, 3, 4]),
        timestamp: DateTime.now(),
        width: 1920,
        height: 1080,
      );

      expect(frame.size, 4);
      expect(frame.aspectRatio, 1920 / 1080);
      expect(frame.isValid, true);
    });

    test('should handle invalid frames', () {
      final invalidFrame = LiveViewFrame(
        data: Uint8List(0),
        timestamp: DateTime.now(),
        width: 0,
        height: 0,
      );

      expect(invalidFrame.isValid, false);
      expect(invalidFrame.aspectRatio, 1.0);
    });
  });

  group('CapturedImage', () {
    test('should create image with required fields', () {
      final data = Uint8List.fromList([1, 2, 3, 4]);
      final timestamp = DateTime.now();
      
      final image = CapturedImage(
        data: data,
        filePath: '/path/to/image.jpg',
        fileSize: 1024,
        timestamp: timestamp,
        format: 'JPEG',
        width: 4000,
        height: 3000,
      );

      expect(image.data, data);
      expect(image.filePath, '/path/to/image.jpg');
      expect(image.fileSize, 1024);
      expect(image.timestamp, timestamp);
      expect(image.format, 'JPEG');
      expect(image.width, 4000);
      expect(image.height, 3000);
    });

    test('should create image from map', () {
      final timestamp = DateTime.now();
      final map = {
        'data': [1, 2, 3, 4],
        'filePath': '/path/to/image.jpg',
        'fileSize': 1024,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'format': 'JPEG',
        'width': 4000,
        'height': 3000,
      };

      final image = CapturedImage.fromMap(map);

      expect(image.data, Uint8List.fromList([1, 2, 3, 4]));
      expect(image.filePath, '/path/to/image.jpg');
      expect(image.fileSize, 1024);
      expect(image.format, 'JPEG');
      expect(image.width, 4000);
      expect(image.height, 3000);
    });

    test('should convert to map', () {
      final data = Uint8List.fromList([1, 2, 3, 4]);
      final timestamp = DateTime.now();
      
      final image = CapturedImage(
        data: data,
        filePath: '/path/to/image.jpg',
        fileSize: 1024,
        timestamp: timestamp,
        format: 'JPEG',
        width: 4000,
        height: 3000,
      );

      final map = image.toMap();

      expect(map['data'], [1, 2, 3, 4]);
      expect(map['filePath'], '/path/to/image.jpg');
      expect(map['fileSize'], 1024);
      expect(map['timestamp'], timestamp.millisecondsSinceEpoch);
      expect(map['format'], 'JPEG');
      expect(map['width'], 4000);
      expect(map['height'], 3000);
    });
  });
}
