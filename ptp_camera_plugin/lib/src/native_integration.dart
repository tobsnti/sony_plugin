import 'dart:async';

import 'package:flutter/services.dart';

import 'api_bridge.dart';
import 'camera_device.dart';
import 'camera_state.dart';
import 'exceptions.dart';
import 'live_view_stream.dart';

/// Native integration layer for communicating with the platform-specific PTP implementation.
/// 
/// This class provides the bridge between the Dart API and the native platform
/// implementation. It handles method channel communication and data conversion.
class NativeIntegration implements CameraLinkCoreBridge {
  static const MethodChannel _methodChannel = MethodChannel('ptp_camera_plugin');
  static const EventChannel _liveViewChannel = EventChannel('ptp_camera_plugin_live_view');
  
  bool _isInitialized = false;
  bool _isDisposed = false;
  
  /// Initialize the native integration layer.
  /// 
  /// This method should be called before any other operations to ensure
  /// the native platform is properly initialized.
  @override
  Future<void> initialize() async {
    if (_isDisposed) {
      throw CameraException.validationError('Native integration has been disposed');
    }
    
    if (_isInitialized) {
      return; // Already initialized
    }
    
    try {
      // Initialize the native platform
      await _methodChannel.invokeMethod('initialize');
      _isInitialized = true;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Get available camera devices.
  /// 
  /// Returns a list of all available camera devices that can be connected to.
  /// This includes USB-connected cameras and network cameras.
  @override
  Future<List<CameraDevice>> getAvailableDevices() async {
    if (!_isInitialized) {
      await initialize();
    }
    
    try {
      final List<dynamic> result = await _methodChannel.invokeMethod('getAvailableDevices');
      return result.map((deviceMap) => CameraDevice.fromMap(deviceMap as Map<String, dynamic>)).toList();
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Connect to a camera device.
  /// 
  /// Establishes a connection to the specified camera device.
  /// 
  /// [deviceId] - The unique identifier of the device to connect to.
  /// If empty, connects to the first available device.
  @override
  Future<void> connect(String deviceId) async {
    if (!_isInitialized) {
      await initialize();
    }
    
    try {
      await _methodChannel.invokeMethod('connectToDevice', {
        'deviceId': deviceId,
      });
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Disconnect from the current camera.
  /// 
  /// Gracefully terminates the connection to the camera and cleans up resources.
  @override
  Future<void> disconnect() async {
    if (!_isInitialized) {
      return; // Not connected
    }
    
    try {
      await _methodChannel.invokeMethod('disconnectFromDevice');
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Capture an image from the camera.
  /// 
  /// Triggers the camera's shutter and captures a high-resolution image.
  /// 
  /// Returns a map containing the captured image data and metadata.
  @override
  Future<Map<String, dynamic>> capture() async {
    if (!_isInitialized) {
      throw CameraException.notConnected();
    }
    
    try {
      final Map<String, dynamic> result = await _methodChannel.invokeMethod('captureImage');
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Get a camera setting value.
  /// 
  /// Retrieves the current value of a specific camera setting.
  /// 
  /// [propertyCode] - The PTP property code for the setting to retrieve.
  /// 
  /// Returns the current value of the setting.
  @override
  Future<dynamic> getSetting(int propertyCode) async {
    if (!_isInitialized) {
      throw CameraException.notConnected();
    }
    
    try {
      final result = await _methodChannel.invokeMethod('getProperty', {
        'propertyCode': propertyCode,
      });
      return result;
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Set a camera setting value.
  /// 
  /// Updates the value of a specific camera setting.
  /// 
  /// [propertyCode] - The PTP property code for the setting to update.
  /// [value] - The new value for the setting.
  @override
  Future<void> setSetting(int propertyCode, dynamic value) async {
    if (!_isInitialized) {
      throw CameraException.notConnected();
    }
    
    try {
      await _methodChannel.invokeMethod('setProperty', {
        'propertyCode': propertyCode,
        'value': value,
      });
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Invoke a method on the native platform.
  /// 
  /// This method provides a generic way to invoke native platform methods.
  /// It's used by the LiveViewStream to communicate with the native layer.
  /// 
  /// [method] - The name of the method to invoke.
  /// [arguments] - The arguments to pass to the method.
  /// 
  /// Returns the result of the method invocation.
  @override
  Future<dynamic> invokeMethod(String method, [Map<String, dynamic>? arguments]) async {
    if (!_isInitialized) {
      throw CameraException.notConnected();
    }
    
    try {
      return await _methodChannel.invokeMethod(method, arguments);
    } on PlatformException catch (e) {
      throw CameraException.fromError(e);
    }
  }
  
  /// Get live view stream.
  /// 
  /// Returns the event channel for live view streaming.
  /// 
  /// Returns the event channel for live view.
  Stream<dynamic> getLiveViewStream() {
    return _liveViewChannel.receiveBroadcastStream();
  }
  
  /// Dispose of the native integration instance.
  /// 
  /// Cleans up all resources associated with this instance.
  @override
  Future<void> dispose() async {
    if (_isDisposed) {
      return; // Already disposed
    }
    
    try {
      await disconnect();
      _isDisposed = true;
    } catch (e) {
      // Ignore errors during disposal
    }
  }
}
