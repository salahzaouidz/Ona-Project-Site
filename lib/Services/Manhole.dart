import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';

class ManholeMapPage extends StatefulWidget {
  const ManholeMapPage({Key? key}) : super(key: key);
  @override
  _ManholeMapPageState createState() => _ManholeMapPageState();
}

class _ManholeMapPageState extends State<ManholeMapPage> {
  final MapController _mapController = MapController();
  List<Map<String, dynamic>> _manholeData = [];
  List<Marker> _markers = [];
  bool _isLoading = true;
  String _errorMessage = "";
  final String _username = "ona_annaba@mail.com";
  final String _password = "ona_12345";
  String? _authToken;
  Map<String, dynamic>? _selectedManhole;
  LatLng? _tappedLocation;
  LatLng _initialCenter = LatLng(36.7528, 3.0422);
  double _zoom = 14.0;
  bool _isAddingManhole = false;
  bool _isDeletingManhole = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<String?> getAuthToken() async {
    if (_authToken != null) {
      return _authToken;
    }
    String basicAuth =
        'Basic ${base64Encode(utf8.encode('$_username:$_password'))}';
    return basicAuth;
  }

  Future<void> _fetchData() async {
    final authToken = await getAuthToken();
    if (authToken == null) return;

    const String url = "https://ona.univ-annaba.dz/manholes/";

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Authorization': authToken},
      );

      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);

        if (jsonData is List) {
          setState(() {
            _manholeData = jsonData.cast<Map<String, dynamic>>().toList();
            if (_manholeData.isNotEmpty &&
                _manholeData[0]['position'] != null &&
                _manholeData[0]['position']['latitude'] != null &&
                _manholeData[0]['position']['longitude'] != null) {
              _initialCenter = LatLng(
                double.parse(_manholeData[0]['position']['latitude'].toString()),
                double.parse(_manholeData[0]['position']['longitude'].toString()),
              );
            }
            _updateMarkers();
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = "Unexpected JSON format.";
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = "Error: Status Code ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Error: $e";
        _isLoading = false;
      });
    }
  }

  void _updateMarkers() {
    _markers = _manholeData
        .where((item) =>
            item['position'] != null &&
            item['position']['latitude'] != null &&
            item['position']['longitude'] != null)
        .map((item) {
      LatLng point = LatLng(
        double.parse(item['position']['latitude'].toString()),
        double.parse(item['position']['longitude'].toString()),
      );
      return Marker(
        point: point,
        width: 30,
        height: 30,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedManhole = item;
              _tappedLocation = point;
            });
          },
          child: const Icon(
            Icons.circle,
            color: Colors.black,
            size: 15,
          ),
        ),
      );
    }).toList();
    setState(() {});
  }

  Future<void> _addManhole(LatLng latLng) async {
    setState(() {
      _isAddingManhole = true;
    });
    final authToken = await getAuthToken();
    if (authToken == null) return;

    const String url = "https://ona.univ-annaba.dz/manholes/";
    final Map<String, dynamic> body = {
      "location": "ROAD",
      "car_access": "PL",
      "traffic_density": "NULL",
      "bavement_status": "BITUMEN",
      "terrain_nature": "FLAT",
      "debit": "DRY",
      "cover": {"accessibility": "A", "status": "GOOD", "level": 0.0},
      "position": {
        "latitude": "${latLng.latitude}",
        "longitude": "${latLng.longitude}"
      }
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Authorization': authToken, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 201) {
        _fetchData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Failed to add manhole: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add manhole: $e')),
      );
    } finally {
      setState(() {
        _isAddingManhole = false;
      });
    }
  }

  Future<void> _deleteManhole(String manholeId) async {
    setState(() {
      _isDeletingManhole = true;
    });
    final authToken = await getAuthToken();
    if (authToken == null) return;

    final String url = "https://ona.univ-annaba.dz/manholes/$manholeId";

    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: {'Authorization': authToken},
      );

      if (response.statusCode == 204) {
        _fetchData();
        setState(() {
          _selectedManhole = null;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Failed to delete manhole: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete manhole: $e')),
      );
    } finally {
      setState(() {
        _isDeletingManhole = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Manholes Map",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: 25,
          ),
        ),
      ),
      body: Stack(
        children: [
          if (!_isLoading && _errorMessage.isEmpty)
            SizedBox(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              child: Builder(
                builder: (context) {
                  return FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      crs: const Epsg3857(),
                      initialCenter: _initialCenter,
                      initialZoom: _zoom,
                      minZoom: 10.0,
                      maxZoom: 20.0,
                      interactiveFlags:
                          InteractiveFlag.all & ~InteractiveFlag.rotate,
                      onTap: (tapPosition, latLng) async {
                        setState(() {
                          _selectedManhole = null;
                        });
      
                        bool markerTapped = false;
                        for (final marker in _markers) {
                          if ((marker.point.latitude - latLng.latitude).abs() <
                                  0.00001 &&
                              (marker.point.longitude - latLng.longitude).abs() <
                                  0.00001) {
                            markerTapped = true;
                            break;
                          }
                        }
      
                        if (!markerTapped) {
                          _tappedLocation = latLng;
                          AwesomeDialog(
                            width: 350,
                            context: context,
                            dialogType: DialogType.question,
                            animType: AnimType.scale,
                            title: "Add Manhole?",
                            desc: "Do you want to add a manhole here?",
                            btnCancel: TextButton(
                              child: const Text(
                                "No",
                                style:
                                    TextStyle(color: Colors.black, fontSize: 18),
                              ),
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                            ),
                            btnOk: TextButton(
                              child: const Text(
                                "Yes",
                                style:
                                    TextStyle(color: Colors.black, fontSize: 18),
                              ),
                              onPressed: () {
                                _addManhole(latLng);
                                Navigator.of(context).pop();
                              },
                            ),
                          ).show();
                        }
                      },
                    ),
                    children: [
                      // Try multiple tile layers with fallbacks
                      TileLayer(
                        urlTemplate:
                            "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                        subdomains: const ['a', 'b', 'c'],
                        userAgentPackageName: 'com.example.manhole_app',
                        // Add additional headers for CORS support
                        additionalOptions: {
                          'accessToken': 'your-access-token',
                          'id': 'mapbox.streets',
                        },
                        // Enable CORS
                        tileProvider: NetworkTileProvider(),
                      ),
                      // Fallback MapBox tile layer (requires a MapBox token)
                      // Uncomment and replace YOUR_MAPBOX_ACCESS_TOKEN with your token if needed
                      /*
                      TileLayer(
                        urlTemplate: 'https://api.mapbox.com/styles/v1/mapbox/streets-v11/tiles/{z}/{x}/{y}?access_token=YOUR_MAPBOX_ACCESS_TOKEN',
                        additionalOptions: {
                          'accessToken': 'YOUR_MAPBOX_ACCESS_TOKEN',
                          'id': 'mapbox.streets',
                        },
                        tileProvider: NetworkTileProvider(),
                      ),
                      */
                      MarkerLayer(markers: _markers),
                    ],
                  );
                }
              ),
            ),
          if (_selectedManhole != null && _tappedLocation != null)
            Positioned(
              left: 20,
              bottom: 20,
              child: ManholePopup(
                manhole: _selectedManhole!,
                onDelete: () {
                  _deleteManhole(_selectedManhole!['id'].toString());
                },
                isDeleting: _isDeletingManhole,
              ),
            ),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            )
          else if (_errorMessage.isNotEmpty)
            Center(
              child: Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 18),
              ),
            ),
          // Add zoom controls
          Positioned(
            bottom: 20,
            right: 20,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: "zoomIn",
                  mini: true,
                  onPressed: () {
                    setState(() {
                      _zoom = (_zoom + 1).clamp(10.0, 20.0);
                      _mapController.move(
                          _mapController.center, _zoom);
                    });
                  },
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  heroTag: "zoomOut",
                  mini: true,
                  onPressed: () {
                    setState(() {
                      _zoom = (_zoom - 1).clamp(10.0, 20.0);
                      _mapController.move(
                          _mapController.center, _zoom);
                    });
                  },
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ManholePopup extends StatelessWidget {
  final Map<String, dynamic> manhole;
  final VoidCallback onDelete;
  final bool isDeleting;

  const ManholePopup(
      {Key? key,
      required this.manhole,
      required this.onDelete,
      this.isDeleting = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              "Manhole ID: ${manhole['id']}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8.0),
            Text("Location: ${manhole['location']}"),
            Text("Car Access: ${manhole['car_access'] ?? 'N/A'}"),
            const SizedBox(height: 12.0),
            Align(
              alignment: Alignment.centerRight,
              child: isDeleting
                  ? const CircularProgressIndicator(
                      color: Colors.blue,
                      strokeWidth: 3,
                    )
                  : ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent),
                      icon: const Icon(Icons.delete, color: Colors.white),
                      label: const Text("Delete",
                          style: TextStyle(color: Colors.white)),
                      onPressed: onDelete,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}