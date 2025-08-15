import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:ptp_camera_plugin/ptp_camera_plugin.dart';

void main() {
  runApp(const PTPCameraDemoApp());
}

class PTPCameraDemoApp extends StatelessWidget {
  const PTPCameraDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PTP Camera Demo - Full Features',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const PTPCameraDemoScreen(),
    );
  }
}

class PTPCameraDemoScreen extends StatefulWidget {
  const PTPCameraDemoScreen({super.key});

  @override
  State<PTPCameraDemoScreen> createState() => _PTPCameraDemoScreenState();
}

class _PTPCameraDemoScreenState extends State<PTPCameraDemoScreen> {
  final List<String> _logMessages = [];
  bool _isLoading = false;
  String _statusMessage = 'Initializing...';
  
  // Camera state
  bool _isConnected = false;
  bool _isLiveViewActive = false;
  List<Map<String, dynamic>> _availableDevices = [];
  Map<String, dynamic>? _currentSession;
  
  // Live view and captured images
  List<Uint8List> _liveViewFrames = [];
  List<Uint8List> _capturedImages = [];
  bool _isCapturing = false;
  
  @override
  void initState() {
    super.initState();
    _addLogMessage('PTP Camera Demo App initialized');
    _initializePlugin();
    _setupLiveViewListener();
  }

  /// Setup live view frame listener
  void _setupLiveViewListener() {
    // Listen for live view frames from native side
    PtpCameraPlugin.setLiveViewFrameCallback((frameData) {
      if (_isLiveViewActive) {
        setState(() {
          _liveViewFrames.add(frameData);
          if (_liveViewFrames.length > 10) {
            _liveViewFrames.removeAt(0); // Keep only last 10 frames
          }
        });
        _addLogMessage('Received live view frame: ${frameData.length} bytes');
      }
    });
  }

  /// Initialize the plugin
  Future<void> _initializePlugin() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Initializing plugin...';
    });

    try {
      await PtpCameraPlugin.initialize();
      _addLogMessage('Plugin initialized successfully');
      
      // Start device discovery
      await _discoverDevices();
      
    } catch (e) {
      _addLogMessage('Plugin initialization failed: $e', isError: true);
      setState(() {
        _statusMessage = 'Initialization failed';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Discover available devices
  Future<void> _discoverDevices() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Discovering devices...';
    });

    try {
      final devices = await PtpCameraPlugin.getAvailableDevices();
      setState(() {
        _availableDevices = devices;
        _statusMessage = 'Found ${devices.length} device(s)';
      });
      
      _addLogMessage('Device discovery completed - found ${devices.length} device(s)');
      
      if (devices.isNotEmpty) {
        _addLogMessage('Available device: ${devices.first['name']} (${devices.first['model']})');
      }
      
    } catch (e) {
      _addLogMessage('Device discovery failed: $e', isError: true);
      setState(() {
        _statusMessage = 'Device discovery failed';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Connect to camera
  Future<void> _connectToCamera() async {
    if (_availableDevices.isEmpty) {
      _addLogMessage('No devices available for connection', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Connecting to camera...';
    });

    try {
      final device = _availableDevices.first;
      _addLogMessage('Connecting to device: ${device['name']}');
      
      final session = await PtpCameraPlugin.connectToDevice(device['id']);
      setState(() {
        _currentSession = session;
        _isConnected = true;
        _statusMessage = 'Connected to ${device['name']}';
      });
      
      _addLogMessage('Successfully connected to camera: ${session['id']}');
      
    } catch (e) {
      _addLogMessage('Connection failed: $e', isError: true);
      setState(() {
        _statusMessage = 'Connection failed';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Start live view
  Future<void> _startLiveView() async {
    if (!_isConnected) {
      _addLogMessage('Not connected to camera', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Starting live view...';
    });

    try {
      // Check live view status first
      final isLiveViewEnabled = await PtpCameraPlugin.checkLiveViewStatus();
      _addLogMessage('Live View Status: ${isLiveViewEnabled ? "Enabled" : "Disabled"}');
      
      if (!isLiveViewEnabled) {
        _addLogMessage('Live View is not available on this camera', isError: true);
        setState(() {
          _statusMessage = 'Live View not available';
        });
        return;
      }
      
      // Start live view stream
      final isStarted = await PtpCameraPlugin.startLiveView();
      
      if (isStarted) {
        setState(() {
          _isLiveViewActive = true;
          _statusMessage = 'Live View Active';
        });
        _addLogMessage('Live View started successfully');
        
        // Start receiving live view frames
        _startLiveViewFrameReceiver();
      } else {
        _addLogMessage('Failed to start live view', isError: true);
        setState(() {
          _statusMessage = 'Live View start failed';
        });
      }
      
    } catch (e) {
      _addLogMessage('Live View error: $e', isError: true);
      setState(() {
        _statusMessage = 'Live View error';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Start receiving live view frames
  void _startLiveViewFrameReceiver() {
    // In a real implementation, this would listen to the live view stream
    // For now, we'll simulate frame reception
    _addLogMessage('Live View frame receiver started');
    
    // Simulate receiving frames every 100ms
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_isLiveViewActive) {
        _simulateLiveViewFrame();
        _startLiveViewFrameReceiver(); // Continue receiving
      }
    });
  }

  /// Simulate live view frame (replace with real frame data)
  void _simulateLiveViewFrame() {
    // Create a simple test image (in real implementation, this would be actual camera data)
    final testFrame = _createTestImage(320, 240);
    
    setState(() {
      _liveViewFrames.add(testFrame);
      if (_liveViewFrames.length > 10) {
        _liveViewFrames.removeAt(0); // Keep only last 10 frames
      }
    });
  }

  /// Create a test image (replace with real camera data)
  Uint8List _createTestImage(int width, int height) {
    // Create a proper JPEG test image for demonstration
    // In real implementation, this would be actual JPEG data from camera
    final bytes = <int>[];
    
    // Proper JPEG header
    bytes.addAll([
      0xFF, 0xD8, // SOI
      0xFF, 0xE0, // APP0
      0x00, 0x10, // Length
      0x4A, 0x46, 0x49, 0x46, 0x00, // "JFIF\0"
      0x01, 0x01, // Version 1.1
      0x00, // Units: none
      0x00, 0x01, // Density: 1x1
      0x00, 0x01,
      0x00, 0x00, // No thumbnail
    ]);
    
    // DQT (Define Quantization Table)
    bytes.addAll([
      0xFF, 0xDB, // DQT
      0x00, 0x43, // Length
      0x00, // Table ID
    ]);
    
    // Standard quantization table (simplified)
    for (int i = 0; i < 64; i++) {
      bytes.add(16); // Simple quantization values
    }
    
    // SOF (Start of Frame)
    bytes.addAll([
      0xFF, 0xC0, // SOF0
      0x00, 0x11, // Length
      0x08, // Precision
      0x00, 0x01, // Height (1 pixel)
      0x00, 0x01, // Width (1 pixel)
      0x01, // Components
      0x01, 0x11, 0x00, // Component info
    ]);
    
    // DHT (Define Huffman Table)
    bytes.addAll([
      0xFF, 0xC4, // DHT
      0x00, 0x0B, // Length
      0x00, // Table ID
    ]);
    
    // Simple Huffman table
    for (int i = 0; i < 8; i++) {
      bytes.add(0x01); // Simple Huffman codes
    }
    
    // SOS (Start of Scan)
    bytes.addAll([
      0xFF, 0xDA, // SOS
      0x00, 0x08, // Length
      0x01, // Components
      0x01, 0x00, // Component info
      0x00, 0x3F, 0x00, // Scan info
    ]);
    
    // Minimal image data (1x1 pixel)
    bytes.addAll([
      0x00, // DC coefficient
      0x3F, // End of block
    ]);
    
    // EOI (End of Image)
    bytes.addAll([0xFF, 0xD9]);
    
    return Uint8List.fromList(bytes);
  }

  /// Capture image
  Future<void> _captureImage() async {
    if (!_isConnected) {
      _addLogMessage('Not connected to camera', isError: true);
      return;
    }

    if (_isCapturing) {
      _addLogMessage('Already capturing, please wait...', isError: true);
      return;
    }

    setState(() {
      _isCapturing = true;
      _statusMessage = 'Capturing image...';
    });

    try {
      _addLogMessage('Starting image capture...');
      
      final isSuccessful = await PtpCameraPlugin.captureImage();
      
      if (isSuccessful) {
        _addLogMessage('Image captured successfully');
        
        // Simulate receiving captured image data
        final capturedImage = _createTestImage(1920, 1080); // Higher resolution for captured image
        
        setState(() {
          _capturedImages.add(capturedImage);
          _statusMessage = 'Image captured (${_capturedImages.length} total)';
        });
        
        _addLogMessage('Captured image added to gallery');
      } else {
        _addLogMessage('Image capture failed', isError: true);
        setState(() {
          _statusMessage = 'Capture failed';
        });
      }
      
    } catch (e) {
      _addLogMessage('Capture error: $e', isError: true);
      setState(() {
        _statusMessage = 'Capture error';
      });
    } finally {
      setState(() {
        _isCapturing = false;
      });
    }
  }

  /// Stop live view
  Future<void> _stopLiveView() async {
    setState(() {
      _isLiveViewActive = false;
      _statusMessage = 'Live View Stopped';
    });
    
    _addLogMessage('Live View stopped');
  }

  /// Disconnect from camera
  Future<void> _disconnectFromCamera() async {
    if (!_isConnected) {
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Disconnecting...';
    });

    try {
      // Stop live view if active
      if (_isLiveViewActive) {
        await _stopLiveView();
      }
      
      // Disconnect
      await PtpCameraPlugin.disconnectFromDevice(_currentSession?['id'] ?? '');
      
      setState(() {
        _isConnected = false;
        _currentSession = null;
        _statusMessage = 'Disconnected';
      });
      
      _addLogMessage('Successfully disconnected from camera');
      
    } catch (e) {
      _addLogMessage('Disconnection error: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Clear log messages
  void _clearLog() {
    setState(() {
      _logMessages.clear();
    });
  }

  /// Add log message
  void _addLogMessage(String message, {bool isError = false}) {
    final timestamp = DateTime.now().toString().substring(11, 19);
    final logMessage = '[$timestamp] ${isError ? 'ERROR: ' : ''}$message';
    
    setState(() {
      _logMessages.add(logMessage);
      if (_logMessages.length > 100) {
        _logMessages.removeAt(0);
      }
    });
    
    print(logMessage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PTP Camera Demo - Full Features'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _discoverDevices,
            tooltip: 'Refresh Devices',
          ),
        ],
      ),
      body: Column(
        children: [
          // Status bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _statusMessage,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(),
                  ),
              ],
            ),
          ),
          
          // Main content
          Expanded(
            child: Row(
              children: [
                // Left panel - Controls and Live View
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      // Control panel
                      Container(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Camera Controls',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            
                            // Connection controls
                            if (!_isConnected) ...[
                              ElevatedButton(
                                onPressed: _isLoading || _availableDevices.isEmpty ? null : _connectToCamera,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text('Connect to Camera'),
                              ),
                            ] else ...[
                              // Live view controls
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _isLoading || _isLiveViewActive ? null : _startLiveView,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                      ),
                                      child: const Text('Start Live View'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _isLoading || !_isLiveViewActive ? null : _stopLiveView,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.orange,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                      ),
                                      child: const Text('Stop Live View'),
                                    ),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 8),
                              
                              // Capture button
                              ElevatedButton(
                                onPressed: _isLoading || _isCapturing ? null : _captureImage,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: Text(_isCapturing ? 'Capturing...' : 'Capture Image'),
                              ),
                              
                              const SizedBox(height: 8),
                              
                              // Disconnect button
                              ElevatedButton(
                                onPressed: _isLoading ? null : _disconnectFromCamera,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text('Disconnect'),
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      // Live View display
                      if (_isLiveViewActive) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Live View',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                height: 240,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: _liveViewFrames.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.memory(
                                          _liveViewFrames.last,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey[300],
                                              child: const Center(
                                                child: Text('Live View Frame'),
                                              ),
                                            );
                                          },
                                        ),
                                      )
                                    : Container(
                                        color: Colors.grey[300],
                                        child: const Center(
                                          child: Text('Waiting for live view...'),
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 8),
                              Text('Frames received: ${_liveViewFrames.length}'),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Right panel - Captured Images and Log
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      // Captured Images
                      if (_capturedImages.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Captured Images (${_capturedImages.length})',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 200,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _capturedImages.length,
                                  itemBuilder: (context, index) {
                                    return Container(
                                      width: 150,
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.memory(
                                          _capturedImages[index],
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey[300],
                                              child: const Center(
                                                child: Text('Captured Image'),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      
                      // Log messages
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    topRight: Radius.circular(4),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Log Messages',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    Row(
                                      children: [
                                        Text('${_logMessages.length} messages'),
                                        const SizedBox(width: 8),
                                        OutlinedButton(
                                          onPressed: _clearLog,
                                          child: const Text('Clear'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: _logMessages.length,
                                  itemBuilder: (context, index) {
                                    final message = _logMessages[_logMessages.length - 1 - index];
                                    final isError = message.contains('ERROR:');
                                    
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
