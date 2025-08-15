import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ptp_camera_plugin/ptp_camera_plugin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('ptp_camera_plugin');
  const EventChannel eventChannel = EventChannel('ptp_camera_plugin_live_view');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'getAvailableDevices':
            return [
              {
                'id': 'test_device_1',
                'name': 'Test Camera 1',
                'manufacturer': 'Sony',
                'model': 'A7 III',
                'connectionType': 'USB',
                'isConnected': false,
                'isAvailable': true,
              },
              {
                'id': 'test_device_2',
                'name': 'Test Camera 2',
                'manufacturer': 'Canon',
                'model': 'EOS R5',
                'connectionType': 'USB',
                'isConnected': false,
                'isAvailable': true,
              },
            ];
          case 'connectToDevice':
            return {
              'id': methodCall.arguments['deviceId'],
              'deviceId': methodCall.arguments['deviceId'],
              'isConnected': true,
              'connectionType': 'usb',
            };
          case 'disconnectFromDevice':
            return true;
          case 'captureImage':
            return {
              'success': true,
              'imagePath': '/path/to/captured/image.jpg',
              'fileSize': 1024 * 1024,
              'width': 4000,
              'height': 3000,
            };
          case 'startLiveView':
            return true;
          case 'stopLiveView':
            return true;
          case 'getLiveViewStream':
            return 'ptp_camera_plugin_live_view';
          case 'registerLiveViewListener':
            return true;
          case 'setProperty':
            return true;
          case 'getProperty':
            return 100; // Mock ISO value
          case 'getCameraState':
            return {
              'isConnected': true,
              'isLiveViewEnabled': false,
              'isRecording': false,
              'batteryLevel': 85,
              'iso': 100,
              'aperture': 2.8,
              'shutterSpeed': '1/50s',
              'focusMode': 0,
              'whiteBalance': 0,
              'exposureMode': 0,
              'connectionType': 'usb',
            };
          case 'startBatchCapture':
            return true;
          case 'stopBatchCapture':
            return true;
          case 'cancelBatchCapture':
            return true;
          case 'debugAllDevices':
            return [
              {
                'name': 'Test Camera 1',
                'type': 'USB',
                'capabilities': ['Live View', 'Capture', 'Settings'],
              },
            ];
          case 'checkLiveViewAvailability':
            return {
              'isAvailable': true,
              'reason': 'Live view is supported by this camera',
              'supportedFormats': ['JPEG', 'MJPEG'],
              'maxWidth': 1920,
              'maxHeight': 1080,
              'maxFrameRate': 30.0,
            };
          case 'capturePhoto':
            return {
              'success': true,
              'message': 'Photo captured successfully',
              'response': '0102030405060708',
            };
          case 'startVideoRecording':
            return {
              'success': true,
              'message': 'Video recording started',
              'response': '0102030405060708',
            };
          case 'stopVideoRecording':
            return {
              'success': true,
              'message': 'Video recording stopped',
              'response': '0102030405060708',
            };
          case 'setISO':
            return {
              'success': true,
              'message': 'ISO set to ${methodCall.arguments['iso']}',
              'response': '0102030405060708',
            };
          case 'setAperture':
            return {
              'success': true,
              'message': 'Aperture set to f/${(methodCall.arguments['aperture'] / 100.0).toStringAsFixed(1)}',
              'response': '0102030405060708',
            };
          case 'setShutterSpeed':
            return {
              'success': true,
              'message': 'Shutter speed set to 1/${methodCall.arguments['shutterSpeed']}s',
              'response': '0102030405060708',
            };
          case 'getCameraSettings':
            return {
              'success': true,
              'message': 'Camera settings retrieved',
              'settings': {
                'iso': 100,
                'aperture': 2.8,
                'shutterSpeed': '1/60',
                'focusMode': 'Auto',
                'whiteBalance': 'Auto',
              },
            };
          default:
            return null;
        }
      },
    );

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      eventChannel,
      (MethodCall methodCall) async {
        // Mock live view stream data
        return [1, 2, 3, 4, 5]; // Mock frame data
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(eventChannel, null);
  });

  group('PtpCameraPlugin', () {
    test('getAvailableDevices returns list of devices', () async {
      final devices = await PtpCameraPlugin.getAvailableDevices();
      
      expect(devices, isA<List<Map<String, dynamic>>>());
      expect(devices.length, equals(2));
      
      final firstDevice = devices.first;
      expect(firstDevice['id'], equals('test_device_1'));
      expect(firstDevice['name'], equals('Test Camera 1'));
      expect(firstDevice['manufacturer'], equals('Sony'));
      expect(firstDevice['model'], equals('A7 III'));
    });

    test('connectToDevice establishes connection', () async {
      final result = await PtpCameraPlugin.connectToDevice('test_device_1');
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['id'], equals('test_device_1'));
      expect(result['isConnected'], equals(true));
    });

    test('disconnectFromDevice terminates connection', () async {
      final result = await PtpCameraPlugin.disconnectFromDevice('test_session');
      
      expect(result, equals(true));
    });

    test('captureImage captures image successfully', () async {
      final result = await PtpCameraPlugin.captureImage('test_session');
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['success'], equals(true));
      expect(result['imagePath'], equals('/path/to/captured/image.jpg'));
      expect(result['fileSize'], equals(1024 * 1024));
    });

    test('startLiveView starts live view streaming', () async {
      final result = await PtpCameraPlugin.startLiveView('test_session');
      
      expect(result, equals(true));
    });

    test('stopLiveView stops live view streaming', () async {
      final result = await PtpCameraPlugin.stopLiveView('test_session');
      
      expect(result, equals(true));
    });

    test('getLiveViewStream returns channel name', () async {
      final result = await PtpCameraPlugin.getLiveViewStream('test_session');
      
      expect(result, equals('ptp_camera_plugin_live_view'));
    });

    test('registerLiveViewListener registers listener', () async {
      final result = await PtpCameraPlugin.registerLiveViewListener('test_session');
      
      expect(result, equals(true));
    });

    test('setProperty sets camera property', () async {
      final result = await PtpCameraPlugin.setProperty('test_session', 0x5001, 200);
      
      expect(result, equals(true));
    });

    test('getProperty retrieves camera property', () async {
      final result = await PtpCameraPlugin.getProperty('test_session', 0x5001);
      
      expect(result, equals(100));
    });

    test('getCameraState returns camera state', () async {
      final result = await PtpCameraPlugin.getCameraState('test_session');
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['isConnected'], equals(true));
      expect(result['batteryLevel'], equals(85));
      expect(result['iso'], equals(100));
    });

    test('startBatchCapture starts batch capture', () async {
      final result = await PtpCameraPlugin.startBatchCapture('test_session');
      
      expect(result, equals(true));
    });

    test('stopBatchCapture stops batch capture', () async {
      final result = await PtpCameraPlugin.stopBatchCapture('test_session');
      
      expect(result, equals(true));
    });

    test('cancelBatchCapture cancels batch capture', () async {
      final result = await PtpCameraPlugin.cancelBatchCapture('test_session');
      
      expect(result, equals(true));
    });

    test('debugAllDevices returns debug information', () async {
      final result = await PtpCameraPlugin.debugAllDevices();
      
      expect(result, isA<List<Map<String, dynamic>>>());
      expect(result.length, equals(1));
      
      final device = result.first;
      expect(device['name'], equals('Test Camera 1'));
      expect(device['type'], equals('USB'));
    });

    test('checkLiveViewAvailability checks availability', () async {
      final result = await PtpCameraPlugin.checkLiveViewAvailability('test_device_1');
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['isAvailable'], equals(true));
      expect(result['maxFrameRate'], equals(30.0));
    });

    test('capturePhoto captures photo', () async {
      final result = await PtpCameraPlugin.capturePhoto('test_session');
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['success'], equals(true));
      expect(result['message'], equals('Photo captured successfully'));
    });

    test('startVideoRecording starts video recording', () async {
      final result = await PtpCameraPlugin.startVideoRecording('test_session');
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['success'], equals(true));
      expect(result['message'], equals('Video recording started'));
    });

    test('stopVideoRecording stops video recording', () async {
      final result = await PtpCameraPlugin.stopVideoRecording('test_session');
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['success'], equals(true));
      expect(result['message'], equals('Video recording stopped'));
    });

    test('setISO sets ISO value', () async {
      final result = await PtpCameraPlugin.setISO('test_session', 400);
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['success'], equals(true));
      expect(result['message'], equals('ISO set to 400'));
    });

    test('setAperture sets aperture value', () async {
      final result = await PtpCameraPlugin.setAperture('test_session', 400);
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['success'], equals(true));
      expect(result['message'], equals('Aperture set to f/4.0'));
    });

    test('setShutterSpeed sets shutter speed value', () async {
      final result = await PtpCameraPlugin.setShutterSpeed('test_session', 125);
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['success'], equals(true));
      expect(result['message'], equals('Shutter speed set to 1/125s'));
    });

    test('getCameraSettings retrieves all settings', () async {
      final result = await PtpCameraPlugin.getCameraSettings('test_session');
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['success'], equals(true));
      expect(result['message'], equals('Camera settings retrieved'));
      
      final settings = result['settings'] as Map<String, dynamic>;
      expect(settings['iso'], equals(100));
      expect(settings['aperture'], equals(2.8));
    });

    test('getLiveViewStream returns stream', () {
      final stream = PtpCameraPlugin.getLiveViewStream();
      
      expect(stream, isA<Stream<dynamic>>());
    });
  });
}
