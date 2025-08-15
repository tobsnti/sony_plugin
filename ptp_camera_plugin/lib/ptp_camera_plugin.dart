
import 'dart:convert';
import 'package:flutter/services.dart';

import 'camera_link_core.dart';
import 'src/exceptions.dart';

/// PTP Camera Plugin for Flutter
/// 
/// This plugin provides a high-level API for controlling cameras via the
/// Picture Transfer Protocol (PTP). It abstracts the complexity of PTP
/// communication and provides a simple, intuitive interface for Flutter
/// developers.
class PtpCameraPlugin {
  static const MethodChannel _channel = MethodChannel('ptp_camera_plugin');
  static const EventChannel _liveViewChannel = EventChannel('ptp_camera_plugin_live_view');
  
  /// Register the plugin with Flutter
  static void registerWith([dynamic registrar]) {
    // Plugin registration is handled by the native side
    // This method is required by Flutter's plugin system
    // but no additional registration is needed for this plugin
  }
  

  
  /// Initialize the plugin
  /// 
  /// Initializes the PTP camera plugin.
  /// 
  /// Returns true if initialization was successful.
  static Future<bool> initialize() async {
    try {
      final bool result = await _channel.invokeMethod('initialize');
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Get available camera devices
  /// 
  /// Returns a list of all available camera devices that can be connected to.
  /// This includes USB-connected cameras and network cameras.
  /// 
  /// Returns a list of device information maps.
  static Future<List<Map<String, dynamic>>> getAvailableDevices() async {
    try {
      final List<dynamic> result = await _channel.invokeMethod('getAvailableDevices');
      return result.map((device) {
        if (device is Map) {
          return Map<String, dynamic>.from(device);
        }
        throw Exception('Invalid device data format');
      }).toList();
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Connect to a camera device
  /// 
  /// Establishes a connection to the specified camera device.
  /// 
  /// [deviceId] - The unique identifier of the device to connect to.
  /// 
  /// Returns connection information including session ID.
  static Future<Map<String, dynamic>> connectToDevice(String deviceId) async {
    try {
      final result = await _channel.invokeMethod('connectToDevice', {
        'deviceId': deviceId,
      });
      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Disconnect from a camera device
  /// 
  /// Gracefully terminates the connection to the camera device.
  /// 
  /// [sessionId] - The session ID of the connection to terminate.
  /// 
  /// Returns true if disconnection was successful.
  static Future<bool> disconnectFromDevice(String sessionId) async {
    try {
      final bool result = await _channel.invokeMethod('disconnectFromDevice', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Capture an image from the camera
  /// 
  /// Triggers the camera's shutter and captures a high-resolution image.

  
  /// Start live view streaming
  /// 
  /// Begins streaming live view frames from the camera.
  /// 
  /// Returns true if live view was started successfully.
  static Future<bool> startLiveView() async {
    try {
      final bool result = await _channel.invokeMethod('startLiveView');
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Capture image
  /// 
  /// Captures an image using the exact S1/S2 shutter sequence.
  /// 
  /// Returns true if capture was successful.
  static Future<bool> captureImage() async {
    try {
      final bool result = await _channel.invokeMethod('captureImage');
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Set live view frame callback
  /// 
  /// Sets a callback function to receive live view frame data.
  /// 
  /// [callback] - The callback function to receive frame data.
  static void setLiveViewFrameCallback(void Function(Uint8List frameData) callback) {
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onLiveViewFrame':
          final frameDataString = call.arguments['frameData'] as String;
          final frameData = base64Decode(frameDataString);
          callback(frameData);
          break;
      }
    });
  }
  
  /// Stop live view streaming
  /// 
  /// Stops the live view stream from the camera.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns true if live view was stopped successfully.
  static Future<bool> stopLiveView(String sessionId) async {
    try {
      final bool result = await _channel.invokeMethod('stopLiveView', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Check Live View status
  /// 
  /// Checks if Live View is available and enabled on the camera.
  /// 
  /// Returns true if Live View is available.
  static Future<bool> checkLiveViewStatus() async {
    try {
      final bool result = await _channel.invokeMethod('checkLiveViewStatus');
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  

  
  /// Get live view stream channel name
  /// 
  /// Returns the event channel name for live view streaming.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns the event channel name.
  static Future<String> getLiveViewStreamName(String sessionId) async {
    try {
      final String result = await _channel.invokeMethod('getLiveViewStream', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Register live view listener
  /// 
  /// Registers a listener for live view events.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns true if listener was registered successfully.
  static Future<bool> registerLiveViewListener(String sessionId) async {
    try {
      final bool result = await _channel.invokeMethod('registerLiveViewListener', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Set camera property
  /// 
  /// Sets a specific camera property value.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// [propertyCode] - The PTP property code to set.
  /// [value] - The new value for the property.
  /// 
  /// Returns true if property was set successfully.
  static Future<bool> setProperty(String sessionId, int propertyCode, int value) async {
    try {
      final bool result = await _channel.invokeMethod('setProperty', {
        'sessionId': sessionId,
        'propertyCode': propertyCode,
        'value': value,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Get camera property
  /// 
  /// Retrieves the current value of a camera property.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// [propertyCode] - The PTP property code to retrieve.
  /// 
  /// Returns the current property value.
  static Future<int> getProperty(String sessionId, int propertyCode) async {
    try {
      final int result = await _channel.invokeMethod('getProperty', {
        'sessionId': sessionId,
        'propertyCode': propertyCode,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Get camera state
  /// 
  /// Retrieves the current state of the camera.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns camera state information.
  static Future<Map<String, dynamic>> getCameraState(String sessionId) async {
    try {
      final Map<String, dynamic> result = await _channel.invokeMethod('getCameraState', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Start batch capture
  /// 
  /// Begins batch capture mode for multiple images.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns true if batch capture was started successfully.
  static Future<bool> startBatchCapture(String sessionId) async {
    try {
      final bool result = await _channel.invokeMethod('startBatchCapture', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Stop batch capture
  /// 
  /// Stops batch capture mode.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns true if batch capture was stopped successfully.
  static Future<bool> stopBatchCapture(String sessionId) async {
    try {
      final bool result = await _channel.invokeMethod('stopBatchCapture', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Cancel batch capture
  /// 
  /// Cancels the current batch capture operation.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns true if batch capture was cancelled successfully.
  static Future<bool> cancelBatchCapture(String sessionId) async {
    try {
      final bool result = await _channel.invokeMethod('cancelBatchCapture', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Debug all devices
  /// 
  /// Returns debug information for all available devices.
  /// 
  /// Returns debug information for all devices.
  static Future<List<Map<String, dynamic>>> debugAllDevices() async {
    try {
      final List<dynamic> result = await _channel.invokeMethod('debugAllDevices');
      return result.cast<Map<String, dynamic>>();
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Check live view availability
  /// 
  /// Checks if live view is available for a specific device.
  /// 
  /// [deviceId] - The unique identifier of the device to check.
  /// 
  /// Returns live view availability information.
  static Future<Map<String, dynamic>> checkLiveViewAvailability(String deviceId) async {
    try {
      final Map<String, dynamic> result = await _channel.invokeMethod('checkLiveViewAvailability', {
        'deviceId': deviceId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Capture photo
  /// 
  /// Captures a single photo using the camera.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns capture result information.
  static Future<Map<String, dynamic>> capturePhoto(String sessionId) async {
    try {
      final Map<String, dynamic> result = await _channel.invokeMethod('capturePhoto', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Start video recording
  /// 
  /// Begins video recording with the camera.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns recording result information.
  static Future<Map<String, dynamic>> startVideoRecording(String sessionId) async {
    try {
      final Map<String, dynamic> result = await _channel.invokeMethod('startVideoRecording', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Stop video recording
  /// 
  /// Stops video recording with the camera.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns recording result information.
  static Future<Map<String, dynamic>> stopVideoRecording(String sessionId) async {
    try {
      final Map<String, dynamic> result = await _channel.invokeMethod('stopVideoRecording', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Set ISO value
  /// 
  /// Sets the ISO sensitivity value for the camera.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// [iso] - The ISO value to set.
  /// 
  /// Returns setting result information.
  static Future<Map<String, dynamic>> setISO(String sessionId, int iso) async {
    try {
      final Map<String, dynamic> result = await _channel.invokeMethod('setISO', {
        'sessionId': sessionId,
        'iso': iso,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Set aperture value
  /// 
  /// Sets the aperture value for the camera.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// [aperture] - The aperture value to set (in hundredths, e.g., 280 for f/2.8).
  /// 
  /// Returns setting result information.
  static Future<Map<String, dynamic>> setAperture(String sessionId, int aperture) async {
    try {
      final Map<String, dynamic> result = await _channel.invokeMethod('setAperture', {
        'sessionId': sessionId,
        'aperture': aperture,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Set shutter speed value
  /// 
  /// Sets the shutter speed value for the camera.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// [shutterSpeed] - The shutter speed value to set.
  /// 
  /// Returns setting result information.
  static Future<Map<String, dynamic>> setShutterSpeed(String sessionId, int shutterSpeed) async {
    try {
      final Map<String, dynamic> result = await _channel.invokeMethod('setShutterSpeed', {
        'sessionId': sessionId,
        'shutterSpeed': shutterSpeed,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Get camera settings
  /// 
  /// Retrieves all current camera settings.
  /// 
  /// [sessionId] - The session ID of the connected camera.
  /// 
  /// Returns all camera settings.
  static Future<Map<String, dynamic>> getCameraSettings(String sessionId) async {
    try {
      final Map<String, dynamic> result = await _channel.invokeMethod('getCameraSettings', {
        'sessionId': sessionId,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Get live view stream
  /// 
  /// Returns the event channel for live view streaming.
  /// 
  /// Returns the event channel for live view.
  static Stream<dynamic> getLiveViewStream() {
    return _liveViewChannel.receiveBroadcastStream();
  }
}

/// Exception thrown by PTP Camera Plugin operations
class PtpCameraException implements Exception {
  /// Error code identifying the type of error
  final String code;
  
  /// Human-readable error message
  final String message;
  
  PtpCameraException(this.code, this.message);
  
  @override
  String toString() => 'PtpCameraException($code, $message)';
}
