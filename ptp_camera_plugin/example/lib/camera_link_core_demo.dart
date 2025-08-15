import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:ptp_camera_plugin/camera_link_core.dart';
import 'package:ptp_camera_plugin/src/exceptions.dart';

/// Comprehensive demo app for CameraLink-Core API
/// 
/// This demo showcases all features of the new CameraLink-Core API:
/// - Device discovery and connection
/// - Live view streaming
/// - Image capture
/// - Camera settings control
/// - State management
/// - Error handling
class CameraLinkCoreDemo extends StatefulWidget {
  const CameraLinkCoreDemo({super.key});

  @override
  _CameraLinkCoreDemoState createState() => _CameraLinkCoreDemoState();
}

class _CameraLinkCoreDemoState extends State<CameraLinkCoreDemo> {
  late CameraLinkCore _camera;
  
  // State variables
  String _currentState = 'disconnected';
  List<dynamic> _devices = [];
  dynamic _selectedDevice;
  dynamic _liveView;
  Uint8List? _currentFrame;
  double _currentFrameRate = 0.0;
  
  // UI state
  bool _isLoading = false;
  String _statusMessage = 'Initializing...';
  final List<String> _logMessages = [];
  
  // Settings
  int _currentISO = 100;
  double _currentAperture = 2.8;
  String _currentShutterSpeed = '1/60';
  
  @override
  void initState() {
    super.initState();
    _camera = CameraLinkCore();
    _setupCamera();
  }
  
  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }
  
  /// Setup camera and event listeners
  Future<void> _setupCamera() async {
    try {
      // Listen to state changes
      _camera.stateStream.listen((state) {
        setState(() {
          _currentState = state.toString();
          _statusMessage = 'State: $state';
        });
        _addLogMessage('State changed: $state');
      });
      
      // Listen to errors
      _camera.errorStream.listen((error) {
        _addLogMessage('Error: ${error.message}', isError: true);
        _showErrorSnackBar(error);
      });
      
      // Load available devices
      await _loadDevices();
      
    } catch (e) {
      _addLogMessage('Setup error: $e', isError: true);
      _showErrorSnackBar(CameraException.fromError(e));
    }
  }
  
  /// Load available camera devices
  Future<void> _loadDevices() async {
    try {
      setState(() {
        _isLoading = true;
        _statusMessage = 'Discovering devices...';
      });
      
      final devices = await _camera.getAvailableDevices();
      
      setState(() {
        _devices = devices;
        _isLoading = false;
        _statusMessage = 'Found ${devices.length} device(s)';
      });
      
      _addLogMessage('Found ${devices.length} device(s)');
      
      if (devices.isNotEmpty) {
        _selectedDevice = devices.first;
        _addLogMessage('Selected device: ${_selectedDevice!.displayName}');
      }
      
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Device discovery failed';
      });
      _addLogMessage('Device discovery failed: $e', isError: true);
    }
  }
  
  /// Connect to selected camera
  Future<void> _connectToCamera() async {
    if (_selectedDevice == null) {
      _showErrorSnackBar(CameraException.connectionError('No device selected'));
      return;
    }
    
    try {
      setState(() {
        _isLoading = true;
        _statusMessage = 'Connecting...';
      });
      
      await _camera.connect(_selectedDevice);
      
      setState(() {
        _isLoading = false;
        _statusMessage = 'Connected to ${_selectedDevice!.displayName}';
      });
      
      _addLogMessage('Connected to ${_selectedDevice!.displayName}');
      
      // Load current camera settings
      await _loadCameraSettings();
      
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Connection failed';
      });
      _addLogMessage('Connection failed: $e', isError: true);
    }
  }
  
  /// Disconnect from camera
  Future<void> _disconnectFromCamera() async {
    try {
      setState(() {
        _isLoading = true;
        _statusMessage = 'Disconnecting...';
      });
      
      await _stopLiveView();
      await _camera.disconnect();
      
      setState(() {
        _isLoading = false;
        _statusMessage = 'Disconnected';
      });
      
      _addLogMessage('Disconnected from camera');
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _addLogMessage('Disconnect error: $e', isError: true);
    }
  }
  
  /// Start live view
  Future<void> _startLiveView() async {
    try {
      setState(() {
        _isLoading = true;
        _statusMessage = 'Starting live view...';
      });
      
      _liveView = _camera.getLiveViewStream();
      
      // Listen to live view state changes
      _liveView!.stateStream.listen((state) {
        _addLogMessage('Live view state: $state');
      });
      
      // Listen to frames
      _liveView!.frameStream.listen((frame) {
        setState(() {
          _currentFrame = frame.data;
          _currentFrameRate = _liveView!.currentFrameRate;
        });
      });
      
      await _liveView!.start();
      
      setState(() {
        _isLoading = false;
        _statusMessage = 'Live view active';
      });
      
      _addLogMessage('Live view started');
      
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Live view failed';
      });
      _addLogMessage('Live view failed: $e', isError: true);
    }
  }
  
  /// Stop live view
  Future<void> _stopLiveView() async {
    if (_liveView == null) return;
    
    try {
      setState(() {
        _isLoading = true;
        _statusMessage = 'Stopping live view...';
      });
      
      await _liveView!.stop();
      _liveView = null;
      
      setState(() {
        _isLoading = false;
        _currentFrame = null;
        _currentFrameRate = 0.0;
        _statusMessage = 'Live view stopped';
      });
      
      _addLogMessage('Live view stopped');
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _addLogMessage('Stop live view error: $e', isError: true);
    }
  }
  
  /// Capture image
  Future<void> _captureImage() async {
    try {
      setState(() {
        _isLoading = true;
        _statusMessage = 'Capturing...';
      });
      
      final image = await _camera.capture();
      
      setState(() {
        _isLoading = false;
        _statusMessage = 'Image captured';
      });
      
      _addLogMessage('Image captured successfully');
      _addLogMessage('Image size: ${image.width}x${image.height}');
      _addLogMessage('File size: ${(image.fileSize / 1024).toStringAsFixed(1)} KB');
      
      _showSuccessSnackBar('Image captured successfully!');
      
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Capture failed';
      });
      _addLogMessage('Capture failed: $e', isError: true);
    }
  }
  
  /// Load current camera settings
  Future<void> _loadCameraSettings() async {
    try {
      final iso = await _camera.getSetting(0x5001);
      final aperture = await _camera.getSetting(0x5002);
      final shutterSpeed = await _camera.getSetting(0x5003);
      
      setState(() {
        _currentISO = iso ?? 100;
        _currentAperture = (aperture ?? 280) / 100.0;
        _currentShutterSpeed = _formatShutterSpeed(shutterSpeed ?? 60);
      });
      
      _addLogMessage('Settings loaded: ISO $_currentISO, f/$_currentAperture, $_currentShutterSpeed');
      
    } catch (e) {
      _addLogMessage('Failed to load settings: $e', isError: true);
    }
  }
  
  /// Set ISO value
  Future<void> _setISO(int iso) async {
    try {
      await _camera.setSetting(0x5001, iso);
      setState(() {
        _currentISO = iso;
      });
      _addLogMessage('ISO set to $iso');
    } catch (e) {
      _addLogMessage('Failed to set ISO: $e', isError: true);
    }
  }
  
  /// Set aperture value
  Future<void> _setAperture(double aperture) async {
    try {
      final ptpValue = (aperture * 100).round();
      await _camera.setSetting(0x5002, ptpValue);
      setState(() {
        _currentAperture = aperture;
      });
      _addLogMessage('Aperture set to f/$aperture');
    } catch (e) {
      _addLogMessage('Failed to set aperture: $e', isError: true);
    }
  }
  
  /// Format shutter speed for display
  String _formatShutterSpeed(dynamic shutterSpeed) {
    if (shutterSpeed == null) return '1/60';
    
    if (shutterSpeed is int) {
      if (shutterSpeed >= 1) {
        return '1/$shutterSpeed';
      } else {
        return '${shutterSpeed}s';
      }
    }
    
    return '1/60';
  }
  
  /// Add log message
  void _addLogMessage(String message, {bool isError = false}) {
    final timestamp = DateTime.now().toString().substring(11, 19);
    final logMessage = '[$timestamp] ${isError ? 'ERROR: ' : ''}$message';
    
    setState(() {
      _logMessages.add(logMessage);
      if (_logMessages.length > 50) {
        _logMessages.removeAt(0);
      }
    });
  }
  
  /// Show error snackbar
  void _showErrorSnackBar(CameraException error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }
  
  /// Show success snackbar
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('CameraLink-Core Demo'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Status bar
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _statusMessage,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _currentState.contains('Error') ? Colors.red : Colors.black,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'State: ${_currentState}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                if (_currentFrameRate > 0)
                  Text(
                    'Frame Rate: ${_currentFrameRate.toStringAsFixed(1)} FPS',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
              ],
            ),
          ),
          
          // Main content
          Expanded(
            child: Row(
              children: [
                // Left panel - Controls
                Container(
                  width: 300,
                  padding: EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Device selection
                        _buildDeviceSection(),
                        SizedBox(height: 16),
                        
                        // Connection controls
                        _buildConnectionSection(),
                        SizedBox(height: 16),
                        
                        // Live view controls
                        _buildLiveViewSection(),
                        SizedBox(height: 16),
                        
                        // Capture controls
                        _buildCaptureSection(),
                        SizedBox(height: 16),
                        
                        // Camera settings
                        _buildSettingsSection(),
                        SizedBox(height: 16),
                        
                        // Log messages
                        _buildLogSection(),
                      ],
                    ),
                  ),
                ),
                
                // Right panel - Live view
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(16),
                    child: _buildLiveViewPanel(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  /// Build device selection section
  Widget _buildDeviceSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available Devices',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            if (_isLoading)
              Center(child: CircularProgressIndicator())
            else if (_devices.isEmpty)
              Text('No devices found', style: TextStyle(color: Colors.grey))
            else
              ...(_devices.map((device) => ListTile(
                title: Text(device.displayName),
                subtitle: Text(device.description),
                trailing: device.isConnected 
                  ? Icon(Icons.check_circle, color: Colors.green)
                  : Icon(Icons.radio_button_unchecked),
                selected: _selectedDevice?.id == device.id,
                onTap: () {
                  setState(() {
                    _selectedDevice = device;
                  });
                },
              ))),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: _isLoading ? null : _loadDevices,
              child: Text('Refresh Devices'),
            ),
          ],
        ),
      ),
    );
  }
  
  /// Build connection controls section
  Widget _buildConnectionSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connection',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading || _camera.isConnected || _selectedDevice == null
                      ? null 
                      : _connectToCamera,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: Text('Connect'),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading || !_camera.isConnected
                      ? null 
                      : _disconnectFromCamera,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: Text('Disconnect'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// Build live view controls section
  Widget _buildLiveViewSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Live View',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading || !_camera.isConnected || _camera.isLiveViewActive
                      ? null 
                      : _startLiveView,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                    child: Text('Start'),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading || !_camera.isLiveViewActive
                      ? null 
                      : _stopLiveView,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                    child: Text('Stop'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// Build capture controls section
  Widget _buildCaptureSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Capture',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading || !_camera.isConnected
                  ? null 
                  : _captureImage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Capture Image',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// Build camera settings section
  Widget _buildSettingsSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Camera Settings',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            
            // ISO control
            Text('ISO: $_currentISO'),
            Slider(
              value: _currentISO.toDouble(),
              min: 100,
              max: 6400,
              divisions: 12,
              onChanged: _camera.isConnected ? (value) {
                _setISO(value.round());
              } : null,
            ),
            
            SizedBox(height: 8),
            
            // Aperture control
            Text('Aperture: f/${_currentAperture.toStringAsFixed(1)}'),
            Slider(
              value: _currentAperture,
              min: 1.4,
              max: 22.0,
              divisions: 20,
              onChanged: _camera.isConnected ? (value) {
                _setAperture(value);
              } : null,
            ),
            
            SizedBox(height: 8),
            
            // Shutter speed display
            Text('Shutter Speed: $_currentShutterSpeed'),
          ],
        ),
      ),
    );
  }
  
  /// Build log section
  Widget _buildLogSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Log Messages',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _logMessages.clear();
                    });
                  },
                  child: Text('Clear'),
                ),
              ],
            ),
            SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: ListView.builder(
                  itemCount: _logMessages.length,
                  itemBuilder: (context, index) {
                    final message = _logMessages[_logMessages.length - 1 - index];
                    final isError = message.contains('ERROR:');
                    
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      child: Text(
                        message,
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                          color: isError ? Colors.red : Colors.black,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// Build live view panel
  Widget _buildLiveViewPanel() {
    return Card(
      child: Container(
        width: double.infinity,
        height: double.infinity,
        child: _currentFrame != null
          ? Image.memory(
              _currentFrame!,
              fit: BoxFit.contain,
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Live View',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start live view to see camera feed',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
      ),
    );
  }
}
