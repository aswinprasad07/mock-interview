import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  // Brand Identity Colors
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);
  static const Color bgLight = Color(0xFFF1F5F9);

  final _formKey = GlobalKey<FormState>();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        title: const Text(
          'SECURITY VAULT',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5),
        ),
        backgroundColor: navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Navy Header Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(bottom: 40, left: 30, right: 30),
            decoration: const BoxDecoration(
              color: navyDark,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(50),
                bottomRight: Radius.circular(50),
              ),
            ),
            child: const Column(
              children: [
                Icon(Icons.shield_outlined, size: 60, color: techBlue),
                SizedBox(height: 15),
                Text(
                  'Credential Management',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  'Secure your profile by updating your master key',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: techBlue, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // Form Section
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildPasswordField(
                      controller: currentPasswordController,
                      label: 'CURRENT ACCESS KEY',
                      obscure: _obscureCurrent,
                      onToggle: () => setState(() => _obscureCurrent = !_obscureCurrent),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 20),
                    _buildPasswordField(
                      controller: newPasswordController,
                      label: 'NEW MASTER KEY',
                      obscure: _obscureNew,
                      onToggle: () => setState(() => _obscureNew = !_obscureNew),
                      validator: (v) {
                        if (v!.isEmpty) return 'Required';
                        if (v.length < 6) return 'Insecure: Min 6 chars';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildPasswordField(
                      controller: confirmPasswordController,
                      label: 'VERIFY NEW KEY',
                      obscure: _obscureConfirm,
                      onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
                      validator: (v) {
                        if (v!.isEmpty) return 'Required';
                        if (v != newPasswordController.text) return 'Keys do not match';
                        return null;
                      },
                    ),
                    const SizedBox(height: 40),

                    // Stunning Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : sendData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: navyDark,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          elevation: 10,
                          shadowColor: navyDark.withOpacity(0.3),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: techBlue, strokeWidth: 3)
                            : const Text(
                          'UPDATE CREDENTIALS',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1),
          ),
        ),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          style: const TextStyle(fontWeight: FontWeight.bold, color: navyDark),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            prefixIcon: const Icon(Icons.lock_outline_rounded, color: techBlue, size: 20),
            suffixIcon: IconButton(
              icon: Icon(obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: navyDark, size: 20),
              onPressed: onToggle,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.white),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: techBlue, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: crimsonRed, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: crimsonRed, width: 2),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Future<void> sendData() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final sh = await SharedPreferences.getInstance();
    final url = sh.getString('url');
    final lid = sh.getString('lid');

    try {
      final response = await http.post(
        Uri.parse('$url/UserChangePassword/'),
        body: {
          'current_password': currentPasswordController.text.trim(),
          'new_password': newPasswordController.text.trim(),
          'lid': lid,
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          _showToast('System Updated Successfully', Colors.green);
          Navigator.pop(context);
        } else {
          _showToast('Authentication Failed: Invalid Current Key', crimsonRed);
        }
      }
    } catch (e) {
      _showToast('Link Error: Server unreachable', crimsonRed);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showToast(String msg, Color bg) {
    Fluttertoast.showToast(
      msg: msg,
      gravity: ToastGravity.SNACKBAR,
      backgroundColor: bg,
      textColor: Colors.white,
    );
  }
}