import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:url_launcher/url_launcher.dart';

class ViewShortlist extends StatelessWidget {
  const ViewShortlist({super.key});

  // Brand Identity Colors
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);
  static const Color bgLight = Color(0xFFF1F5F9);

  Future<List<Map<String, dynamic>>> fetchShortlists() async {
    final pref = await SharedPreferences.getInstance();
    final ip = pref.getString('url') ?? "";
    final lid = pref.getString('lid') ?? "";
    final imgUrl = pref.getString('img_url') ?? "";
    final response = await http.post(Uri.parse("$ip/ViewShortList/"), body: {'lid': lid});

    final jsonData = json.decode(response.body);

    if (jsonData['status'] == 'ok') {
      return List<Map<String, dynamic>>.from(jsonData['data']).map((Shortlist) {
        Shortlist['company_logo'] = Shortlist['company_logo'] != null
            ? imgUrl + Shortlist['company_logo']
            : null;
        return Shortlist;
      }).toList();
    } else {
      return [];
    }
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
          "SHORTLISTED SELECTIONS",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Branding Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(25, 10, 25, 40),
            decoration: const BoxDecoration(
              color: navyDark,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(50),
                bottomRight: Radius.circular(50),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Success Metrics", style: TextStyle(color: techBlue, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 5),
                const Text(
                  "Review companies that have advanced your profile to the next round.",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: fetchShortlists(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: techBlue));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.star_outline_rounded, size: 80, color: navyDark.withOpacity(0.05)),
                        const SizedBox(height: 15),
                        const Text("No Shortlists Yet", style: TextStyle(fontWeight: FontWeight.bold, color: navyDark)),
                      ],
                    ),
                  );
                }

                final Shortlists = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: Shortlists.length,
                  itemBuilder: (context, index) {
                    final Shortlist = Shortlists[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(color: navyDark.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8)),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                        leading: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            border: Border.all(color: techBlue.withOpacity(0.3), width: 1.5),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 30,
                            backgroundImage: Shortlist['company_logo'] != null
                                ? NetworkImage(Shortlist['company_logo'])
                                : null,
                            backgroundColor: bgLight,
                            child: Shortlist['company_logo'] == null
                                ? const Icon(Icons.business, color: navyDark)
                                : null,
                          ),
                        ),
                        title: Text(
                          Shortlist['position'] ?? 'N/A',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: navyDark),
                        ),
                        subtitle: Text(
                          Shortlist['company'] ?? 'Unknown Company',
                          style: const TextStyle(color: techBlue, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        trailing: const Icon(Icons.calendar_today_rounded, color: crimsonRed, size: 20),
                        onTap: () async {
                          final sh = await SharedPreferences.getInstance();
                          sh.setString('sid', Shortlist['sid'].toString());
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ViewInterviewSchedule()),
                          );
                        },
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

class ViewInterviewSchedule extends StatelessWidget {
  const ViewInterviewSchedule({super.key});

  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);
  static const Color bgLight = Color(0xFFF1F5F9);

  Future<Map<String, dynamic>?> fetchInterviewSchedule() async {
    final pref = await SharedPreferences.getInstance();
    final ip = pref.getString('url') ?? "";
    final lid = pref.getString('lid') ?? "";
    final sid = pref.getString('sid') ?? "";
    final imgUrl = pref.getString('img_url') ?? "";

    final response = await http.post(
      Uri.parse("$ip/ViewInterviewSchedule/"),
      body: {'lid': lid, 'sid': sid},
    );

    final jsonData = json.decode(response.body);

    if (jsonData['status'] == 'ok' && jsonData['data'] != null) {
      final interview = Map<String, dynamic>.from(jsonData['data']);
      interview['company_logo'] = interview['company_logo'] != null
          ? imgUrl + interview['company_logo']
          : null;
      return interview;
    } else {
      return null;
    }
  }

  Future<void> _launchURL(String? url) async {
    if (url == null || url.isEmpty) return;
    final String normalizedUrl = url.startsWith('http') ? url : 'https://$url';
    final Uri uri = Uri.parse(normalizedUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        backgroundColor: navyDark,
        elevation: 0,
        title: const Text("INTERVIEW INTEL",
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: fetchInterviewSchedule(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: techBlue));
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("Schedule Data Offline"));
          }

          final interview = snapshot.data!;

          return Column(
            children: [
              // Event Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 35),
                decoration: const BoxDecoration(
                  color: navyDark,
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.white,
                      backgroundImage: interview['company_logo'] != null ? NetworkImage(interview['company_logo']) : null,
                      child: interview['company_logo'] == null ? const Icon(Icons.business, size: 40) : null,
                    ),
                    const SizedBox(height: 15),
                    Text(interview['position'] ?? 'N/A',
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                    Text(interview['company'] ?? 'N/A',
                        style: const TextStyle(color: techBlue, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(25),
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: navyDark.withOpacity(0.05), blurRadius: 20)],
                  ),
                  child: Column(
                    children: [
                      _detailRow(Icons.video_camera_back_rounded, "Session Type", interview['type'] ?? 'N/A'),
                      _detailRow(Icons.calendar_month_rounded, "Date", interview['date'] ?? 'N/A'),
                      _detailRow(Icons.access_time_filled_rounded, "Time (IST)", interview['time'] ?? 'N/A'),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: () => _launchURL(interview['link']),
                          icon: const Icon(Icons.bolt_rounded, color: Colors.white),
                          label: const Text("JOIN INTERVIEW SESSION",
                              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: crimsonRed,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 8,
                            shadowColor: crimsonRed.withOpacity(0.4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: bgLight, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: techBlue, size: 20),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w900, letterSpacing: 1)),
              Text(value, style: const TextStyle(fontSize: 16, color: navyDark, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}