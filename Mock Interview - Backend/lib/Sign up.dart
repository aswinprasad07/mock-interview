import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SignUpForm extends StatefulWidget {
  const SignUpForm({Key? key}) : super(key: key);

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();

  // Brand Palette
  static const Color navyDark = Color(0xFF0F172A);
  static const Color techBlue = Color(0xFF38BDF8);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color bgLight = Color(0xFFF8FAFC);

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController placeController = TextEditingController();
  TextEditingController postController = TextEditingController();
  TextEditingController pinController = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  String gender = 'male';
  DateTime? selectedDate;
  bool _obscurePassword = true;

  XFile? _image;
  String? _resumePath;
  String? _resumeName;

  _pickImage(ImageSource source) async {
    final XFile? image = await ImagePicker().pickImage(source: source, imageQuality: 50);
    if (image != null) setState(() => _image = image);
  }

  Future<void> _pickResume() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );
    if (result != null) {
      setState(() {
        _resumePath = result.files.single.path;
        _resumeName = result.files.single.name;
      });
    }
  }

  Future<void> _registerUser() async {
    // Triggers all validators in the form
    if (!_formKey.currentState!.validate()) return;

    if (_image == null || _resumePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Please upload both Photo and Resume"),
          backgroundColor: crimsonRed));
      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Please select your Date of Birth"),
          backgroundColor: crimsonRed));
      return;
    }

    final sh = await SharedPreferences.getInstance();
    String? baseUrl = sh.getString("url");

    try {
      var uri = Uri.parse('$baseUrl/UserRegistration/');
      var request = http.MultipartRequest('POST', uri);

      request.files.add(await http.MultipartFile.fromPath('photo', _image!.path));
      request.files.add(await http.MultipartFile.fromPath('resume', _resumePath!));

      request.fields['name'] = nameController.text;
      request.fields['email'] = emailController.text;
      request.fields['dob'] = selectedDate!.toIso8601String().split('T')[0];
      request.fields['gender'] = gender;
      request.fields['place'] = placeController.text;
      request.fields['post'] = postController.text;
      request.fields['pin'] = pinController.text;
      request.fields['state'] = stateController.text;
      request.fields['phone'] = phoneController.text;
      request.fields['city'] = cityController.text;
      request.fields['username'] = usernameController.text;
      request.fields['password'] = passwordController.text;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text("Account Created Successfully"),
              backgroundColor: Colors.green));
          Navigator.pop(context);
        } else if (data['status'] == 'exists') {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text("Username already in system"),
              backgroundColor: crimsonRed));
        }
      }
    } catch (e) {
      debugPrint("Reg Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        title: const Text("CREATE PROFILE",
            style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 2,
                color: Colors.white)),
        backgroundColor: navyDark,
        elevation: 0,
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeaderDecoration(),
              Padding(
                padding: const EdgeInsets.all(25.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader("PERSONAL IDENTITY"),
                    _buildPhotoSelector(),
                    _buildTextField(nameController, "Legal Full Name", Icons.badge_outlined),
                    _buildTextField(
                      emailController,
                      "Email Address",
                      Icons.alternate_email_rounded,
                      keyboard: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Required";
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(value)) return "Enter a valid email";
                        return null;
                      },
                    ),
                    _buildDatePicker(),
                    _buildGenderSelector(),
                    _buildTextField(
                      phoneController,
                      "Primary Phone",
                      Icons.phone_android_rounded,
                      keyboard: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Required";
                        if (value.length != 10) return "Must be 10 digits";
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),
                    _buildSectionHeader("LOCATION DETAILS"),
                    _buildTextField(placeController, "Place", Icons.place_outlined),
                    Row(
                      children: [
                        Expanded(
                            child: _buildTextField(postController, "Post Office",
                                Icons.local_post_office_outlined)),
                        const SizedBox(width: 15),
                        Expanded(
                            child: _buildTextField(pinController, "PIN Code",
                                Icons.pin_drop_outlined,
                                keyboard: TextInputType.number)),
                      ],
                    ),
                    _buildTextField(cityController, "District / City", Icons.location_city_rounded),
                    _buildTextField(stateController, "State", Icons.map_outlined),
                    const SizedBox(height: 30),
                    _buildSectionHeader("PROFESSIONAL ASSETS"),
                    _buildResumeSelector(),
                    const SizedBox(height: 30),
                    _buildSectionHeader("ACCESS CREDENTIALS"),
                    _buildTextField(usernameController, "System Username", Icons.account_box_rounded),
                    _buildTextField(
                      passwordController,
                      "Master Password",
                      Icons.lock_outline_rounded,
                      isObscure: _obscurePassword,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey,
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Required";
                        if (value.length < 6) return "Min 6 characters required";
                        return null;
                      },
                    ),
                    const SizedBox(height: 40),
                    _buildSubmitButton(),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderDecoration() {
    return Container(
      width: double.infinity,
      height: 40,
      decoration: const BoxDecoration(
        color: navyDark,
        borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15, left: 5),
      child: Text(title,
          style: const TextStyle(
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w900,
              fontSize: 11,
              letterSpacing: 1.5)),
    );
  }

  Widget _buildPhotoSelector() {
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 55,
            backgroundColor: navyDark.withOpacity(0.05),
            backgroundImage: _image != null ? FileImage(File(_image!.path)) : null,
            child: _image == null
                ? const Icon(Icons.person_outline_rounded, size: 50, color: navyDark)
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () => _pickImage(ImageSource.gallery),
              child: const CircleAvatar(
                radius: 18,
                backgroundColor: techBlue,
                child: Icon(Icons.camera_alt_rounded, size: 18, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {bool isObscure = false,
        TextInputType keyboard = TextInputType.text,
        String? Function(String?)? validator,
        Widget? suffix}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        obscureText: isObscure,
        keyboardType: keyboard,
        style: const TextStyle(fontWeight: FontWeight.w600, color: navyDark),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
          prefixIcon: Icon(icon, color: techBlue, size: 20),
          suffixIcon: suffix,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: techBlue, width: 2)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: crimsonRed)),
          focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: crimsonRed, width: 2)),
        ),
        validator: validator ?? (value) => value!.isEmpty ? "Required" : null,
      ),
    );
  }

  Widget _buildResumeSelector() {
    return InkWell(
      onTap: _pickResume,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            const Icon(Icons.description_outlined, color: techBlue),
            const SizedBox(width: 15),
            Expanded(
                child: Text(_resumeName ?? "Attach Academic Resume (PDF)",
                    style: TextStyle(
                        color: _resumeName != null ? navyDark : Colors.grey,
                        fontWeight: FontWeight.w600))),
            const Icon(Icons.attach_file_rounded, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: InkWell(
        onTap: () async {
          DateTime? picked = await showDatePicker(
              context: context,
              initialDate: DateTime(2000),
              firstDate: DateTime(1950),
              lastDate: DateTime.now());
          if (picked != null) setState(() => selectedDate = picked);
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Row(
            children: [
              const Icon(Icons.calendar_month_outlined, color: techBlue, size: 20),
              const SizedBox(width: 12),
              Text(
                  selectedDate == null
                      ? "Select Date of Birth"
                      : "${selectedDate!.toLocal()}".split(' ')[0],
                  style: const TextStyle(fontWeight: FontWeight.w600, color: navyDark)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          _genderChip("male", Icons.male),
          const SizedBox(width: 10),
          _genderChip("female", Icons.female),
        ],
      ),
    );
  }

  Widget _genderChip(String value, IconData icon) {
    bool isSelected = gender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => gender = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? navyDark : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? navyDark : const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 18),
              const SizedBox(width: 8),
              Text(value.toUpperCase(),
                  style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _registerUser,
        style: ElevatedButton.styleFrom(
          backgroundColor: navyDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 5,
          shadowColor: navyDark.withOpacity(0.3),
        ),
        child: const Text("INITIALIZE ACCOUNT",
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      ),
    );
  }
}