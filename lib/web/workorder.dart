import 'dart:convert';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_popup/flutter_map_marker_popup.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:ona/loginlogic.dart';
import 'package:ona/widgets/input.dart';

class Workorder extends StatefulWidget {
  const Workorder({super.key});

  @override
  State<Workorder> createState() => _WorkorderState();
}

class _WorkorderState extends State<Workorder> {
  final _formKey2 = GlobalKey<FormState>();
  final TextEditingController ordertext = TextEditingController();
  final TextEditingController manhole = TextEditingController();
  int? _selectedIdClaim;
  int? _selectedIdteam;
  int? _selectedIdEmployee;
  late Future<List<Map<String, dynamic>>> _claimsFuture;
  late Future<List<Map<String, dynamic>>> _teamsFuture;
  late Future<List<Map<String, dynamic>>> _employeeFuture;

  List<int> _integerList = [];
  final TextEditingController _manholeNumber = TextEditingController();

  final MapController _mapController = MapController();
  final PopupController _popupController = PopupController();
  List<Marker> markers = [];
  bool isLoading = true;
  String errorMessage = "";
  List<Map<String, dynamic>> _manholeData = [];

  // VARIABLES OF REPAIR AND PREVENTIONS LIST
  // ignore: non_constant_identifier_names
  List<dynamic> Preventions = [];
  // ignore: non_constant_identifier_names
  List<dynamic> Repair = [];
  bool reverseFilterPreventions = false;
  bool reverseFilterRepair = false;
  int? editingIndexRepair = null;
  int? deletedIndexRepair;
  int currentPageRepair = 0;
  // ignore: non_constant_identifier_names
  final int RepairPerPage = 10;
  int get totalPagesRepair => (Repair.length / RepairPerPage).ceil();

  List get paginatedReapir {
    int start = currentPageRepair * RepairPerPage;
    int end = start + RepairPerPage;
    return Repair.sublist(start, end > Repair.length ? Repair.length : end);
  }

  bool isLoadingRepair = false;

  int? editingIndexPrevention = null;
  int? deletedIndexPrevention;
  int currentPagePrevention = 0;
  final int PreventionPerPage = 10;
  int get totalPagesPrevention =>
      (Preventions.length / PreventionPerPage).ceil();

  bool isLoadingPrevention = false;
  List get paginatedPrevention {
    int start = currentPagePrevention * PreventionPerPage;
    int end = start + PreventionPerPage;
    return Preventions.sublist(
      start,
      end > Preventions.length ? Preventions.length : end,
    );
  }

  Future<void> fetchPrevention() async {
    setState(() {
      isLoadingPrevention = true;
    });

    final url = Uri.parse('https://ona.univ-annaba.dz/work_orders/');
    final token = await getToken();

    if (token == null || token.isEmpty) {
      _showErrorDialog('Authentication token is missing.');
      setState(() => isLoadingPrevention = false);
      return;
    }

    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        Preventions = jsonData['results'];
        List<dynamic> filteredResults2 =
            Preventions.where(
              (item) => item['source'] == 'Prevention',
            ).toList();
        setState(() {
          Preventions = filteredResults2;
          if (reverseFilterPreventions)
            Preventions = Preventions.reversed.toList();
          isLoadingPrevention = false;
        });
      } else {
        _showErrorDialog('Failed to fetch claims: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorDialog('Error fetching claims:   ');
    }
  }

  Future<void> _deletePrevention() async {
    if (deletedIndexPrevention == null) return;

    final prevId = Preventions[deletedIndexPrevention!]['id'];
    final url = Uri.parse('https://ona.univ-annaba.dz/work_orders/$prevId/');
    final token = await getToken();

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 204) {
        _showSuccessDialog('Prevention WorkOrder Deleted Successfully');
        //_clearForm();
        fetchPrevention();
      } else {
        _showErrorDialog('Failed to delete prevention');
      }
    } catch (e) {
      _showErrorDialog('Error delete prevention:   ');
    }
  }

  Future<void> fetchRepair() async {
    setState(() {
      isLoadingRepair = true;
    });

    final url = Uri.parse('https://ona.univ-annaba.dz/work_orders/');
    final token = await getToken();

    if (token == null || token.isEmpty) {
      _showErrorDialog('Authentication token is missing.');
      setState(() => isLoadingRepair = false);
      return;
    }

    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        Repair = jsonData['results'];
        List<dynamic> filteredResults =
            Repair.where((item) => item['source'] == 'Claim').toList();
        setState(() {
          Repair = filteredResults;
          if (reverseFilterRepair) Repair = Repair.reversed.toList();
          isLoadingRepair = false;
        });
      } else {
        _showErrorDialog('Failed to fetch claims: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorDialog('Error fetching claims:   ');
    }
  }

  Future<void> _deleteRepair() async {
    if (deletedIndexRepair == null) return;

    final repairId = Repair[deletedIndexRepair!]['id'];
    final url = Uri.parse('https://ona.univ-annaba.dz/work_orders/$repairId/');
    final token = await getToken();

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 204) {
        _showSuccessDialog('Repair Deleted Successfully');
        fetchRepair();
      } else {
        _showErrorDialog('Failed to delete Repair');
      }
    } catch (e) {
      _showErrorDialog('Error delete repair:   ');
    }
  }

  Future<List<Map<String, dynamic>>> fetchClaims() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('https://ona.univ-annaba.dz/claims/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final List<dynamic> results = jsonData['results'];
      return results.reversed.cast<Map<String, dynamic>>().toList();
    } else {
      throw Exception('Erreur de chargement des données');
    }
  }

  Future<List<Map<String, dynamic>>> fetchEmployee() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('https://ona.univ-annaba.dz/employees/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final List<dynamic> results = jsonData['results'];
      return results.cast<Map<String, dynamic>>().toList();
    } else {
      throw Exception('Erreur de chargement des données');
    }
  }

  Future<List<Map<String, dynamic>>> fetchTeams() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('https://ona.univ-annaba.dz/teams/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final List<dynamic> results = jsonData['results'];
      return results.cast<Map<String, dynamic>>().toList();
    } else {
      throw Exception('Erreur de chargement des données');
    }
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
            _manholeData =
                jsonData
                    .cast<Map<String, dynamic>>()
                    .toList(); // Mise à jour de _manholeData

            markers =
                _manholeData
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
                            Icons.circle,
                            color: Color.fromARGB(255, 0, 0, 0),
                            size: 15,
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

  Future<void> _addworkorder() async {
    if (!_formKey2.currentState!.validate()) return;
    if (_integerList.isEmpty) {
      _showErrorDialog('Please enter Manholes Numbers first');
      return;
    }

    final url = Uri.parse('https://ona.univ-annaba.dz/work_orders/');
    final token = await getToken();
    final jsonData = {
      "order": ordertext.text,
      "claim": _selectedIdClaim,
      "team": _selectedIdteam,
      "employees": [_selectedIdEmployee],
      "manholes": _integerList,
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(jsonData),
      );

      if (response.statusCode == 201) {
        _clearForm();
        AwesomeDialog(
          width:
              MediaQuery.of(context).size.width > 699
                  ? MediaQuery.of(context).size.width / 2
                  : MediaQuery.of(context).size.width,
          context: context,
          animType: AnimType.scale,
          dialogType: DialogType.success,
          borderSide: BorderSide(color: Colors.black, width: 1),
          buttonsTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          padding: EdgeInsets.all(5),
          body: Center(
            child: Text(
              'WorkOrder added sucessfully',
              style: TextStyle(
                color: Colors.black,
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          btnOkOnPress: () {},
        ).show();
        /*  _clearForm();
        fetchClaims(); */
      } else {
        _showErrorDialog('Failed to add WorkOrder');
      }
    } catch (e) {
      _showErrorDialog('Error adding WorkOrder:   ');
    }
  }

  Future<void> _updateRepair() async {
    if (editingIndexRepair == null || !_formKey2.currentState!.validate()) {
      return;
    }
    if (_integerList.isEmpty) {
      _showErrorDialog('Please enter Manholes Numbers first');
      return;
    }

    final repairId = Repair[editingIndexRepair!]['id'];
    final url = Uri.parse('https://ona.univ-annaba.dz/work_orders/$repairId/');
    final token = await getToken();
    final jsonData = {
      "order": ordertext.text,
      "claim": _selectedIdClaim,
      "team": _selectedIdteam,
      "employees": [_selectedIdEmployee],
      "manholes": _integerList,
    };

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(jsonData),
      );

      if (response.statusCode == 200) {
        _showSuccessDialog('Repair Updated Successfully');
        _clearForm();
        fetchClaims();
      } else {
        _showErrorDialog('Failed to update Repair');
      }
    } catch (e) {
      _showErrorDialog('Error updating Repair:   ');
    }
  }

  Future<void> _updatePrevention() async {
    if (editingIndexPrevention == null || !_formKey2.currentState!.validate()) {
      return;
    }
    if (_integerList.isEmpty) {
      _showErrorDialog('Please enter Manholes Numbers first');
      return;
    }

    final preventionId = Repair[editingIndexPrevention!]['id'];
    final url = Uri.parse(
      'https://ona.univ-annaba.dz/work_orders/$preventionId/',
    );
    final token = await getToken();
    final jsonData = {
      "order": ordertext.text,
      "claim": _selectedIdClaim,
      "team": _selectedIdteam,
      "employees": [_selectedIdEmployee],
      "manholes": _integerList,
    };

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(jsonData),
      );

      if (response.statusCode == 200) {
        _showSuccessDialog('PreventionOrder Updated Successfully');
        _clearForm();
        fetchClaims();
      } else {
        _showErrorDialog('Failed to update PreventionOrder');
      }
    } catch (e) {
      _showErrorDialog('Error updating PreventionOrder:   ');
    }
  }

  void _handleSubmittedList(List<int> list) {
    setState(() {
      _integerList = list; // Update the local list if needed.
    });
    print('Integer List: $list');
    // Your logic to process the list goes here.
  }

  void _showSuccessDialog(String message) {
    AwesomeDialog(
      width:
          MediaQuery.of(context).size.width > 699
              ? MediaQuery.of(context).size.width / 2
              : MediaQuery.of(context).size.width,
      context: context,
      animType: AnimType.scale,
      dialogType: DialogType.success,
      borderSide: BorderSide(color: Colors.black, width: 1),
      buttonsTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      padding: EdgeInsets.all(5),
      body: Center(
        child: Text(
          message,
          style: TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      btnOkOnPress: () {},
    ).show();
  }

  void _showErrorDialog(String message) {
    AwesomeDialog(
      width:
          MediaQuery.of(context).size.width > 699
              ? MediaQuery.of(context).size.width / 2
              : MediaQuery.of(context).size.width,
      context: context,
      animType: AnimType.scale,
      dialogType: DialogType.error,
      borderSide: BorderSide(color: Colors.black, width: 1),
      buttonsTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      padding: EdgeInsets.all(5),
      body: Center(
        child: Text(
          message,
          style: TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      btnOkOnPress: () {},
    ).show();
  }

  void _clearForm() {
    setState(() {
      ordertext.clear();
      _selectedIdClaim = null;
      _selectedIdEmployee = null;
      _selectedIdteam = null;
      _integerList = [];
    });
  }

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchRepair();
    fetchPrevention();
    _claimsFuture = fetchClaims();
    _teamsFuture = fetchTeams();
    _employeeFuture = fetchEmployee();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
      appBar: AppBar(
        title: const Text(
          "WorkOrder Section",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      ),
      body: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLargeScreen =
                constraints.maxWidth > 820; // Adjust breakpoint as needed

            return SizedBox(
              width:
                  isLargeScreen
                      ? MediaQuery.of(context).size.width * 0.9
                      : MediaQuery.of(context).size.width * 0.9,
              child: SingleChildScrollView(
                controller: _scrollController, // Attach the controller
                child: Column(
                  children: [
                    isLargeScreen
                        ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 1,
                              child: _buildFormContainer(context),
                            ),
                            Expanded(flex: 1, child: map(context)),
                          ],
                        )
                        : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _buildFormContainer(context),
                            map(context),
                          ],
                        ),

                    //second section
                    isLargeScreen
                        ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 1, child: _buildRepairList(context)),
                            Expanded(
                              flex: 1,
                              child: _buildPreventionList(context),
                            ),
                          ],
                        )
                        : Column(
                          children: [
                            _buildRepairList(context),
                            _buildPreventionList(context),
                          ],
                        ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFormContainer(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color.fromARGB(255, 255, 255, 255),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 12,
            spreadRadius: 5,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Form(
        key: _formKey2,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: const Text(
                    "Add WorkOrders",
                    style: TextStyle(
                      color: Colors.black,
                      // fontFamily: "Inter",
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Input(
              controller: ordertext,
              hintText: "Order Description",
              validator: (value) => value!.isEmpty ? '' : null,
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _manholeNumber,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Enter Mnahole Number then press enter',
                labelStyle: const TextStyle(
                  fontSize: 20,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  //fontFamily: "Inter",
                ),
                errorStyle: TextStyle(
                  height: 0,
                  fontFamily: "inter",
                  fontSize: 0,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(255, 126, 11, 3),
                ),

                contentPadding: const EdgeInsets.all(16),
                filled: true,
                fillColor: Colors.grey[200],
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.black, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Colors.blue, width: 2.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  gapPadding: 0,
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
              ),
              onSubmitted: (value) {
                final integer = int.tryParse(value);
                if (integer != null) {
                  setState(() {
                    _integerList.add(integer);
                    _manholeNumber.clear();
                    _handleSubmittedList(_integerList);
                  });
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Invalid integer input')),
                  );
                }
              },
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 8.0,
              children:
                  _integerList.map((integer) {
                    return Chip(
                      label: Text(integer.toString()),
                      onDeleted: () {
                        setState(() {
                          _integerList.remove(integer);
                          _handleSubmittedList(_integerList);
                        });
                      },
                    );
                  }).toList(),
            ),
            SizedBox(height: 10),
            Container(
              margin: EdgeInsets.only(right: 70),
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _claimsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return CircularProgressIndicator(color: Colors.blue);
                  } else if (snapshot.hasError) {
                    return Text('Erreur : ${snapshot.error}');
                  } else if (snapshot.hasData) {
                    return DropdownButtonFormField<int>(
                      value: _selectedIdClaim,
                      items:
                          snapshot.data!.map((item) {
                            return DropdownMenuItem<int>(
                              value: item['id'],
                              child: Text(
                                'Issuer: ${item['issuer']}, Desc: ${item['description']}',
                              ),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedIdClaim = value;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Choose a Claim',
                        border: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 3),
                        ),
                      ),

                      menuMaxHeight: 200,
                    );
                  } else {
                    return Text('There is no Claims..');
                  }
                },
              ),
            ),
            const SizedBox(height: 10),
            Container(
              margin: EdgeInsets.only(right: 70),
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _teamsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Text('Erreur : ${snapshot.error}');
                  } else if (snapshot.hasData) {
                    return DropdownButtonFormField<int>(
                      validator: (value) => value == null ? '' : null,
                      value: _selectedIdteam,
                      items:
                          snapshot.data!.map((item) {
                            return DropdownMenuItem<int>(
                              value: item['id'],
                              child: Text('Team Name: ${item['name']}'),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedIdteam = value; // must not be null
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Choose a Team',
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 10,
                          ),
                        ),
                        errorStyle: TextStyle(
                          height: 0,
                          fontFamily: "inter",
                          fontSize: 0,
                          fontWeight: FontWeight.bold,
                          color: const Color.fromARGB(255, 126, 11, 3),
                        ),

                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                      menuMaxHeight: 200,
                    );
                  } else {
                    return Text('There is no Teams..');
                  }
                },
              ),
            ),
            SizedBox(height: 10),
            Container(
              margin: EdgeInsets.only(right: 70),
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _employeeFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return CircularProgressIndicator(color: Colors.blue);
                  } else if (snapshot.hasError) {
                    return Text('Erreur : ${snapshot.error}');
                  } else if (snapshot.hasData) {
                    return DropdownButtonFormField<int>(
                      validator: (value) => value == null ? '' : null,
                      value: _selectedIdEmployee,
                      items:
                          snapshot.data!.map((item) {
                            return DropdownMenuItem<int>(
                              value: item['id'],
                              child: Text('UserName: ${item['username']}'),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedIdEmployee = value;
                        });
                      },
                      decoration: InputDecoration(
                        errorStyle: TextStyle(
                          height: 0,
                          fontFamily: "inter",
                          fontSize: 0,
                          fontWeight: FontWeight.bold,
                          color: const Color.fromARGB(255, 126, 11, 3),
                        ),

                        labelText: 'Choose a Employee',
                        border: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 3),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                      ),

                      menuMaxHeight: 200,
                    );
                  } else {
                    return Text('There is no Employees..');
                  }
                },
              ),
            ),
            SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                      horizontal: 30,
                    ),
                  ),
                  onPressed:
                      editingIndexPrevention != null
                          ? () async {
                            await _updatePrevention();
                            setState(() {
                              fetchPrevention();
                              editingIndexPrevention = null;
                            });
                          }
                          : editingIndexRepair != null
                          ? () async {
                            await _updateRepair();
                            setState(() {
                              fetchRepair();
                              editingIndexRepair = null;
                            });
                          }
                          : () async {
                            await _addworkorder();
                            setState(() {
                              fetchPrevention();
                              fetchRepair();
                            });
                          },

                  child: Text(
                    (editingIndexPrevention == null &&
                            editingIndexRepair == null)
                        ? 'Add WorkOrder'
                        : 'Update WorkOrder',
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                      horizontal: 30,
                    ),
                  ),
                  onPressed: () async {
                    _clearForm();
                    manhole.clear();
                    editingIndexPrevention = null;
                    editingIndexRepair = null;
                  },

                  child: Text(
                    'Clear Form',
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ),
              ],
            ),

            /* Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                      horizontal: 30,
                    ),
                  ),
                  onPressed: editingIndex == null ? _addClaim : _updateClaim,
                  child: Text(
                    editingIndex == null ? 'Add Claim' : 'Update',

                    style: const TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ),
                const SizedBox(width: 10),
                if (editingIndex != null)
                  ElevatedButton(
                    onPressed: _clearForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Colors.white, fontSize: 17),
                    ),
                  ),
              ],
            ), */
          ],
        ),
      ),
    );
  }

  Widget map(BuildContext context) {
    LatLng defaultCenter =
        markers.isNotEmpty
            ? markers.first.point
            : const LatLng(36.7528, 3.0422);

    return SizedBox(
      height: 500,
      child: Padding(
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
                        maxZoom: 20.0,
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
                                var item = _manholeData.firstWhere(
                                  (element) =>
                                      LatLng(
                                        double.parse(
                                          element['position']['latitude']
                                              .toString(),
                                        ),
                                        double.parse(
                                          element['position']['longitude']
                                              .toString(),
                                        ),
                                      ) ==
                                      marker.point,
                                );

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
                                  child: Text(
                                    "Manhole : ${item['id']}", // Utilisation de l'ID de la borne
                                    style: const TextStyle(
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
    );
  }

  Widget _buildRepairList(BuildContext context) {
    return Container(
      // color: Colors.blue,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: const Color.fromARGB(255, 210, 214, 216),
        border: Border.all(color: Colors.black, width: 3),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      margin: EdgeInsets.symmetric(horizontal: 40, vertical: 25),
      child: Column(
        children: [
          Text(
            "Repair Section List",
            style: TextStyle(
              color: Colors.black,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 50),
            ),
            onPressed: () {
              setState(() => reverseFilterRepair = !reverseFilterRepair);
              fetchRepair();
            },
            child: Text(
              reverseFilterRepair ? 'Remove Filter' : 'Reverse Order',
              style: const TextStyle(fontSize: 17, color: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 400, // Keep this to prevent infinite height issues
            child: ListView.builder(
              shrinkWrap: true, // Important: prevents layout overflow
              itemCount: paginatedReapir.length,
              itemBuilder: (context, index) {
                final repair = paginatedReapir[index];
                return Card(
                  margin: const EdgeInsets.all(8.0),

                  color: const Color.fromARGB(255, 253, 141, 141),
                  child: ListTile(
                    titleTextStyle: TextStyle(
                      color: Colors.black,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                    subtitleTextStyle: TextStyle(
                      color: Colors.black,
                      // fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min, // Fix row size issue
                      children: [
                        IconButton(
                          onPressed: () {
                            deletedIndexRepair = index;
                            _deleteRepair();
                          },
                          icon: const Icon(Icons.delete),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            setState(() {
                              editingIndexRepair = index;
                              /* clientname.text = claim['issuer'];
                              desc.text = claim['description'];
                              phone.text = claim['phone'];
                              nif.text = claim["NIF"];
                              address.text = claim["address"]; */
                              ordertext.text = repair['order'];
                              try {
                                _selectedIdClaim = repair['claim'] as int;
                              } catch (e) {
                                print('Error casting claim:   ');
                                _selectedIdClaim =
                                    null; // Or some default value
                              }

                              try {
                                _selectedIdteam = repair['team'] as int;
                              } catch (e) {
                                print('Error casting team:   ');
                                _selectedIdteam = null;
                              }

                              try {
                                if (repair['employees'] is List &&
                                    repair['employees'].isNotEmpty) {
                                  _selectedIdEmployee =
                                      repair['employees'][0] as int;
                                } else {
                                  _selectedIdEmployee = null;
                                }
                              } catch (e) {
                                print('Error casting employee:   ');
                                _selectedIdEmployee = null;
                              }

                              try {
                                _integerList =
                                    (repair['assigned_manholes'] as List)
                                        .cast<int>();
                              } catch (e) {
                                print('Error casting assigned_manholes:   ');
                                _integerList = [];
                              }
                              _scrollController.animateTo(
                                0,
                                duration: Duration(
                                  milliseconds: 300,
                                ), // Adjust the duration as needed
                                curve:
                                    Curves
                                        .easeInOut, // Choose your desired animation curve
                              );
                            });
                          },
                        ),
                      ],
                    ),
                    title: Text('📑Order: ${repair['order']}'),
                    subtitle: Text(
                      '🚨Claim Id: ${repair['claim']}\n⚫Assigned Manholes: ${repair['assigned_manholes']}\n👥Team Number: ${repair['team']}\n👷Employee Id: ${repair['employees']}',
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.black,
                  size: 25,
                ),
                onPressed:
                    currentPageRepair > 0
                        ? () => setState(() => currentPageRepair--)
                        : null,
              ),
              Text(
                "Page ${currentPageRepair + 1} of $totalPagesRepair",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.arrow_forward,
                  color: Colors.black,
                  size: 25,
                ),
                onPressed:
                    currentPageRepair < totalPagesRepair - 1
                        ? () => setState(() => currentPageRepair++)
                        : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreventionList(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: const Color.fromARGB(255, 210, 214, 216),
        border: Border.all(color: Colors.black, width: 3),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      margin: EdgeInsets.symmetric(horizontal: 40, vertical: 25),
      child: Column(
        children: [
          Text(
            "Prevention Section List",
            style: TextStyle(
              color: Colors.black,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 50),
            ),
            onPressed: () {
              setState(
                () => reverseFilterPreventions = !reverseFilterPreventions,
              );
              fetchPrevention();
            },
            child: Text(
              reverseFilterPreventions ? 'Remove Filter' : 'Reverse Order',
              style: const TextStyle(fontSize: 17, color: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 400, // Keep this to prevent infinite height issues
            child: ListView.builder(
              shrinkWrap: true, // Important: prevents layout overflow
              itemCount: paginatedPrevention.length,
              itemBuilder: (context, index) {
                // ignore: non_constant_identifier_names
                final Prevention = paginatedPrevention[index];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  color: const Color.fromARGB(255, 253, 141, 141),
                  child: ListTile(
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min, // Fix row size issue
                      children: [
                        IconButton(
                          onPressed: () {
                            deletedIndexPrevention = index;
                            _deletePrevention();
                            // fetchPrevention();
                          },
                          icon: const Icon(Icons.delete),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            setState(() {
                              editingIndexPrevention = index;
                              ordertext.text = Prevention['order'];

                              _selectedIdClaim = null; // Or some default value

                              try {
                                _selectedIdteam = Prevention['team'] as int;
                              } catch (e) {
                                print('Error casting team:   ');
                                _selectedIdteam = null;
                              }

                              try {
                                if (Prevention['employees'] is List &&
                                    Prevention['employees'].isNotEmpty) {
                                  _selectedIdEmployee =
                                      Prevention['employees'][0] as int;
                                } else {
                                  _selectedIdEmployee = null;
                                }
                              } catch (e) {
                                print('Error casting employee:   ');
                                _selectedIdEmployee = null;
                              }

                              try {
                                _integerList =
                                    (Prevention['assigned_manholes'] as List)
                                        .cast<int>();
                              } catch (e) {
                                print('Error casting assigned_manholes:   ');
                                _integerList = [];
                              }
                              _scrollController.animateTo(
                                0,
                                duration: Duration(
                                  milliseconds: 300,
                                ), // Adjust the duration as needed
                                curve:
                                    Curves
                                        .easeInOut, // Choose your desired animation curve
                              );
                            });
                          },
                        ),
                      ],
                    ),
                    titleTextStyle: TextStyle(
                      color: Colors.black,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                    subtitleTextStyle: TextStyle(
                      color: Colors.black,
                      //fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    title: Text('📑Order: ${Prevention['order']}'),
                    subtitle: Text(
                      '\n⚫Assigned Manholes: ${Prevention['assigned_manholes']}\n👥Team Number: ${Prevention['team']}\n👷Employee Number: ${Prevention['employees']}',
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.black, size: 25),
                color: Colors.black,
                onPressed:
                    currentPagePrevention > 0
                        ? () => setState(() => currentPagePrevention--)
                        : null,
              ),
              Text(
                "Page ${currentPagePrevention + 1} of $totalPagesPrevention",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              IconButton(
                icon: Icon(Icons.arrow_forward, color: Colors.black, size: 25),
                onPressed:
                    currentPagePrevention < totalPagesPrevention - 1
                        ? () => setState(() => currentPagePrevention++)
                        : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
