# CameraLink-Core API

## 🎯 **Übersicht**

CameraLink-Core ist die neue, abstrakte API für das PTP Camera Plugin, die die Komplexität des PTP-Protokolls vollständig vor Flutter-Entwicklern verbirgt. Diese API bietet eine einfache, intuitive und ausdrucksstarke Schnittstelle für die professionelle Kamerasteuerung.

## 🚀 **Schnellstart**

### Installation

```yaml
dependencies:
  ptp_camera_plugin: ^2.0.0
```

### Grundlegende Verwendung

```dart
import 'package:ptp_camera_plugin/camera_link_core.dart';

void main() async {
  // Kamera-Instanz erstellen
  final camera = CameraLinkCore();
  
  // Verfügbare Kameras abrufen
  final devices = await camera.getAvailableDevices();
  
  // Mit der ersten verfügbaren Kamera verbinden
  await camera.connect(devices.first);
  
  // Live-View-Stream starten
  final liveView = camera.getLiveViewStream();
  liveView.frameStream.listen((frame) {
    // Frame verarbeiten (z.B. in UI anzeigen)
    print('Received frame: ${frame.width}x${frame.height}');
  });
  
  // Bild aufnehmen
  final image = await camera.capture();
  print('Captured image: ${image.filePath}');
}
```

## 📚 **API-Referenz**

### CameraLinkCore

Die Hauptklasse für die Kamerasteuerung.

#### Konstruktor

```dart
final camera = CameraLinkCore();
```

#### Eigenschaften

- `currentState` - Aktueller Kamerazustand
- `isConnected` - Ob die Kamera verbunden ist
- `isLiveViewActive` - Ob Live-View aktiv ist
- `stateStream` - Stream für Zustandsänderungen
- `errorStream` - Stream für Fehlerereignisse

#### Methoden

##### getAvailableDevices()

Gibt eine Liste aller verfügbaren Kameras zurück.

```dart
Future<List<CameraDevice>> getAvailableDevices()
```

**Beispiel:**
```dart
final devices = await camera.getAvailableDevices();
for (final device in devices) {
  print('Found camera: ${device.displayName}');
}
```

##### connect([CameraDevice? device])

Verbindet mit einer Kamera.

```dart
Future<void> connect([CameraDevice? device])
```

**Parameter:**
- `device` - Die zu verbindende Kamera (optional, verwendet erste verfügbare)

**Beispiel:**
```dart
// Mit spezifischer Kamera verbinden
await camera.connect(selectedDevice);

// Mit erster verfügbarer Kamera verbinden
await camera.connect();
```

##### disconnect()

Trennt die Verbindung zur Kamera.

```dart
Future<void> disconnect()
```

**Beispiel:**
```dart
await camera.disconnect();
```

##### getLiveViewStream()

Gibt einen Live-View-Stream zurück.

```dart
LiveViewStream getLiveViewStream()
```

**Beispiel:**
```dart
final liveView = camera.getLiveViewStream();

// Stream starten
await liveView.start();

// Frames empfangen
liveView.frameStream.listen((frame) {
  // Frame verarbeiten
  displayFrame(frame.data);
});

// Stream stoppen
await liveView.stop();
```

##### capture()

Nimmt ein Bild auf.

```dart
Future<CapturedImage> capture()
```

**Beispiel:**
```dart
final image = await camera.capture();
print('Image captured: ${image.filePath}');
print('Image size: ${image.width}x${image.height}');
```

##### getSetting(propertyCode)

Gibt einen Kamerawert zurück.

```dart
Future<dynamic> getSetting(int propertyCode)
```

**Parameter:**
- `propertyCode` - PTP-Property-Code (z.B. 0x5001 für ISO)

**Beispiel:**
```dart
final iso = await camera.getSetting(0x5001);
print('Current ISO: $iso');
```

##### setSetting(propertyCode, value)

Setzt einen Kamerawert.

```dart
Future<void> setSetting(int propertyCode, dynamic value)
```

**Parameter:**
- `propertyCode` - PTP-Property-Code
- `value` - Neuer Wert

**Beispiel:**
```dart
await camera.setSetting(0x5001, 400); // ISO auf 400 setzen
```

##### dispose()

Bereinigt alle Ressourcen.

```dart
Future<void> dispose()
```

**Beispiel:**
```dart
await camera.dispose();
```

## 📱 **Vollständiges Beispiel**

```dart
import 'package:flutter/material.dart';
import 'package:ptp_camera_plugin/camera_link_core.dart';

class CameraApp extends StatefulWidget {
  @override
  _CameraAppState createState() => _CameraAppState();
}

class _CameraAppState extends State<CameraApp> {
  late CameraLinkCore _camera;
  CameraState _currentState = CameraState.disconnected;
  List<CameraDevice> _devices = [];
  LiveViewStream? _liveView;
  Uint8List? _currentFrame;

  @override
  void initState() {
    super.initState();
    _camera = CameraLinkCore();
    _setupCamera();
  }

  Future<void> _setupCamera() async {
    // Zustandsänderungen überwachen
    _camera.stateStream.listen((state) {
      setState(() {
        _currentState = state;
      });
    });

    // Fehler überwachen
    _camera.errorStream.listen((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera error: ${error.message}')),
      );
    });

    // Verfügbare Kameras laden
    await _loadDevices();
  }

  Future<void> _loadDevices() async {
    try {
      final devices = await _camera.getAvailableDevices();
      setState(() {
        _devices = devices;
      });
    } catch (e) {
      print('Error loading devices: $e');
    }
  }

  Future<void> _connectToCamera() async {
    if (_devices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No cameras available')),
      );
      return;
    }

    try {
      await _camera.connect(_devices.first);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection failed: $e')),
      );
    }
  }

  Future<void> _startLiveView() async {
    if (!_camera.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera not connected')),
      );
      return;
    }

    try {
      _liveView = _camera.getLiveViewStream();
      
      // Live-View-Status überwachen
      _liveView!.stateStream.listen((state) {
        print('Live view state: $state');
      });

      // Frames empfangen
      _liveView!.frameStream.listen((frame) {
        setState(() {
          _currentFrame = frame.data;
        });
      });

      await _liveView!.start();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Live view failed: $e')),
      );
    }
  }

  Future<void> _stopLiveView() async {
    try {
      await _liveView?.stop();
      _liveView = null;
    } catch (e) {
      print('Error stopping live view: $e');
    }
  }

  Future<void> _captureImage() async {
    if (!_camera.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera not connected')),
      );
      return;
    }

    try {
      final image = await _camera.capture();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image captured: ${image.filePath}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Capture failed: $e')),
      );
    }
  }

  Future<void> _disconnect() async {
    await _stopLiveView();
    await _camera.disconnect();
  }

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('CameraLink-Core Demo'),
      ),
      body: Column(
        children: [
          // Status-Anzeige
          Container(
            padding: EdgeInsets.all(16),
            child: Text(
              'Status: ${_currentState.description}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          // Live-View-Anzeige
          if (_currentFrame != null)
            Expanded(
              child: Container(
                margin: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                ),
                child: Image.memory(
                  _currentFrame!,
                  fit: BoxFit.contain,
                ),
              ),
            ),

          // Steuerung
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Geräteliste
                if (_devices.isNotEmpty) ...[
                  Text('Available devices:'),
                  ...(_devices.map((device) => 
                    ListTile(
                      title: Text(device.displayName),
                      subtitle: Text(device.description),
                      trailing: device.isConnected 
                        ? Icon(Icons.check_circle, color: Colors.green)
                        : Icon(Icons.radio_button_unchecked),
                    )
                  )),
                  SizedBox(height: 16),
                ],

                // Aktions-Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: _camera.isConnected ? null : _connectToCamera,
                      child: Text('Connect'),
                    ),
                    ElevatedButton(
                      onPressed: _camera.isConnected ? _disconnect : null,
                      child: Text('Disconnect'),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: _camera.isConnected && !_camera.isLiveViewActive 
                        ? _startLiveView 
                        : null,
                      child: Text('Start Live View'),
                    ),
                    ElevatedButton(
                      onPressed: _camera.isLiveViewActive ? _stopLiveView : null,
                      child: Text('Stop Live View'),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _camera.isConnected ? _captureImage : null,
                  child: Text('Capture Image'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

## 🔧 **Erweiterte Verwendung**

### Zustandsüberwachung

```dart
// Zustandsänderungen überwachen
camera.stateStream.listen((state) {
  switch (state) {
    case CameraState.connecting:
      showLoadingIndicator();
      break;
    case CameraState.connected:
      hideLoadingIndicator();
      enableCameraControls();
      break;
    case CameraState.error:
      showErrorMessage();
      break;
    default:
      break;
  }
});
```

### Fehlerbehandlung

```dart
// Fehler überwachen
camera.errorStream.listen((error) {
  if (error.isRecoverable) {
    // Automatische Wiederherstellung versuchen
    _attemptRecovery();
  } else if (error.requiresUserIntervention) {
    // Benutzer um Hilfe bitten
    showUserInterventionDialog(error);
  } else {
    // Fehler protokollieren
    logError(error);
  }
});
```

### Live-View mit Frame-Rate-Monitoring

```dart
final liveView = camera.getLiveViewStream();

// Live-View-Status überwachen
liveView.stateStream.listen((state) {
  print('Live view state: $state');
});

// Frames mit Performance-Monitoring
liveView.frameStream.listen((frame) {
  // Frame verarbeiten
  processFrame(frame);
  
  // Performance überwachen
  if (liveView.currentFrameRate < 25) {
    print('Warning: Low frame rate: ${liveView.currentFrameRate} FPS');
  }
});

await liveView.start();
```

### Kameraeinstellungen

```dart
// ISO-Einstellung
await camera.setSetting(0x5001, 400);

// Blende einstellen
await camera.setSetting(0x5002, 2.8);

// Verschlusszeit einstellen
await camera.setSetting(0x5003, 1.0/60.0);

// Aktuelle Einstellungen abrufen
final iso = await camera.getSetting(0x5001);
final aperture = await camera.getSetting(0x5002);
final shutterSpeed = await camera.getSetting(0x5003);

print('ISO: $iso, Aperture: $aperture, Shutter: $shutterSpeed');
```

## 🚨 **Fehlerbehandlung**

### Häufige Fehler und Lösungen

#### Verbindungsfehler

```dart
try {
  await camera.connect();
} on CameraException catch (e) {
  if (e.category == CameraErrorCategory.connection) {
    // Verbindungsproblem - Kamera überprüfen
    print('Connection error: ${e.message}');
  } else if (e.category == CameraErrorCategory.permission) {
    // Berechtigungsproblem - App-Berechtigungen überprüfen
    print('Permission error: ${e.message}');
  }
}
```

#### Live-View-Fehler

```dart
try {
  final liveView = camera.getLiveViewStream();
  await liveView.start();
} on CameraException catch (e) {
  if (e.category == CameraErrorCategory.liveView) {
    // Live-View-Problem - Kamera-Einstellungen überprüfen
    print('Live view error: ${e.message}');
  }
}
```

#### Aufnahme-Fehler

```dart
try {
  final image = await camera.capture();
} on CameraException catch (e) {
  if (e.category == CameraErrorCategory.capture) {
    // Aufnahme-Problem - Speicherplatz oder Kamera-Einstellungen überprüfen
    print('Capture error: ${e.message}');
  }
}
```

## 📋 **Best Practices**

### 1. Ressourcenverwaltung

```dart
class CameraController {
  late CameraLinkCore _camera;
  
  Future<void> initialize() async {
    _camera = CameraLinkCore();
    // Setup...
  }
  
  Future<void> dispose() async {
    await _camera.dispose(); // Wichtig: Ressourcen freigeben
  }
}
```

### 2. Zustandsvalidierung

```dart
Future<void> captureImage() async {
  if (!_camera.isConnected) {
    throw CameraException.notConnected();
  }
  
  if (_camera.currentState.isTransitional) {
    throw CameraException.captureError('Camera is busy');
  }
  
  return await _camera.capture();
}
```

### 3. Error Recovery

```dart
Future<void> connectWithRetry() async {
  int retryCount = 0;
  const maxRetries = 3;
  
  while (retryCount < maxRetries) {
    try {
      await _camera.connect();
      return;
    } on CameraException catch (e) {
      if (e.isRecoverable) {
        retryCount++;
        await Future.delayed(Duration(seconds: retryCount));
      } else {
        rethrow;
      }
    }
  }
  
  throw CameraException.connectionError('Failed to connect after $maxRetries attempts');
}
```

### 4. Performance-Optimierung

```dart
// Live-View-Frames effizient verarbeiten
liveView.frameStream
  .throttle(Duration(milliseconds: 33)) // 30 FPS limit
  .listen((frame) {
    // Frame verarbeiten
    processFrame(frame);
  });
```

## 🔗 **Weitere Ressourcen**

- [Architektur-Dokumentation](docs/ARCHITECTURE_PHASE1.md)
- [API-Referenz](docs/API_REFERENCE.md)
- [Beispiele](example/)
- [Troubleshooting](docs/TROUBLESHOOTING.md)

---

**CameraLink-Core API v2.0.0 | Entwickelt für professionelle Kamerasteuerung**
