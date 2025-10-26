import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_marker_popup/flutter_map_marker_popup.dart';
import 'package:ona/loginlogic.dart';

class ManholeMapPage1 extends StatefulWidget {
  const ManholeMapPage1({super.key});

  @override
  _ManholeMapPageState createState() => _ManholeMapPageState();
}

class _ManholeMapPageState extends State<ManholeMapPage1> {
  final MapController _mapController = MapController();
  final PopupController _popupController = PopupController();
  List<Marker> markers = [];
  bool isLoading = true;
  String errorMessage = "";
  String username = "null";

  @override
  void initState() {
    super.initState();
    fetchData();
    getusern();
  }

  Future<void> getusern() async {
    final username1 = await getUsername();
    setState(() {
      username = username1!;
    });
  }

  Future<void> fetchData() async {
    const String url = "https://ona.univ-annaba.dz/manholes/";
    const String username = "ona_annaba@mail.com";
    const String password = "ona_12345";

    String basicAuth =
        'Basic ${base64Encode(utf8.encode('$username:$password'))}';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Authorization': basicAuth},
      );

      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);

        if (jsonData is List) {
          setState(() {
            markers =
                jsonData
                    .where(
                      (item) =>
                          item['position'] != null &&
                          item['position']['latitude'] != null &&
                          item['position']['longitude'] != null,
                    )
                    .map((item) {
                      LatLng point = LatLng(
                        double.parse(item['position']['latitude'].toString()),
                        double.parse(item['position']['longitude'].toString()),
                      );

                      return Marker(
                        point: point,
                        width: 50,
                        height: 50,
                        child: GestureDetector(
                          onTap: () {
                            _popupController.showPopupsOnlyFor([
                              markers.firstWhere((m) => m.point == point),
                            ]);
                          },
                          child: const Icon(
                            Icons.place,
                            color: Colors.red,
                            size: 25,
                          ),
                        ),
                      );
                    })
                    .toList();
            isLoading = false;
          });
        } else {
          setState(() {
            errorMessage = "Unexpected JSON format.";
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = "Error: Status Code ${response.statusCode}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error:   ";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    LatLng defaultCenter =
        markers.isNotEmpty
            ? markers.first.point
            : const LatLng(36.7528, 3.0422);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_active_outlined),
          ),
        ],
        backgroundColor: const Color(0xFFF4F8FB),
        title: RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style,
            children: <TextSpan>[
              const TextSpan(
                text: "Good Morning,\n",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Inter",
                  color: Color.fromARGB(255, 86, 86, 86),
                ),
              ),
              TextSpan(
                text: username,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  fontFamily: "Inter",
                  color: Color.fromARGB(255, 0, 0, 0),
                ),
              ),
            ],
          ),
          textAlign: TextAlign.left,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 8.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
            side: const BorderSide(color: Colors.black, width: 1.0),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child:
                isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : errorMessage.isNotEmpty
                    ? Center(
                      child: Text(
                        errorMessage,
                        style: const TextStyle(color: Colors.red, fontSize: 18),
                      ),
                    )
                    : FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: defaultCenter,
                        initialZoom: 14.0,
                        minZoom: 10.0,
                        maxZoom: 18.0,
                        interactiveFlags:
                            InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                          subdomains: ['a', 'b', 'c'],
                        ),
                        MarkerLayer(markers: markers),
                        PopupMarkerLayer(
                          options: PopupMarkerLayerOptions(
                            popupController: _popupController,
                            markers: markers,
                            popupDisplayOptions: PopupDisplayOptions(
                              builder: (context, marker) {
                                return Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 6,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    "Welcome to Manhole World!",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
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
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "zoomIn",
            onPressed: () {
              _mapController.move(
                _mapController.center,
                _mapController.zoom + 1,
              );
            },
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "zoomOut",
            onPressed: () {
              _mapController.move(
                _mapController.center,
                _mapController.zoom - 1,
              );
            },
            child: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }
}
