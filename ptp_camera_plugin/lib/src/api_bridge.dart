import 'dart:async';

import 'package:flutter/services.dart';

import 'camera_device.dart';
import 'camera_state.dart';
import 'exceptions.dart';
import 'live_view_stream.dart';

/// Bridge interface for communicating with the native camera implementation.
/// 
/// This interface defines the contract for all camera operations that need
/// to communicate with the native platform layer. It provides a clean
/// abstraction that can be easily mocked for testing.
abstract class CameraLinkCoreBridge {
  /// Initialize the camera system.
  /// 
  /// This method should be called before any other operations to ensure
  /// the native camera system is properly initialized.
  Future<void> initialize();
  
  /// Get available camera devices.
  /// 
  /// Returns a list of all available camera devices that can be connected to.
  /// This includes USB-connected cameras and network cameras.
  Future<List<CameraDevice>> getAvailableDevices();
  
  /// Connect to a camera device.
  /// 
  /// Establishes a connection to the specified camera device.
  /// 
  /// [deviceId] - The unique identifier of the device to connect to.
  /// If empty, connects to the first available device.
  Future<void> connect(String deviceId);
  
  /// Disconnect from the current camera.
  /// 
  /// Gracefully terminates the connection to the camera and cleans up resources.
  Future<void> disconnect();
  
  /// Capture an image from the camera.
  /// 
  /// Triggers the camera's shutter and captures a high-resolution image.
  /// 
  /// Returns a map containing the captured image data and metadata.
  Future<Map<String, dynamic>> capture();
  
  /// Get a camera setting value.
  /// 
  /// Retrieves the current value of a specific camera setting.
  /// 
  /// [propertyCode] - The PTP property code for the setting to retrieve.
  /// 
  /// Returns the current value of the setting.
  Future<dynamic> getSetting(int propertyCode);
  
  /// Set a camera setting value.
  /// 
  /// Updates the value of a specific camera setting.
  /// 
  /// [propertyCode] - The PTP property code for the setting to update.
  /// [value] - The new value for the setting.
  Future<void> setSetting(int propertyCode, dynamic value);
  
  /// Invoke a method on the native platform.
  /// 
  /// This method provides a generic way to invoke native platform methods.
  /// It's used by the LiveViewStream to communicate with the native layer.
  /// 
  /// [method] - The name of the method to invoke.
  /// [arguments] - The arguments to pass to the method.
  /// 
  /// Returns the result of the method invocation.
  Future<dynamic> invokeMethod(String method, [Map<String, dynamic>? arguments]);
  
  /// Dispose of the bridge instance.
  /// 
  /// Cleans up all resources associated with this bridge instance.
  Future<void> dispose();
}
