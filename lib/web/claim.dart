import 'dart:convert';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ona/loginlogic.dart';
import 'package:ona/widgets/input.dart';

class Claim extends StatefulWidget {
  const Claim({super.key});

  @override
  State<Claim> createState() => _ClaimState();
}

class _ClaimState extends State<Claim> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController clientname = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController nif = TextEditingController();
  final TextEditingController desc = TextEditingController();
  final TextEditingController address = TextEditingController();
  final TextEditingController date = TextEditingController();

  List<dynamic> claims = [];
  bool isLoading = true;
  bool reverseFilter = false;
  int? editingIndex;
  int? deletedIndex;
  int currentPage = 0;
  final int claimsPerPage = 10;
  int get totalPages => (claims.length / claimsPerPage).ceil();

  List get paginatedClaims {
    int start = currentPage * claimsPerPage;
    int end = start + claimsPerPage;
    return claims.sublist(start, end > claims.length ? claims.length : end);
  }

  @override
  void initState() {
    super.initState();
    fetchClaims();
  }

  Future<void> fetchClaims() async {
    setState(() {
      isLoading = true;
    });

    final url = Uri.parse('https://ona.univ-annaba.dz/claims/');
    final token = await getToken();

    if (token == null || token.isEmpty) {
      _showErrorDialog('Authentication token is missing.');
      setState(() => isLoading = false);
      return;
    }

    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        setState(() {
          claims = jsonData['results'];
          if (reverseFilter) claims = claims.reversed.toList();
          isLoading = false;
        });
      } else {
        _showErrorDialog('Failed to fetch claims: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorDialog('Error fetching claims:   ');
    }
  }

  Future<void> _addClaim() async {
    if (!_formKey.currentState!.validate()) return;

    final url = Uri.parse('https://ona.univ-annaba.dz/claims/');
    final token = await getToken();
    final jsonData = {
      "issuer": clientname.text,
      "NIF": nif.text,
      "description": desc.text,
      "phone": phone.text,
      "address": address.text,
      "created_at": date.text,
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
        _showSuccessDialog('Claim Added Successfully');
        _clearForm();
        fetchClaims();
      } else {
        _showErrorDialog('Failed to add claim');
      }
    } catch (e) {
      _showErrorDialog('Error adding claim:   ');
    }
  }

  Future<void> _updateClaim() async {
    if (editingIndex == null || !_formKey.currentState!.validate()) return;

    final claimId = claims[editingIndex!]['id'];
    final url = Uri.parse('https://ona.univ-annaba.dz/claims/$claimId/');
    final token = await getToken();
    final jsonData = {
      "issuer": clientname.text,
      "NIF": nif.text,
      "description": desc.text,
      "phone": phone.text,
      "address": address.text,
      "created_at": date.text,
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
        _showSuccessDialog('Claim Updated Successfully');
        _clearForm();
        fetchClaims();
      } else {
        _showErrorDialog('Failed to update claim');
      }
    } catch (e) {
      _showErrorDialog('Error updating claim:   ');
    }
  }

  Future<void> _deleteClaim() async {
    if (deletedIndex == null) return;

    final claimId = claims[deletedIndex!]['id'];
    final url = Uri.parse('https://ona.univ-annaba.dz/claims/$claimId/');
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
        _showSuccessDialog('Claim Deleted Successfully');
        _clearForm();
        fetchClaims();
      } else {
        _showErrorDialog('Failed to delete claim');
      }
    } catch (e) {
      _showErrorDialog('Error delete claim:   ');
    }
  }

  void _clearForm() {
    setState(() {
      clientname.clear();
      phone.clear();
      nif.clear();
      desc.clear();
      address.clear();
      date.clear();
      editingIndex = null;
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
      appBar: AppBar(
        title: const Text(
          "Claim Section",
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
                child:
                    isLargeScreen
                        ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 1,
                              child: _buildFormContainer(context),
                            ),
                            Expanded(flex: 1, child: _buildClaimList(context)),
                          ],
                        )
                        : Column(
                          children: [
                            Expanded(
                              flex: 1,
                              child: _buildFormContainer(context),
                            ),
                            Expanded(flex: 1, child: _buildClaimList(context)),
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
        key: _formKey,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: const Text(
                    "Add and Update Claims",
                    style: TextStyle(
                      color: Colors.black,
                      fontFamily: "Inter",
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Input(
              controller: clientname,
              hintText: "Client Name",
              validator: (value) => value!.isEmpty ? '' : null,
            ),
            const SizedBox(height: 10),
            Input(
              controller: nif,
              hintText: "NIF",
              validator: (value) => value!.isEmpty ? '' : null,
            ),
            const SizedBox(height: 10),
            Input(
              controller: phone,
              hintText: "Phone",
              validator: (value) => value!.isEmpty ? '' : null,
            ),
            const SizedBox(height: 10),
            Input(
              controller: address,
              hintText: "Address",
              validator: (value) => value!.isEmpty ? '' : null,
            ),
            const SizedBox(height: 10),
            Input(
              controller: desc,
              hintText: "Description",
              validator: (value) => value!.isEmpty ? '' : null,
            ),
            const SizedBox(height: 10),
            Input(
              controller: date,
              hintText: "Enter Date YYYY-MM-DD",
              validator: (value) => value!.isEmpty ? '' : null,
            ),
            SizedBox(height: 10),
            Row(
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClaimList(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: const Color.fromARGB(255, 210, 214, 216),
        border: Border.all(color: Colors.black, width: 3),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      margin: EdgeInsets.symmetric(horizontal: 40, vertical: 25),
      child: Column(
        children: [
          Text(
            "Claims List",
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
              setState(() => reverseFilter = !reverseFilter);
              fetchClaims();
            },
            child: Text(
              reverseFilter ? 'Remove Filter' : 'Reverse Order',
              style: const TextStyle(fontSize: 17, color: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 350, // Keep this to prevent infinite height issues
            child: ListView.builder(
              shrinkWrap: true, // Important: prevents layout overflow
              itemCount: paginatedClaims.length,
              itemBuilder: (context, index) {
                final claim = paginatedClaims[index];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  color: const Color.fromARGB(255, 246, 152, 152),
                  child: ListTile(
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min, // Fix row size issue
                      children: [
                        IconButton(
                          onPressed: () {
                            deletedIndex = index;
                            _deleteClaim();
                            fetchClaims();
                          },
                          icon: const Icon(Icons.delete),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            setState(() {
                              editingIndex = index;
                              clientname.text = claim['issuer'];
                              desc.text = claim['description'];
                              phone.text = claim['phone'];
                              nif.text = claim["NIF"];
                              address.text = claim["address"];
                              date.text = claim["created_at"];
                            });
                          },
                        ),
                      ],
                    ),
                    title: Text('Client: ${claim['issuer']}'),
                    subtitle: Text(
                      'Desc: ${claim['description']}\nDate: ${claim['created_at']}',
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
                    currentPage > 0
                        ? () => setState(() => currentPage--)
                        : null,
              ),
              Text(
                "Page ${currentPage + 1} of $totalPages",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black,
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
                    currentPage < totalPages - 1
                        ? () => setState(() => currentPage++)
                        : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
