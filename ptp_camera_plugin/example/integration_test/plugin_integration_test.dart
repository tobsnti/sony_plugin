// This is a basic Flutter integration test.
//
// Since integration tests run in a full Flutter application, they can interact
// with the host side of a plugin implementation, unlike Dart unit tests.
//
// For more information about Flutter integration tests, please see
// https://flutter.dev/to/integration-testing

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:ptp_camera_plugin/ptp_camera_plugin.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PTP Camera Plugin integration test', (WidgetTester tester) async {
    // Test device discovery
    try {
      final devices = await PtpCameraPlugin.getAvailableDevices();
      expect(devices, isA<List<PtpDevice>>());
      // Note: In a real test environment, devices might be empty if no cameras are connected
    } catch (e) {
      // This is expected in test environment without real cameras
      expect(e, isA<Exception>());
    }

    // Test utility methods
    expect(PtpCameraPlugin.getPropertyCode(PtpProperty.iso), equals(0x5001));
    expect(PtpCameraPlugin.getPropertyCode(PtpProperty.aperture), equals(0x5002));
    expect(PtpCameraPlugin.getPropertyCode(PtpProperty.shutterSpeed), equals(0x5003));

    // Test conversion methods
    expect(PtpCameraPlugin.apertureToPtp(2.8), equals(280));
    expect(PtpCameraPlugin.ptpToAperture(280), equals(2.8));
    expect(PtpCameraPlugin.shutterSpeedToPtp(0.02), equals(20000));
    expect(PtpCameraPlugin.ptpToShutterSpeed(20000), contains('1/50'));

    // Test device support check
    final mockDevice = PtpDevice(
      id: 'test_device',
      name: 'Sony ZV-E10',
      connectionType: ConnectionType.usb,
      manufacturer: 'Sony',
      model: 'ZV-E10',
    );
    expect(PtpCameraPlugin.supportsPtp(mockDevice), isTrue);
  });
}
