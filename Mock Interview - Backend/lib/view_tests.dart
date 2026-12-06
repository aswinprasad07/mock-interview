// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:intl/intl.dart';
//
// import 'attend_test.dart';
// import 'mock_interview.dart';
//
// class ViewTestsPage extends StatefulWidget {
//   const ViewTestsPage({super.key});
//
//   @override
//   State<ViewTestsPage> createState() => _ViewTestsPageState();
// }
//
// class _ViewTestsPageState extends State<ViewTestsPage> {
//   // Brand Identity Colors
//   static const Color navyDark = Color(0xFF0F172A);
//   static const Color crimsonRed = Color(0xFFDC2626);
//   static const Color techBlue = Color(0xFF38BDF8);
//   static const Color bgLight = Color(0xFFF1F5F9);
//
//   Future<List<Map<String, dynamic>>> fetchTests() async {
//     final pref = await SharedPreferences.getInstance();
//     final ip = pref.getString('url') ?? "";
//     final vid = pref.getString('vtid') ?? "";
//     final lid = pref.getString('lid') ?? "";
//
//     if (vid.isEmpty) {
//       Fluttertoast.showToast(msg: "Vacancy ID not found");
//       return [];
//     }
//
//     final response = await http.post(
//       Uri.parse("$ip/UserViewTest/"),
//       body: {
//         'vid': vid,
//         'lid': lid,
//       },
//     );
//
//     try {
//       final jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         return List<Map<String, dynamic>>.from(jsonData['data']);
//       } else {
//         Fluttertoast.showToast(msg: "No tests found");
//         return [];
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e");
//       return [];
//     }
//   }
//
//   String getTestStatus(String date, String startTime, String endTime, String st) {
//     try {
//       if (st == "0") {
//         return "attended";
//       }
//       final now = DateTime.now();
//       final dateFormat = DateFormat('yyyy-MM-dd');
//       final timeFormat = DateFormat('HH:mm:ss');
//
//       DateTime testDate = dateFormat.parse(date);
//       DateTime start = timeFormat.parse(startTime);
//       DateTime end = timeFormat.parse(endTime);
//
//       DateTime startDateTime = DateTime(
//         testDate.year, testDate.month, testDate.day,
//         start.hour, start.minute, start.second,
//       );
//
//       DateTime endDateTime = DateTime(
//         testDate.year, testDate.month, testDate.day,
//         end.hour, end.minute, end.second,
//       );
//
//       DateTime today = DateTime(now.year, now.month, now.day);
//       DateTime testDay = DateTime(testDate.year, testDate.month, testDate.day);
//
//       if (testDay.isBefore(today)) {
//         return "expired";
//       } else if (testDay.isAfter(today)) {
//         return "not_started";
//       } else {
//         if (now.isBefore(startDateTime)) {
//           return "not_started";
//         } else if (now.isAfter(endDateTime)) {
//           return "expired";
//         } else {
//           return "active";
//         }
//       }
//     } catch (e) {
//       return "invalid";
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: bgLight,
//       appBar: AppBar(
//         backgroundColor: navyDark,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: const Text(
//           "SKILL ASSESSMENTS",
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5),
//         ),
//         centerTitle: true,
//       ),
//       body: Column(
//         children: [
//           // Navy Branding Header
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.fromLTRB(25, 10, 25, 40),
//             decoration: const BoxDecoration(
//               color: navyDark,
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(40),
//                 bottomRight: Radius.circular(40),
//               ),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text("Evaluation Center", style: TextStyle(color: techBlue, fontWeight: FontWeight.bold, letterSpacing: 1)),
//                 const SizedBox(height: 5),
//                 const Text(
//                   "Complete the following assessments to qualify for the final interview.",
//                   style: TextStyle(color: Colors.white70, fontSize: 13),
//                 ),
//               ],
//             ),
//           ),
//
//           Expanded(
//             child: FutureBuilder<List<Map<String, dynamic>>>(
//               future: fetchTests(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator(color: techBlue));
//                 }
//
//                 if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.quiz_outlined, size: 80, color: navyDark.withOpacity(0.1)),
//                         const SizedBox(height: 15),
//                         const Text("No Assessments Scheduled", style: TextStyle(fontWeight: FontWeight.bold, color: navyDark)),
//                       ],
//                     ),
//                   );
//                 }
//
//                 final tests = snapshot.data!;
//
//                 return ListView.builder(
//                   padding: const EdgeInsets.all(20),
//                   itemCount: tests.length,
//                   itemBuilder: (context, index) {
//                     final t = tests[index];
//                     final status = getTestStatus(
//                       t['date'] ?? '',
//                       t['start_time'] ?? '',
//                       t['end_time'] ?? '',
//                       t['status'] ?? '',
//                     );
//
//                     String statusText;
//                     Color statusColor;
//                     IconData statusIcon;
//
//                     switch (status) {
//                       case 'active':
//                         statusText = "OPEN FOR TEST";
//                         statusColor = const Color(0xFF10B981);
//                         statusIcon = Icons.play_circle_fill_rounded;
//                         break;
//                       case 'attended':
//                         statusText = "ASSESSMENT COMPLETE";
//                         statusColor = techBlue;
//                         statusIcon = Icons.check_circle_rounded;
//                         break;
//                       case 'expired':
//                         statusText = "DEADLINE EXPIRED";
//                         statusColor = crimsonRed;
//                         statusIcon = Icons.lock_clock_rounded;
//                         break;
//                       case 'not_started':
//                         statusText = "UPCOMING SESSION";
//                         statusColor = const Color(0xFFF59E0B);
//                         statusIcon = Icons.update_rounded;
//                         break;
//                       default:
//                         statusText = "SYSTEM ERROR";
//                         statusColor = Colors.grey;
//                         statusIcon = Icons.error_outline;
//                     }
//
//                     return Container(
//                       margin: const EdgeInsets.only(bottom: 20),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(25),
//                         boxShadow: [
//                           BoxShadow(color: navyDark.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8)),
//                         ],
//                       ),
//                       child: Column(
//                         children: [
//                           // Header Bar
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
//                             decoration: BoxDecoration(
//                               color: statusColor.withOpacity(0.1),
//                               borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25)),
//                             ),
//                             child: Row(
//                               children: [
//                                 Icon(statusIcon, color: statusColor, size: 18),
//                                 const SizedBox(width: 8),
//                                 Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2)),
//                               ],
//                             ),
//                           ),
//
//                           Padding(
//                             padding: const EdgeInsets.all(20),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Text(t['test_name'] ?? 'Unnamed Test',
//                                               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: navyDark)),
//                                           const SizedBox(height: 4),
//                                           Text(t['test_type'] ?? 'N/A',
//                                               style: const TextStyle(color: techBlue, fontWeight: FontWeight.bold, fontSize: 13)),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 const Divider(height: 30),
//                                 _buildInfoRow(Icons.calendar_today_rounded, 'Session Date', _formatDate(t['date'] ?? '')),
//                                 const SizedBox(height: 12),
//                                 _buildInfoRow(Icons.access_time_filled_rounded, 'Access Window', '${_formatTime(t['start_time'])} - ${_formatTime(t['end_time'])}'),
//                                 const SizedBox(height: 25),
//
//                                 // Action Section
//                                 if (status == "active")
//                                   _buildActionButton(
//                                       "START ASSESSMENT NOW",
//                                       const Color(0xFF10B981),
//                                       Icons.rocket_launch_rounded,
//                                           () async {
//                                         SharedPreferences sh = await SharedPreferences.getInstance();
//                                         sh.setString('tid', t['tid'].toString() ?? "");
//                                         Fluttertoast.showToast(msg: "Initializing Assessment Module...");
//                                         Navigator.push(context, MaterialPageRoute(builder: (context)=>AttendExamPage(examId:t['tid'].toString())));
//                                       }
//                                   )
//                                 else if (status == "attended")
//                                   _buildActionButton(
//                                       t['mstatus'].toString() == '1' ? "START MOCK INTERVIEW" : "INTERVIEW COMPLETE",
//                                       t['mstatus'].toString() == '1' ? navyDark : Colors.grey,
//                                       Icons.mic_external_on_rounded,
//                                           () async {
//                                         if (t['mstatus'].toString() == '1') {
//                                           SharedPreferences sh = await SharedPreferences.getInstance();
//                                           sh.setString("vid", t['vid'].toString());
//                                           Fluttertoast.showToast(msg: "Initializing AI Voice Interview...");
//                                           Navigator.push(context, MaterialPageRoute(builder: (context)=>AttendInterviewNew(title: 'mock interview',)));
//                                         } else {
//                                           Fluttertoast.showToast(msg: "Attempt limit reached for this session.");
//                                         }
//                                       }
//                                   )
//                                 else
//                                   Container(
//                                     width: double.infinity,
//                                     padding: const EdgeInsets.all(15),
//                                     decoration: BoxDecoration(color: bgLight, borderRadius: BorderRadius.circular(15)),
//                                     child: Center(
//                                       child: Text(status == "expired" ? "ENTRY FORBIDDEN" : "AWAITING SESSION START",
//                                           style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.grey, fontSize: 12, letterSpacing: 1)),
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildActionButton(String label, Color color, IconData icon, VoidCallback onTap) {
//     return SizedBox(
//       width: double.infinity,
//       height: 55,
//       child: ElevatedButton.icon(
//         onPressed: onTap,
//         icon: Icon(icon, size: 18, color: Colors.white),
//         label: Text(label, style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1)),
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//           elevation: 0,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Row(
//       children: [
//         Icon(icon, color: techBlue, size: 16),
//         const SizedBox(width: 10),
//         Text("$label: ", style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
//         Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: navyDark))),
//       ],
//     );
//   }
//
//   String _formatDate(String date) {
//     try {
//       final parsedDate = DateFormat('yyyy-MM-dd').parse(date);
//       return DateFormat('dd MMMM, yyyy').format(parsedDate);
//     } catch (e) { return date; }
//   }
//
//   String _formatTime(String? time) {
//     if (time == null) return 'N/A';
//     try {
//       final parsedTime = DateFormat('HH:mm:ss').parse(time);
//       return DateFormat('h:mm a').format(parsedTime);
//     } catch (e) { return time; }
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

// Ensure these imports match your project structure
import 'attend_test.dart';
import 'mock_interview.dart';

class ViewTestsPage extends StatefulWidget {
  const ViewTestsPage({super.key});

  @override
  State<ViewTestsPage> createState() => _ViewTestsPageState();
}

class _ViewTestsPageState extends State<ViewTestsPage> {
  // Brand Identity Colors
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);
  static const Color bgLight = Color(0xFFF1F5F9);

  Future<List<Map<String, dynamic>>> fetchTests() async {
    final pref = await SharedPreferences.getInstance();
    final ip = pref.getString('url') ?? "";
    final vid = pref.getString('vtid') ?? "";
    final lid = pref.getString('lid') ?? "";

    final response = await http.post(
      Uri.parse("$ip/UserViewTest/"),
      body: {'vid': vid, 'lid': lid},
    );

    try {
      final jsonData = json.decode(response.body);
      if (jsonData['status'] == 'ok') {
        return List<Map<String, dynamic>>.from(jsonData['data']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  String getTestStatus(String date, String startTime, String endTime, String st) {
    try {
      if (st == "0") return "attended";
      final now = DateTime.now();
      final dateFormat = DateFormat('yyyy-MM-dd');
      final timeFormat = DateFormat('HH:mm:ss');

      DateTime testDate = dateFormat.parse(date);
      DateTime start = timeFormat.parse(startTime);
      DateTime end = timeFormat.parse(endTime);

      DateTime startDateTime = DateTime(testDate.year, testDate.month, testDate.day, start.hour, start.minute, start.second);
      DateTime endDateTime = DateTime(testDate.year, testDate.month, testDate.day, end.hour, end.minute, end.second);

      if (DateTime(testDate.year, testDate.month, testDate.day).isBefore(DateTime(now.year, now.month, now.day))) return "expired";
      if (now.isBefore(startDateTime)) return "not_started";
      if (now.isAfter(endDateTime)) return "expired";
      return "active";
    } catch (e) { return "invalid"; }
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
        title: const Text("SKILL ASSESSMENTS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(25, 10, 25, 40),
            decoration: const BoxDecoration(color: navyDark, borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40))),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Evaluation Center", style: TextStyle(color: techBlue, fontWeight: FontWeight.bold, letterSpacing: 1)),
                SizedBox(height: 5),
                Text("Complete the following assessments to qualify for the final interview.", style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: fetchTests(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: techBlue));
                if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("No Assessments Found"));

                final tests = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: tests.length,
                  itemBuilder: (context, index) {
                    final t = tests[index];
                    final status = getTestStatus(t['date'] ?? '', t['start_time'] ?? '', t['end_time'] ?? '', t['status'] ?? '');

                    String statusText; Color statusColor; IconData statusIcon;
                    switch (status) {
                      case 'active': statusText = "OPEN FOR TEST"; statusColor = const Color(0xFF10B981); statusIcon = Icons.play_circle_fill_rounded; break;
                      case 'attended': statusText = "ASSESSMENT COMPLETE"; statusColor = techBlue; statusIcon = Icons.check_circle_rounded; break;
                      case 'expired': statusText = "DEADLINE EXPIRED"; statusColor = crimsonRed; statusIcon = Icons.lock_clock_rounded; break;
                      default: statusText = "UPCOMING SESSION"; statusColor = const Color(0xFFF59E0B); statusIcon = Icons.update_rounded;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: navyDark.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))]),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25))),
                            child: Row(children: [Icon(statusIcon, color: statusColor, size: 18), const SizedBox(width: 8), Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2))]),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t['test_name'] ?? 'Unnamed Test', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: navyDark)),
                                const Divider(height: 30),
                                _buildInfoRow(Icons.calendar_today_rounded, 'Date', t['date']),
                                const SizedBox(height: 25),
                                if (status == "active")
                                  _buildActionButton("START ASSESSMENT", const Color(0xFF10B981), Icons.rocket_launch_rounded, () {
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => AttendExamPage(examId: t['tid'].toString())));
                                  })
                                else if (status == "attended")
                                  _buildActionButton(
                                      t['mstatus'].toString() == '1' ? "START MOCK INTERVIEW" : "VIEW MY EVALUATION",
                                      t['mstatus'].toString() == '1' ? navyDark : techBlue,
                                      t['mstatus'].toString() == '1' ? Icons.mic_external_on_rounded : Icons.analytics_rounded,
                                          () async {
                                        SharedPreferences sh = await SharedPreferences.getInstance();
                                        if (t['mstatus'].toString() == '1') {
                                          sh.setString("vid", t['vid'].toString());
                                          Navigator.push(context, MaterialPageRoute(builder: (context) => AttendInterviewNew(title: 'mock interview')));
                                        } else {
                                          Navigator.push(context, MaterialPageRoute(builder: (context) => EvaluationResultPage(vid: t['vid'].toString())));
                                        }
                                      }
                                  )
                                else
                                  _buildDisabledInfo(status == "expired" ? "ENTRY FORBIDDEN" : "AWAITING SESSION"),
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

  Widget _buildActionButton(String label, Color color, IconData icon, VoidCallback onTap) {
    return SizedBox(width: double.infinity, height: 55, child: ElevatedButton.icon(onPressed: onTap, icon: Icon(icon, size: 18, color: Colors.white), label: Text(label, style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1)), style: ElevatedButton.styleFrom(backgroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)))));
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(children: [Icon(icon, color: techBlue, size: 16), const SizedBox(width: 10), Text("$label: ", style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)), Expanded(child: Text(value ?? 'N/A', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: navyDark)))]);
  }

  Widget _buildDisabledInfo(String text) {
    return Container(width: double.infinity, padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: bgLight, borderRadius: BorderRadius.circular(15)), child: Center(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.grey, fontSize: 12))));
  }
}

// --- EVALUATION RESULT PAGE ---

class EvaluationResultPage extends StatefulWidget {
  final String vid;
  const EvaluationResultPage({super.key, required this.vid});

  @override
  State<EvaluationResultPage> createState() => _EvaluationResultPageState();
}

class _EvaluationResultPageState extends State<EvaluationResultPage> {
  bool isLoading = true;
  Map<String, dynamic>? report;

  @override
  void initState() {
    super.initState();
    loadEvaluation();
  }

  Future<void> loadEvaluation() async {
    final pref = await SharedPreferences.getInstance();
    final ip = pref.getString('url') ?? "";
    final lid = pref.getString('lid') ?? "";
    final cid = pref.getString('cid') ?? ""; // Ensure cid is saved during candidate login

    final response = await http.post(
      Uri.parse("$ip/MyMockValuation/"),
      body: {'vid': widget.vid, 'lid': lid},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        setState(() { report = data; isLoading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final finalVal = report!['final_valuation'];

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text("EVALUATION DOSSIER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Percentage Circle
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(30)),
              child: Column(
                children: [
                  Text("${finalVal['percentage']}%", style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w900, color: Color(0xFF38BDF8))),
                  Text(finalVal['result'].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  const Divider(color: Colors.white10, height: 40),
                  _buildResultRow("DECISION", finalVal['decision'], finalVal['decision'] == "Shortlisted" ? Colors.green : Colors.orange),
                  const SizedBox(height: 20),
                  Text(finalVal['suggestion'], textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60, fontSize: 12, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
            const SizedBox(height: 25),
            _buildSectionCard("TECHNICAL SCORE", report!['test']['score'], report!['test']['total'], Icons.code),
            const SizedBox(height: 15),
            _buildSectionCard("INTERVIEW SCORE", report!['mock_interview']['score'], report!['mock_interview']['total'], Icons.mic),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, Color color) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: Colors.white38, fontWeight: FontWeight.bold, fontSize: 10)),
      Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
    ]);
  }

  Widget _buildSectionCard(String title, dynamic score, dynamic total, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF38BDF8)),
          const SizedBox(width: 15),
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)))),
          Text("$score / $total", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFFDC2626))),
        ],
      ),
    );
  }
}