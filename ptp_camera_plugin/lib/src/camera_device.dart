/// Represents a camera device that can be connected to.
/// 
/// This class encapsulates information about a camera device, including
/// its identification, capabilities, and connection status.
class CameraDevice {
  /// Unique identifier for the camera device.
  final String id;
  
  /// Human-readable name of the camera device.
  final String name;
  
  /// Manufacturer of the camera (e.g., 'Sony', 'Canon', 'Nikon').
  final String manufacturer;
  
  /// Model of the camera (e.g., 'A7 III', 'EOS R5', 'Z6').
  final String model;
  
  /// Serial number of the camera, if available.
  final String? serialNumber;
  
  /// Firmware version of the camera, if available.
  final String? firmwareVersion;
  
  /// Whether the camera supports PTP protocol.
  final bool supportsPTP;
  
  /// PTP version supported by the camera (e.g., '2.0', '3.0').
  final String? ptpVersion;
  
  /// Whether the camera is currently connected.
  final bool isConnected;
  
  /// Whether the camera is currently available for connection.
  final bool isAvailable;
  
  /// Connection type (e.g., 'USB', 'WiFi', 'Bluetooth').
  final String connectionType;
  
  /// Additional device properties and capabilities.
  final Map<String, dynamic> properties;
  
  /// Timestamp when the device information was last updated.
  final DateTime lastUpdated;
  
  CameraDevice({
    required this.id,
    required this.name,
    required this.manufacturer,
    required this.model,
    this.serialNumber,
    this.firmwareVersion,
    this.supportsPTP = true,
    this.ptpVersion,
    this.isConnected = false,
    this.isAvailable = true,
    this.connectionType = 'USB',
    this.properties = const {},
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();
  
  /// Creates a CameraDevice from a map representation.
  /// 
  /// This factory method is used to deserialize camera device information
  /// from the native layer or other data sources.
  factory CameraDevice.fromMap(Map<String, dynamic> map) {
    return CameraDevice(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      manufacturer: map['manufacturer'] ?? '',
      model: map['model'] ?? '',
      serialNumber: map['serialNumber'],
      firmwareVersion: map['firmwareVersion'],
      supportsPTP: map['supportsPTP'] ?? true,
      ptpVersion: map['ptpVersion'],
      isConnected: map['isConnected'] ?? false,
      isAvailable: map['isAvailable'] ?? true,
      connectionType: map['connectionType'] ?? 'USB',
      properties: Map<String, dynamic>.from(map['properties'] ?? {}),
      lastUpdated: map['lastUpdated'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastUpdated'])
          : null,
    );
  }
  
  /// Creates a default camera device for testing purposes.
  factory CameraDevice.defaultDevice() {
    return CameraDevice(
      id: 'default_camera',
      name: 'Default Camera',
      manufacturer: 'Sony',
      model: 'A7 III',
      supportsPTP: true,
      ptpVersion: '2.0',
      connectionType: 'USB',
    );
  }
  
  /// Creates a mock Sony camera device for testing.
  factory CameraDevice.mockSony() {
    return CameraDevice(
      id: 'mock_sony_camera',
      name: 'Sony A7 III',
      manufacturer: 'Sony',
      model: 'A7 III',
      serialNumber: 'MOCK123456',
      firmwareVersion: '3.10',
      supportsPTP: true,
      ptpVersion: '2.0',
      connectionType: 'USB',
    );
  }
  
  /// Converts the camera device to a map representation.
  /// 
  /// This method is used to serialize camera device information
  /// for transmission to the native layer or other data sinks.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'manufacturer': manufacturer,
      'model': model,
      'serialNumber': serialNumber,
      'firmwareVersion': firmwareVersion,
      'supportsPTP': supportsPTP,
      'ptpVersion': ptpVersion,
      'isConnected': isConnected,
      'isAvailable': isAvailable,
      'connectionType': connectionType,
      'properties': properties,
      'lastUpdated': lastUpdated.millisecondsSinceEpoch,
    };
  }
  
  /// Creates a copy of this camera device with updated properties.
  /// 
  /// This method allows creating a new instance with modified properties
  /// while preserving the original object's immutability.
  CameraDevice copyWith({
    String? id,
    String? name,
    String? manufacturer,
    String? model,
    String? serialNumber,
    String? firmwareVersion,
    bool? supportsPTP,
    String? ptpVersion,
    bool? isConnected,
    bool? isAvailable,
    String? connectionType,
    Map<String, dynamic>? properties,
    DateTime? lastUpdated,
  }) {
    return CameraDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
      supportsPTP: supportsPTP ?? this.supportsPTP,
      ptpVersion: ptpVersion ?? this.ptpVersion,
      isConnected: isConnected ?? this.isConnected,
      isAvailable: isAvailable ?? this.isAvailable,
      connectionType: connectionType ?? this.connectionType,
      properties: properties ?? this.properties,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
  
  /// Whether this is a Sony camera.
  bool get isSony => manufacturer.toLowerCase() == 'sony';
  
  /// Whether this is a Canon camera.
  bool get isCanon => manufacturer.toLowerCase() == 'canon';
  
  /// Whether this is a Nikon camera.
  bool get isNikon => manufacturer.toLowerCase() == 'nikon';
  
  /// Whether this camera supports live view streaming.
  bool get supportsLiveView => properties['supportsLiveView'] ?? true;
  
  /// Whether this camera supports remote capture.
  bool get supportsRemoteCapture => properties['supportsRemoteCapture'] ?? true;
  
  /// Whether this camera supports settings control.
  bool get supportsSettingsControl => properties['supportsSettingsControl'] ?? true;
  
  /// The maximum resolution supported for live view.
  String? get maxLiveViewResolution => properties['maxLiveViewResolution'];
  
  /// The supported image formats.
  List<String> get supportedFormats {
    final formats = properties['supportedFormats'];
    if (formats is List) {
      return formats.cast<String>();
    }
    return ['JPEG', 'RAW'];
  }
  
  /// A human-readable description of the camera device.
  String get description {
    final buffer = StringBuffer();
    buffer.write('$manufacturer $model');
    
    if (serialNumber != null) {
      buffer.write(' (SN: $serialNumber)');
    }
    
    if (firmwareVersion != null) {
      buffer.write(' - FW: $firmwareVersion');
    }
    
    if (ptpVersion != null) {
      buffer.write(' - PTP: $ptpVersion');
    }
    
    return buffer.toString();
  }
  
  /// A short display name for the camera.
  String get displayName {
    return '$manufacturer $model';
  }
  
  /// Whether this device is suitable for connection.
  /// 
  /// Returns true if the device is available, supports PTP,
  /// and is not already connected.
  bool get canConnect => isAvailable && supportsPTP && !isConnected;
  
  /// Whether this device can be disconnected.
  /// 
  /// Returns true if the device is currently connected.
  bool get canDisconnect => isConnected;
  
  /// Compares this camera device with another for equality.
  /// 
  /// Two camera devices are considered equal if they have the same ID.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CameraDevice && other.id == id;
  }
  
  @override
  int get hashCode => id.hashCode;
  
  @override
  String toString() {
    return 'CameraDevice($description)';
  }
}
