import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ona/home.dart';
import 'package:ona/web/welcomepage.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Assuming you have a Home() widget defined
// import 'home.dart';

Future<Map<String, dynamic>?> identified(String email, String password) async {
  const String url = 'https://ona.univ-annaba.dz/token/';

  try {
    final response = await http.post(
      Uri.parse(url),
      body: {"email": email, "password": password},
    );

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      await _saveToken(data["access"]);
      return data;
    } else {
      return null;
    }
  } catch (e) {
    print("Request failed:   ");
    return {"error": e.toString()};
  }
}

final _storage = FlutterSecureStorage();

Future<void> _saveToken(String token) async {
  await _storage.write(key: 'auth_token', value: token);
}

Future<String?> getToken() async {
  return await _storage.read(key: 'auth_token');
}

Future<bool> islogin() async {
  return await getToken() != null;
}

Future<void> deleteToken() async {
  await _storage.delete(key: 'auth_token');
}

Future<Map<String, dynamic>> fetchcurrentuser() async {
  String? token = await getToken();
  //print(token);
  if (token == null) {
    return {};
  }

  try {
    final response = await http.get(
      Uri.parse(
        "https://ona.univ-annaba.dz/employees/current/",
      ), // Replace with your API endpoint
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      print("responseok200");
      final Map<String, dynamic> userData = jsonDecode(response.body);
      await _saveUserData(userData);
      return userData;
    } else {
      print("Failed to fetch user data: ${response.statusCode}");
      return {};
    }
  } catch (e) {
    print("Error fetching user data:   ");
    return {};
  }
}

Future<void> _saveUserData(Map<String, dynamic> userData) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('username', userData['username']);
  await prefs.setString('email', userData['email']);
  await prefs.setString('address', userData['address']);
  await prefs.setString('job', userData['job']);
}

Future<void> deleteuserdata() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('username');
  await prefs.remove('email');
  await prefs.remove('address');
  await prefs.remove('job');
}

Future<String?> getUsername() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('username').toString();
}

Future<String?> getEmail() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('email');
}

Future<String?> getAddress() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('address');
}

Future<String?> getJob() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('job');
}

Future<void> login(String email, String password, BuildContext context) async {
  final result = await identified(email, password);

  if (result != null && result.containsKey("access")) {
    print("User authenticated successfully. Token saved.");
    final Map<String, dynamic> userdata = await fetchcurrentuser();
    print(userdata);
    _saveUserData(userdata);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => Home()),
      (route) => false,
    );
  } else if (result != null && result.containsKey("error")) {
    print("Error during authentication: ${result["error"]}");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Error during authentication: Please verify your connection  "), //${result["error"]}
      ),
    );
  } else {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Email or password incorrect!'),
          content: Text('Please enter a valid email and password'),
          actions: <Widget>[
            TextButton(
              child: Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}

// Add http, flutter_secure_storage and shared_preferences dependencies in pubspec.yaml
// http: ^latest_version
// flutter_secure_storage: ^latest_version
// shared_preferences: ^latest_version
