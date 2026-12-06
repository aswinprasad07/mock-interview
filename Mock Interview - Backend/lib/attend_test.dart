// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:fluttertoast/fluttertoast.dart';
//
// import 'View Applied Vacancy.dart';
//
// class AttendExamPage extends StatefulWidget {
//   final String examId;
//
//   const AttendExamPage({Key? key, required this.examId}) : super(key: key);
//
//   @override
//   State<AttendExamPage> createState() => _AttendExamPageState();
// }
//
// class _AttendExamPageState extends State<AttendExamPage> {
//   // Brand Identity Colors
//   static const Color navyDark = Color(0xFF0F172A);
//   static const Color crimsonRed = Color(0xFFDC2626);
//   static const Color techBlue = Color(0xFF38BDF8);
//   static const Color bgLight = Color(0xFFF1F5F9);
//
//   List<Map<String, dynamic>> questions = [];
//   int currentQuestionIndex = 0;
//   bool isLoading = true;
//   Map<int, String> selectedAnswers = {};
//   Map<int, bool> savedAnswers = {};
//   bool _isSaving = false;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchQuestions();
//   }
//
//   Future<void> fetchQuestions() async {
//     final prefs = await SharedPreferences.getInstance();
//     final baseUrl = prefs.getString("url");
//     if (baseUrl == null) return;
//
//     final url = Uri.parse('$baseUrl/UserViewQuestions/');
//     try {
//       final response = await http.post(url, body: {'tid': widget.examId});
//       final data = json.decode(response.body);
//       if (response.statusCode == 200 && data['status'] == 'ok') {
//         setState(() {
//           questions = List<Map<String, dynamic>>.from(data['data']);
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       showError("Connection failed");
//     }
//   }
//
//   Future<void> saveAnswerToBackend(int questionId, String selectedOption) async {
//     setState(() => _isSaving = true);
//     final prefs = await SharedPreferences.getInstance();
//     final lid = prefs.getString("lid");
//     final baseUrl = prefs.getString("url");
//
//     final url = Uri.parse('$baseUrl/UserTestMarkPost/');
//     try {
//       final response = await http.post(url, body: {
//         'lid': lid,
//         'qid': questionId.toString(),
//         'answer': selectedOption,
//       });
//
//       final data = json.decode(response.body);
//       if (data['status'] == 'ok') {
//         setState(() {
//           savedAnswers[currentQuestionIndex] = true;
//           if (currentQuestionIndex < questions.length - 1) {
//             currentQuestionIndex++;
//           } else {
//             onFinishExam();
//             Navigator.push(context, MaterialPageRoute(builder: (context)=>ApplicationStatus()));
//
//           }
//         });
//         Fluttertoast.showToast(msg: "Data Logged", backgroundColor: Colors.green);
//       }
//     } catch (e) {
//       showError("Sync Error");
//     } finally {
//       setState(() => _isSaving = false);
//     }
//   }
//
//   void showError(String msg) {
//     Fluttertoast.showToast(msg: msg, backgroundColor: crimsonRed);
//   }
//
//   Future<void> onFinishExam() async {
//     final selected = selectedAnswers[currentQuestionIndex];
//     if (selected != null && !savedAnswers.containsKey(currentQuestionIndex)) {
//       await saveAnswerToBackend(questions[currentQuestionIndex]['qid'], selected);
//       return;
//     }
//     Fluttertoast.showToast(msg: "Assessment Transmitted", backgroundColor: Colors.green);
//     Navigator.pop(context);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final currentQuestion = questions.isNotEmpty && currentQuestionIndex < questions.length
//         ? questions[currentQuestionIndex]
//         : null;
//
//     return Scaffold(
//       backgroundColor: bgLight,
//       appBar: AppBar(
//         backgroundColor: navyDark,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.close_rounded, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           "SECURE ASSESSMENT ${currentQuestionIndex + 1}/${questions.length}",
//           style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.2),
//         ),
//         centerTitle: true,
//       ),
//       body: Column(
//         children: [
//           // Navy Progress Header
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.fromLTRB(25, 10, 25, 30),
//             decoration: const BoxDecoration(
//               color: navyDark,
//               borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
//             ),
//             child: Column(
//               children: [
//                 LinearProgressIndicator(
//                   value: questions.isEmpty ? 0 : (currentQuestionIndex + 1) / questions.length,
//                   backgroundColor: Colors.white10,
//                   valueColor: const AlwaysStoppedAnimation<Color>(techBlue),
//                   minHeight: 8,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 const SizedBox(height: 15),
//                 const Text("STRICT EXAMINATION MODE", style: TextStyle(color: techBlue, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 2)),
//               ],
//             ),
//           ),
//
//           Expanded(
//             child: isLoading
//                 ? const Center(child: CircularProgressIndicator(color: techBlue))
//                 : ListView(
//               padding: const EdgeInsets.all(20),
//               physics: const BouncingScrollPhysics(),
//               children: [
//                 if (currentQuestion != null) ...[
//                   _buildQuestionCard(currentQuestion),
//                   const SizedBox(height: 30),
//                   _buildNavigationControls(currentQuestion['qid']),
//                 ]
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildQuestionCard(Map<String, dynamic> q) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(25),
//         boxShadow: [BoxShadow(color: navyDark.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: navyDark.withOpacity(0.03),
//               borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25)),
//             ),
//             child: Row(
//               children: [
//                 const Icon(Icons.terminal_rounded, color: techBlue, size: 20),
//                 const SizedBox(width: 10),
//                 Text("QUERY_${currentQuestionIndex + 1}", style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.grey, fontSize: 12, letterSpacing: 1.5)),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(25),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(q['question'] ?? 'N/A', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: navyDark, height: 1.4)),
//                 const SizedBox(height: 30),
//                 ...['A', 'B', 'C', 'D'].asMap().entries.map((entry) {
//                   final option = entry.value;
//                   final text = q['option${entry.key + 1}'] ?? 'N/A';
//                   bool isSelected = selectedAnswers[currentQuestionIndex] == option;
//                   bool isLocked =false;// savedAnswers.containsKey(currentQuestionIndex);
//
//                   return GestureDetector(
//                     onTap: isLocked ? null : () => setState(() => selectedAnswers[currentQuestionIndex] = option),
//                     child: Container(
//                       margin: const EdgeInsets.only(bottom: 12),
//                       padding: const EdgeInsets.all(18),
//                       decoration: BoxDecoration(
//                         color: isSelected ? (isLocked ? Colors.green.withOpacity(0.1) : techBlue.withOpacity(0.1)) : Colors.white,
//                         borderRadius: BorderRadius.circular(15),
//                         border: Border.all(color: isSelected ? (isLocked ? Colors.green : techBlue) : Colors.grey.shade200, width: 2),
//                       ),
//                       child: Row(
//                         children: [
//                           CircleAvatar(
//                             radius: 14,
//                             backgroundColor: isSelected ? (isLocked ? Colors.green : techBlue) : Colors.grey.shade100,
//                             child: Text(option, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
//                           ),
//                           const SizedBox(width: 15),
//                           Expanded(child: Text(text, style: TextStyle(color: navyDark, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal))),
//                           if (isLocked && isSelected) const Icon(Icons.check_circle, color: Colors.green, size: 20),
//                         ],
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildNavigationControls(int qid) {
//     bool isLast = currentQuestionIndex == questions.length - 1;
//     bool isSaved = savedAnswers.containsKey(currentQuestionIndex);
//
//     return Column(
//       children: [
//         // if (!isSaved)
//           SizedBox(
//             width: double.infinity,
//             height: 55,
//             child: ElevatedButton(
//               onPressed: _isSaving ? null : () {
//                 final sel = selectedAnswers[currentQuestionIndex];
//                 if (sel == null) {
//                   showError("Selection Required");
//                   return;
//                 }
//                 saveAnswerToBackend(qid, sel);
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                 elevation: 0,
//               ),
//               child: _isSaving
//                   ? const CircularProgressIndicator(color: Colors.white)
//                   : const Text("LOCK ANSWER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
//             ),
//           ),
//         const SizedBox(height: 15),
//         Row(
//           children: [
//             if (currentQuestionIndex > 0)
//               Expanded(
//                 child: OutlinedButton(
//                   onPressed: () => setState(() => currentQuestionIndex--),
//                   style: OutlinedButton.styleFrom(
//                     side: const BorderSide(color: navyDark),
//                     padding: const EdgeInsets.symmetric(vertical: 15),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                   ),
//                   child: const Text("PREVIOUS", style: TextStyle(color: navyDark, fontWeight: FontWeight.bold)),
//                 ),
//               ),
//             if (currentQuestionIndex > 0) const SizedBox(width: 15),
//             Expanded(
//               child: ElevatedButton(
//                 onPressed: isLast ? onFinishExam : () {
//                   if (!isSaved) {
//                     showError("Please lock your answer first");
//                     return;
//                   }
//                   setState(() => currentQuestionIndex++);
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: isLast ? crimsonRed : navyDark,
//                   padding: const EdgeInsets.symmetric(vertical: 15),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                 ),
//                 child: Text(isLast ? "TERMINATE SESSION" : "NEXT QUERY", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }


import 'dart:convert';
import 'dart:async'; // 1. Added Timer import
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'View Applied Vacancy.dart';

class AttendExamPage extends StatefulWidget {
  final String examId;

  const AttendExamPage({Key? key, required this.examId}) : super(key: key);

  @override
  State<AttendExamPage> createState() => _AttendExamPageState();
}

class _AttendExamPageState extends State<AttendExamPage> {
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);
  static const Color bgLight = Color(0xFFF1F5F9);

  List<Map<String, dynamic>> questions = [];
  int currentQuestionIndex = 0;
  bool isLoading = true;
  Map<int, String> selectedAnswers = {};
  Map<int, bool> savedAnswers = {};
  bool _isSaving = false;

  // Timer variables
  Timer? _timer;
  int _start = 300; // 5 minutes in seconds

  @override
  void initState() {
    super.initState();
    fetchQuestions();
    startTimer(); // 2. Initialize timer
  }

  @override
  void dispose() {
    _timer?.cancel(); // 3. Cancel timer on dispose
    super.dispose();
  }

  // 4. Timer Logic
  void startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_start == 0) {
        setState(() {
          timer.cancel();
        });
        showError("Time Expired! Submitting...");
        onFinishExam(); // Auto-exit/submit
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  // Helper to format seconds into MM:SS
  String get timerText {
    int minutes = _start ~/ 60;
    int seconds = _start % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> fetchQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final baseUrl = prefs.getString("url");
    if (baseUrl == null) return;

    final url = Uri.parse('$baseUrl/UserViewQuestions/');
    try {
      final response = await http.post(url, body: {'tid': widget.examId});
      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['status'] == 'ok') {
        setState(() {
          questions = List<Map<String, dynamic>>.from(data['data']);
          isLoading = false;
        });
      }
    } catch (e) {
      showError("Connection failed");
    }
  }

  Future<void> saveAnswerToBackend(int questionId, String selectedOption) async {
    setState(() => _isSaving = true);
    final prefs = await SharedPreferences.getInstance();
    final lid = prefs.getString("lid");
    final baseUrl = prefs.getString("url");

    final url = Uri.parse('$baseUrl/UserTestMarkPost/');
    try {
      final response = await http.post(url, body: {
        'lid': lid,
        'qid': questionId.toString(),
        'answer': selectedOption,
      });

      final data = json.decode(response.body);
      if (data['status'] == 'ok') {
        setState(() {
          savedAnswers[currentQuestionIndex] = true;
          if (currentQuestionIndex < questions.length - 1) {
            currentQuestionIndex++;
          } else {
            onFinishExam();
          }
        });
        Fluttertoast.showToast(msg: "Data Logged", backgroundColor: Colors.green);
      }
    } catch (e) {
      showError("Sync Error");
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void showError(String msg) {
    Fluttertoast.showToast(msg: msg, backgroundColor: crimsonRed);
  }

  Future<void> onFinishExam() async {
    _timer?.cancel(); // Stop timer if finishing manually
    final selected = selectedAnswers[currentQuestionIndex];
    if (selected != null && !savedAnswers.containsKey(currentQuestionIndex)) {
      await saveAnswerToBackend(questions[currentQuestionIndex]['qid'], selected);
    }
    Fluttertoast.showToast(msg: "Assessment Transmitted", backgroundColor: Colors.green);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>ApplicationStatus()));
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions.isNotEmpty && currentQuestionIndex < questions.length
        ? questions[currentQuestionIndex]
        : null;

    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        backgroundColor: navyDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "SECURE ASSESSMENT ${currentQuestionIndex + 1}/${questions.length}",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.2),
        ),
        centerTitle: true,
        // 5. Added Timer to AppBar actions
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 15),
              child: Text(
                timerText,
                style: TextStyle(
                    color: _start < 60 ? crimsonRed : techBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    fontFamily: 'Courier'
                ),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(25, 10, 25, 30),
            decoration: const BoxDecoration(
              color: navyDark,
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
            ),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: questions.isEmpty ? 0 : (currentQuestionIndex + 1) / questions.length,
                  backgroundColor: Colors.white10,
                  valueColor: const AlwaysStoppedAnimation<Color>(techBlue),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 15),
                const Text("STRICT EXAMINATION MODE", style: TextStyle(color: techBlue, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 2)),
              ],
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: techBlue))
                : ListView(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              children: [
                if (currentQuestion != null) ...[
                  _buildQuestionCard(currentQuestion),
                  const SizedBox(height: 30),
                  _buildNavigationControls(currentQuestion['qid']),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> q) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: navyDark.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navyDark.withOpacity(0.03),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25)),
            ),
            child: Row(
              children: [
                const Icon(Icons.terminal_rounded, color: techBlue, size: 20),
                const SizedBox(width: 10),
                Text("QUERY_${currentQuestionIndex + 1}", style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.grey, fontSize: 12, letterSpacing: 1.5)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(q['question'] ?? 'N/A', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: navyDark, height: 1.4)),
                const SizedBox(height: 30),
                ...['A', 'B', 'C', 'D'].asMap().entries.map((entry) {
                  final option = entry.value;
                  final text = q['option${entry.key + 1}'] ?? 'N/A';
                  bool isSelected = selectedAnswers[currentQuestionIndex] == option;
                  bool isLocked = false;

                  return GestureDetector(
                    onTap: isLocked ? null : () => setState(() => selectedAnswers[currentQuestionIndex] = option),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isSelected ? techBlue.withOpacity(0.1) : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: isSelected ? techBlue : Colors.grey.shade200, width: 2),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: isSelected ? techBlue : Colors.grey.shade100,
                            child: Text(option, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 15),
                          Expanded(child: Text(text, style: TextStyle(color: navyDark, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal))),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationControls(int qid) {
    bool isLast = currentQuestionIndex == questions.length - 1;
    bool isSaved = savedAnswers.containsKey(currentQuestionIndex);

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: _isSaving ? null : () {
              final sel = selectedAnswers[currentQuestionIndex];
              if (sel == null) {
                showError("Selection Required");
                return;
              }
              saveAnswerToBackend(qid, sel);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 0,
            ),
            child: _isSaving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("LOCK ANSWER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            if (currentQuestionIndex > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => currentQuestionIndex--),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: navyDark),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text("PREVIOUS", style: TextStyle(color: navyDark, fontWeight: FontWeight.bold)),
                ),
              ),
            if (currentQuestionIndex > 0) const SizedBox(width: 15),
            Expanded(
              child: ElevatedButton(
                onPressed: isLast ? onFinishExam : () {
                  if (!isSaved) {
                    showError("Please lock your answer first");
                    return;
                  }
                  setState(() => currentQuestionIndex++);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLast ? crimsonRed : navyDark,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(isLast ? "TERMINATE SESSION" : "NEXT QUERY", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}