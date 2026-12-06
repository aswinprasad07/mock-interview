import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ViewVacancies extends StatefulWidget {
  const ViewVacancies({super.key});

  @override
  State<ViewVacancies> createState() => _ViewVacanciesState();
}

class _ViewVacanciesState extends State<ViewVacancies> {
  // Brand Colors
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);

  List<dynamic> vacancies = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchVacancies();
  }

  Future<void> fetchVacancies() async {
    final sh = await SharedPreferences.getInstance();
    String? url = sh.getString("url");
    String? lid = sh.getString("lid");
    String? imgUrl = sh.getString("img_url");

    try {
      var response = await http.post(Uri.parse('$url/Viewvacancy/'), body: {'lid': lid});
      var data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        setState(() {
          // Add image base URL to company logo
          vacancies = data['data'].map((item) {
            item['COMPANY_LOGO'] = imgUrl! + item['COMPANY_LOGO'];
            return item;
          }).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> applyForJob(String vid) async {
    final sh = await SharedPreferences.getInstance();
    String? url = sh.getString("url");
    String? lid = sh.getString("lid");

    var response = await http.post(Uri.parse('$url/ApplyVacancy/'), body: {
      'lid': lid,
      'vid': vid,
    });

    if (jsonDecode(response.body)['status'] == 'ok') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Application Transmitted Successfully!"), backgroundColor: Colors.green),
      );
      fetchVacancies(); // Refresh list to update button status
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("EXECUTIVE OPPORTUNITIES", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5,color: Colors.white)),
        backgroundColor: navyDark,
        elevation: 0,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: techBlue))
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: vacancies.length,
        itemBuilder: (context, index) {
          var job = vacancies[index];
          bool isApplied = job['applied'] ?? false;

          return Container(
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: navyDark.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))],
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Company Logo
                      Container(
                        height: 60, width: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.grey.shade100),
                          image: DecorationImage(image: NetworkImage(job['COMPANY_LOGO']), fit: BoxFit.contain),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(job['position'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: navyDark)),
                            Text(job['COMPANY'], style: const TextStyle(color: techBlue, fontWeight: FontWeight.bold, fontSize: 13)),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(Icons.people_outline, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text("${job['no_of_vaccancy']} Openings", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Info Tray
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  decoration: BoxDecoration(
                    color: navyDark.withOpacity(0.02),
                    borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("DEADLINE", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1)),
                          Text(job['end'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: crimsonRed)),
                        ],
                      ),

                      // Interactive Button
                      isApplied
                          ? _buildAppliedBadge()
                          : _buildApplyButton(job['id'].toString()),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildApplyButton(String id) {
    return ElevatedButton(
      onPressed: () => applyForJob(id),
      style: ElevatedButton.styleFrom(
        backgroundColor: navyDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
        elevation: 0,
      ),
      child: const Text("APPLY NOW", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }

  Widget _buildAppliedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_outline, color: Colors.green, size: 16),
          SizedBox(width: 6),
          Text("APPLIED", style: TextStyle(color: Colors.green, fontWeight: FontWeight.w900, fontSize: 11)),
        ],
      ),
    );
  }
}