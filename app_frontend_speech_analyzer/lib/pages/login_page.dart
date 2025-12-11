import 'package:flutter/material.dart';
import 'package:app_frontend_speech_analyzer/components/app_bar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  final void Function(String username) onLogin;
  const LoginPage({Key? key, required this.onLogin}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isObscure = true;
  bool _showUsernameError = false;
  bool _showPasswordError = false;

  void showCustomToast(BuildContext context, String msg, Icon showIcon) {
    OverlayEntry overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50.0,
        right: 20.0,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.0),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10.0,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                showIcon,
                const SizedBox(width: 12.0),
                Text(
                  msg,
                  style: const TextStyle(color: Colors.black),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(overlayEntry);

    Future.delayed(const Duration(seconds: 5), () {
      overlayEntry.remove();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(70),
        child: CustomAppBar(
          title: "",
          userMsg: "",
          isFileupload: false,
        ),
      ),
      body: Container(
        color: const Color.fromARGB(255, 251, 253, 255),
        child: Center(
          child: Container(
            width: 600,
            padding: const EdgeInsets.all(38),
            decoration: BoxDecoration(
              // color: const Color.fromARGB(255, 247, 247, 247),
              color: const Color.fromARGB(255, 251, 253, 255),
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 11,
                  offset: Offset(0, 0),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    const Text(
                      'LOGIN',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Container(
                      width: 80,
                      margin: const EdgeInsets.only(
                          top: 3), // Space between text and underline
                      height: 0,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color.fromARGB(255, 4, 39, 91),
                            width: 2, // Bold underline
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 60),
                SizedBox(
                  height: 80,
                  child: TextField(
                    controller: _usernameController,
                    onChanged: (value) {
                      if (_showUsernameError && value.trim().isNotEmpty) {
                        setState(() {
                          _showUsernameError = false;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      label: RichText(
                        text: const TextSpan(
                          text: 'Username ',
                          style: TextStyle(
                            color: Colors.grey, // Default label color
                            fontSize: 16,
                          ),
                          children: [
                            TextSpan(
                              text: '*',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      border: const OutlineInputBorder(),
                      errorText:
                          _showUsernameError ? 'Username is required' : null,
                    ),
                  ),
                ),
                // const SizedBox(height: 18),
                SizedBox(
                  height: 80,
                  child: TextField(
                    controller: _passwordController,
                    obscureText: _isObscure,
                    onChanged: (value) {
                      if (_showPasswordError && value.trim().isNotEmpty) {
                        setState(() {
                          _showPasswordError = false;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      label: RichText(
                        text: const TextSpan(
                          text: 'Password ',
                          style: TextStyle(
                            color: Colors.grey, // Default label color
                            fontSize: 16,
                          ),
                          children: [
                            TextSpan(
                              text: '*',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      border: const OutlineInputBorder(),
                      errorText:
                          _showPasswordError ? 'Password is required' : null,
                      suffixIcon: IconButton(
                        icon: Icon(_isObscure
                            ? Icons.visibility
                            : Icons.visibility_off),
                        onPressed: () {
                          setState(() {
                            _isObscure = !_isObscure;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color.fromARGB(255, 4, 39, 91), // Blue button
                      foregroundColor: Colors.white, // White text
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(6), // Less border radius
                      ),
                    ),
                    onPressed: () async {
                      final username = _usernameController.text.trim();
                      final password = _passwordController.text.trim();
                      setState(() {
                        if (username.isEmpty) {
                          _showPasswordError = false;
                          _showUsernameError = username.isEmpty;
                        } else if (password.isEmpty) {
                          _showUsernameError = false;
                          _showPasswordError = password.isEmpty;
                        } else {
                          _showUsernameError = false;
                          _showPasswordError = false;
                        }
                      });
                      if (username.isNotEmpty && password.isNotEmpty) {
                        // Call REST API
                        final url = dotenv.get("BACKEND_URL");

                        final response = await http.post(
                          Uri.parse('$url/api/login'),
                          headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                          },
                          body: {
                            'username': username,
                            'password': password,
                          },
                        );
                        final Map<String, dynamic> responseData =
                            json.decode(response.body);

                        if (response.statusCode == 200) {
                          // Save fullname and login time in SharedPreferences for session management
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setString(
                              'fullname', responseData['fullname']);
                          await prefs.setInt('loginTime',
                              DateTime.now().millisecondsSinceEpoch);
                          widget.onLogin(responseData['fullname']);
                          // No navigation needed here; parent will rebuild to show HomePage
                        } else if (response.statusCode == 401) {
                          showCustomToast(
                              context,
                              responseData['detail'] ?? 'Invalid credentials',
                              const Icon(Icons.error, color: Colors.red));
                        } else if (response.statusCode == 500) {
                          showCustomToast(
                              context,
                              responseData['detail'] ?? 'Internal Server Error',
                              const Icon(Icons.error, color: Colors.red));
                        } else if (response.statusCode == 404) {
                          showCustomToast(
                              context,
                              responseData['detail'] ?? 'User not found',
                              const Icon(Icons.error, color: Colors.red));
                        } else {
                          showCustomToast(
                              context,
                              'Login Failed, Interval Server Error',
                              const Icon(Icons.error, color: Colors.red));
                        }
                      }
                    },
                    child: const Text('Login', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
