import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mock/view_tests.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'chat.dart';

class ApplicationStatus extends StatelessWidget {
  const ApplicationStatus({super.key});

  // Brand Identity Colors
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);
  static const Color bgLight = Color(0xFFF1F5F9);

  Future<List<Map<String, dynamic>>> fetchApplications() async {
    final pref = await SharedPreferences.getInstance();
    final ip = pref.getString('url') ?? "";
    final lid = pref.getString('lid') ?? "";
    final imgUrl = pref.getString('img_url') ?? "";

    if (lid.isEmpty || ip.isEmpty) {
      Fluttertoast.showToast(msg: "Missing user ID or server URL");
      return [];
    }

    final response = await http.post(
      Uri.parse("$ip/UserViewApplicationStatus/"),
      body: {'lid': lid},
    );

    try {
      final jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        return List<Map<String, dynamic>>.from(jsonData['data']).map((vacancy) {
          vacancy['company_logo'] = vacancy['company_logo'] != null
              ? imgUrl + vacancy['company_logo']
              : null;
          return vacancy;
        }).toList();
      } else {
        return [];
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
      return [];
    }
  }

  String _formatDate(String date) {
    try {
      final parsedDate = DateFormat('yyyy-MM-dd').parse(date);
      return DateFormat('dd MMM yyyy').format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: techBlue, size: 16),
        const SizedBox(width: 8),
        Text(
          "$label: ",
          style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: navyDark),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        backgroundColor: navyDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "APPLICATION TRACKER",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Dynamic Summary Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 25),
            decoration: const BoxDecoration(
              color: navyDark,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Current Progress", style: TextStyle(color: techBlue, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 5),
                const Text(
                  "Review your recruitment status and pending interview requests.",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: fetchApplications(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: techBlue));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assignment_late_outlined, size: 80, color: navyDark.withOpacity(0.1)),
                        const SizedBox(height: 15),
                        const Text("No Applications Active", style: TextStyle(fontWeight: FontWeight.bold, color: navyDark)),
                      ],
                    ),
                  );
                }

                final applications = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: applications.length,
                  itemBuilder: (context, index) {
                    final vacancy = applications[index];
                    final status = (vacancy['status'] ?? 'pending').toString().toLowerCase();

                    Color statusColor;
                    IconData statusIcon;

                    if (status == 'approved') {
                      statusColor = const Color(0xFF10B981);
                      statusIcon = Icons.verified_rounded;
                    } else if (status == 'rejected') {
                      statusColor = crimsonRed;
                      statusIcon = Icons.dangerous_rounded;
                    } else {
                      statusColor = const Color(0xFFF59E0B);
                      statusIcon = Icons.hourglass_top_rounded;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(color: navyDark.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8)),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Top Identity Bar
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.shade200),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(13),
                                    child: vacancy['company_logo'] != null
                                        ? Image.network(vacancy['company_logo'], width: 55, height: 55, fit: BoxFit.contain)
                                        : Container(width: 55, height: 55, color: Colors.grey.shade100, child: const Icon(Icons.business)),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(vacancy['position'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.w900, color: navyDark, fontSize: 17)),
                                      Text(vacancy['company'] ?? 'Unknown', style: const TextStyle(color: techBlue, fontWeight: FontWeight.bold, fontSize: 13)),
                                    ],
                                  ),
                                ),
                                Icon(statusIcon, color: statusColor, size: 28),
                              ],
                            ),
                          ),

                          // Status Info Body
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: navyDark.withOpacity(0.02),
                              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(25), bottomRight: Radius.circular(25)),
                            ),
                            child: Column(
                              children: [
                                _buildInfoRow(Icons.calendar_month_rounded, "Applied On", _formatDate(vacancy['date'] ?? '')),
                                const SizedBox(height: 15),

                                // Status Indicator
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: statusColor.withOpacity(0.2)),
                                  ),
                                  child: Center(
                                    child: Text(
                                      status.toUpperCase(),
                                      style: TextStyle(color: statusColor, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.5),
                                    ),
                                  ),
                                ),

                                if (status == 'approved') ...[
                                  const SizedBox(height: 20),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            Navigator.push(context, MaterialPageRoute(builder: (context) => ChatPage(
                                              companyId: vacancy['company_id'].toString(),
                                              companyName: vacancy['company'],
                                              companyPhotoUrl: vacancy['company_logo'] ?? '',
                                            )));
                                          },
                                          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                                          label: const Text("MESSAGE"),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: navyDark,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            elevation: 0,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () async {
                                            SharedPreferences sh = await SharedPreferences.getInstance();
                                            await sh.setString('vtid', vacancy['vid'].toString());
                                            Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewTestsPage()));
                                          },
                                          icon: const Icon(Icons.assignment_outlined, size: 18),
                                          label: const Text("TAKE TEST"),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: techBlue,
                                            foregroundColor: navyDark,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            elevation: 0,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                ]
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}