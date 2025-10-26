import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:http/http.dart' as http;
import 'package:ona/loginlogic.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  List<Map<String, dynamic>> users = [];
  bool isLoading = true;

  final String apiUrl = 'https://ona.univ-annaba.dz/employees/';

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    setState(() => isLoading = true);
    try {
      final String? token = await getToken();
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        setState(() {
          if (body is List) {
            users = body
                .where((item) => item is Map<String, dynamic>)
                .map<Map<String, dynamic>>((item) {
              return {
                'username': item['username']?.toString() ?? '',
                'email': item['email']?.toString() ?? '',
                'phone': item['phone']?.toString() ?? '',
                'address': item['address']?.toString() ?? '',
                'job': item['job']?.toString() ?? 'UNKNOWN',
              };
            }).toList();
          } else if (body is Map<String, dynamic>) {
            users = [
              {
                'username': body['username']?.toString() ?? '',
                'email': body['email']?.toString() ?? '',
                'phone': body['phone']?.toString() ?? '',
                'address': body['address']?.toString() ?? '',
                'job': body['job']?.toString() ?? 'UNKNOWN',
              }
            ];
          } else {
            users = [];
          }
          isLoading = false;
        });
      } else {
        throw Exception("Failed to load users: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching users: $e");
      setState(() => isLoading = false);
    }
  }

  Map<String, List<Map<String, dynamic>>> groupUsersByJob(
    List<Map<String, dynamic>> users,
  ) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var user in users) {
      final job = user['job'] ?? 'UNKNOWN';
      grouped.putIfAbsent(job, () => []).add(user);
    }
    return grouped;
  }

  void showUserDetailsDialog(Map<String, dynamic> user) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.scale,
      title: user['username'] ?? 'No Name',
      desc:
          "Email: ${user['email'] ?? 'N/A'}\nPhone: ${user['phone'] ?? 'N/A'}\nAddress: ${user['address'] ?? 'N/A'}\nJob: ${user['job'] ?? 'UNKNOWN'}",
      btnOkText: "Edit",
      btnCancelText: "Delete",
      btnOkOnPress: () {
        // TODO: Add edit user logic
      },
      btnCancelOnPress: () {
        // TODO: Add delete user logic
      },
    ).show();
  }

  void showAddUserDialog() {
    final TextEditingController usernameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    final TextEditingController rePasswordController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController addressController = TextEditingController();
    final TextEditingController jobController = TextEditingController();

    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.rightSlide,
      title: "Add User",
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildTextField(usernameController, "Username"),
            _buildTextField(emailController, "Email"),
            _buildTextField(passwordController, "Password", isPassword: true),
            _buildTextField(
              rePasswordController,
              "Re-enter Password",
              isPassword: true,
            ),
            _buildTextField(phoneController, "Phone"),
            _buildTextField(addressController, "Address"),
            _buildTextField(jobController, "Job"),
          ],
        ),
      ),
      btnOkText: "Add",
      btnOkOnPress: () {
        // TODO: Add create user API logic
      },
      btnCancelText: "Cancel",
      btnCancelOnPress: () {},
    ).show();
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: hint,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grouped = groupUsersByJob(users);

    return Scaffold(
      appBar: AppBar(title: const Text("User Management")),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddUserDialog,
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: grouped.entries.map((entry) {
                    final job = entry.key;
                    final jobUsers = entry.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        ...jobUsers.map(
                          (user) => Card(
                            child: ListTile(
                              title: Text(user['username'] ?? 'No Name'),
                              subtitle: Text(user['email'] ?? 'No Email'),
                              onTap: () => showUserDetailsDialog(user),
                            ),
                          ),
                        ),
                        const Divider(height: 32),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
    );
  }
}
