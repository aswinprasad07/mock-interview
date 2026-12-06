import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// Brand Colors
const Color navyDark = Color(0xFF0F172A);
const Color crimsonRed = Color(0xFFDC2626);
const Color techBlue = Color(0xFF38BDF8);
const Color bgLight = Color(0xFFF8FAFC);

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  Map<String, dynamic>? profileData;

  @override
  void initState() {
    super.initState();
    fetchStudentDetails();
  }

  Future<void> fetchStudentDetails() async {
    final prefs = await SharedPreferences.getInstance();
    String? lid = prefs.getString("lid");
    String? baseUrl = prefs.getString("url");
    String? imgBaseUrl = prefs.getString("img_url");

    if (lid == null || baseUrl == null || imgBaseUrl == null) return;

    final url = Uri.parse('$baseUrl/ViewUserProfile/');
    final response = await http.post(url, body: {'lid': lid});

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        data['data']['photo'] = imgBaseUrl + data['data']['photo'];
        data['data']['resume'] = imgBaseUrl + data['data']['resume'];
        setState(() {
          profileData = data['data'];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        title: const Text("Candidate Profile", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: navyDark,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: profileData == null
          ? const Center(child: CircularProgressIndicator(color: techBlue))
          : SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header Section
            _buildProfileHeader(),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel("PERSONAL DETAILS"),
                  _infoTile(Icons.alternate_email_rounded, 'Email', profileData!['email']),
                  _infoTile(Icons.cake_rounded, 'Date of Birth', profileData!['dob']),
                  _infoTile(Icons.person_outline_rounded, 'Gender', profileData!['gender']),
                  _infoTile(Icons.phone_iphone_rounded, 'Phone', profileData!['phone']),

                  const SizedBox(height: 20),
                  _buildSectionLabel("LOCATION"),
                  _infoTile(Icons.map_rounded, 'Place & Post', "${profileData!['place']}, ${profileData!['post']}"),
                  _infoTile(Icons.location_city_rounded, 'City', profileData!['city']),
                  _infoTile(Icons.pin_drop_rounded, 'Pincode', profileData!['pin']),

                  const SizedBox(height: 25),
                  // Resume Card
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: techBlue.withOpacity(0.3)),
                      boxShadow: [BoxShadow(color: navyDark.withOpacity(0.05), blurRadius: 10)],
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0x1A38BDF8),
                          child: Icon(Icons.description_rounded, color: techBlue),
                        ),
                        const SizedBox(width: 15),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Academic Resume", style: TextStyle(fontWeight: FontWeight.bold, color: navyDark)),
                              Text("PDF / DOCX File", style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            final uri = Uri.parse(profileData!['resume']);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri, mode: LaunchMode.externalApplication);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: techBlue,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                          child: const Text("VIEW", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UpdateProfile())),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: crimsonRed,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 5,
                        shadowColor: crimsonRed.withOpacity(0.4),
                      ),
                      child: const Text("UPDATE PROFILE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: navyDark,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
      ),
      padding: const EdgeInsets.only(bottom: 40, top: 10),
      child: Column(
        children: [
          CircleAvatar(
            radius: 64,
            backgroundColor: techBlue,
            child: CircleAvatar(
              radius: 60,
              backgroundImage: NetworkImage(profileData!['photo']),
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            profileData!['name'].toString().toUpperCase(),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5),
          ),
          const SizedBox(height: 5),
          Text(
            "CANDIDATE ID: #${profileData!['id'] ?? 'N/A'}",
            style: const TextStyle(color: techBlue, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, bottom: 10),
      child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5)),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: navyDark.withOpacity(0.02), blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        leading: Icon(icon, color: navyDark, size: 20),
        title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
        subtitle: Text(value, style: const TextStyle(fontSize: 15, color: navyDark, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ---------------------- UPDATE PROFILE SECTION ------------------------

class UpdateProfile extends StatefulWidget {
  const UpdateProfile({super.key});

  @override
  State<UpdateProfile> createState() => _UpdateProfileState();
}

class _UpdateProfileState extends State<UpdateProfile> {
  Map<String, dynamic>? profileData;
  File? _photo;
  File? _resume;
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  String? gender;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController postController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final TextEditingController placeController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController cityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchStudentDetails();
  }

  Future<void> fetchStudentDetails() async {
    final prefs = await SharedPreferences.getInstance();
    String? lid = prefs.getString("lid");
    String? baseUrl = prefs.getString("url");
    String? imgBaseUrl = prefs.getString("img_url");

    if (lid == null || baseUrl == null) return;

    final url = Uri.parse('$baseUrl/ViewUserProfile/');
    final response = await http.post(url, body: {'lid': lid});

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        data['data']['photo'] = imgBaseUrl! + data['data']['photo'];
        setState(() {
          profileData = data['data'];
          nameController.text = data['data']['name'];
          emailController.text = data['data']['email'];
          dobController.text = data['data']['dob'];
          gender = data['data']['gender'];
          phoneController.text = data['data']['phone'];
          postController.text = data['data']['post'];
          pinController.text = data['data']['pin'];
          placeController.text = data['data']['place'];
          stateController.text = data['data']['state'];
          cityController.text = data['data']['city'];
        });
      }
    }
  }

  Future<void> sendData() async {
    final prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString('url');
    String? lid = prefs.getString('lid');

    final api = Uri.parse('$url/UserUpdateProfile/');
    try {
      final request = http.MultipartRequest('POST', api);
      request.fields.addAll({
        'lid': lid ?? '',
        'name': nameController.text,
        'email': emailController.text,
        'dob': dobController.text,
        'gender': gender ?? '',
        'phone': phoneController.text,
        'post': postController.text,
        'pin': pinController.text,
        'place': placeController.text,
        'state': stateController.text,
        'city': cityController.text,
      });

      if (_photo != null) request.files.add(await http.MultipartFile.fromPath('photo', _photo!.path));
      if (_resume != null) request.files.add(await http.MultipartFile.fromPath('resume', _resume!.path));

      final response = await request.send();
      if (response.statusCode == 200) {
        Fluttertoast.showToast(msg: "System Updated");
        Navigator.pop(context);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Edit Profile", style: TextStyle(color: navyDark, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: navyDark), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: _photo != null ? FileImage(_photo!) : (profileData != null ? NetworkImage(profileData!['photo']) : null) as ImageProvider?,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: FloatingActionButton.small(
                      backgroundColor: techBlue,
                      onPressed: () async {
                        final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
                        if (picked != null) setState(() => _photo = File(picked.path));
                      },
                      child: const Icon(Icons.camera_alt, color: Colors.white),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildField("Full Name", nameController, Icons.person_outline),
            _buildField("Email Address", emailController, Icons.email_outlined),

            const Text("Gender", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
            Row(
              children: [
                Radio(value: "Male", groupValue: gender, onChanged: (v) => setState(() => gender = v as String?), activeColor: techBlue),
                const Text("Male"),
                Radio(value: "Female", groupValue: gender, onChanged: (v) => setState(() => gender = v as String?), activeColor: techBlue),
                const Text("Female"),
              ],
            ),

            _buildField("Phone", phoneController, Icons.phone_android),
            _buildField("Place", placeController, Icons.place_outlined),
            _buildField("District", cityController, Icons.location_city),

            const SizedBox(height: 20),
            const Text("Resume Attachment", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 10),
            InkWell(
              onTap: () async {
                final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'doc']);
                if (result != null) setState(() => _resume = File(result.files.single.path!));
              },
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.upload_file, color: techBlue),
                    const SizedBox(width: 15),
                    Text(_resume != null ? "File Selected" : "Upload New Resume", style: const TextStyle(color: navyDark, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: sendData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: navyDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("SAVE CHANGES", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: techBlue, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade300)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: techBlue)),
        ),
      ),
    );
  }
}