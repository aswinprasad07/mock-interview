// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:camera/camera.dart';
// import 'package:speech_to_text/speech_to_text.dart' as stt;
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
// import 'home.dart';
//
// class AttendInterviewNew extends StatefulWidget {
//   const AttendInterviewNew({super.key, required this.title});
//
//   final String title;
//
//   @override
//   State<AttendInterviewNew> createState() => _AttendInterviewNewState();
// }
//
// class _AttendInterviewNewState extends State<AttendInterviewNew> with TickerProviderStateMixin {
//   // Futuristic Color Palette
//   static const Color deepSpace = Color(0xFF0A0E27);
//   static const Color neonCyan = Color(0xFF00F0FF);
//   static const Color neonPurple = Color(0xFF9D4EDD);
//   static const Color hologramGreen = Color(0xFF39FF14);
//   static const Color warningOrange = Color(0xFFFF6B35);
//
//   late CameraController _controller;
//   late List<CameraDescription> cameras;
//   late AnimationController _pulseController;
//   late AnimationController _waveController;
//   late Animation<double> _pulseAnimation;
//
//   stt.SpeechToText _speech = stt.SpeechToText();
//   bool _isListening = false;
//   String _spokenText = "";
//   FlutterTts _flutterTts = FlutterTts();
//   bool _isSpeaking = false;
//   late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
//
//   final FaceDetector _faceDetector = FaceDetector(
//     options: FaceDetectorOptions(
//       enableContours: true,
//       enableClassification: true,
//     ),
//   );
//   List<Face> _detectedFaces = [];
//   bool _isSubmitting = false;
//   bool _isDetecting = false;
//
//   TextEditingController addanswer = TextEditingController();
//   List id_ = [], questions_ = [], answers_ = [], CATEGORY_ = [];
//   int index = 0;
//   bool _cameraInitialized = false;
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Pulse animation for robot
//     _pulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2000),
//     )..repeat(reverse: true);
//
//     _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
//       CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
//     );
//
//     // Wave animation for voice
//     _waveController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 800),
//     )..repeat();
//
//     initializeCamera();
//     getData();
//     _initializeSpeechRecognizer();
//     _initializeNotifications();
//     _initializeTts();
//     _startFaceDetection();
//   }
//
//   void _startFaceDetection() {
//     // Detect faces periodically
//     Future.delayed(const Duration(milliseconds: 1000), () {
//       if (mounted && _cameraInitialized && !_isDetecting) {
//         _detectFaces();
//         _startFaceDetection();
//       }
//     });
//   }
//
//   Future<void> _detectFaces() async {
//     if (!_controller.value.isInitialized || _isDetecting) {
//       return;
//     }
//
//     _isDetecting = true;
//
//     try {
//       final image = await _controller.takePicture();
//       final inputImage = InputImage.fromFilePath(image.path);
//       final faces = await _faceDetector.processImage(inputImage);
//
//       if (mounted) {
//         setState(() {
//           _detectedFaces = faces;
//         });
//       }
//     } catch (e) {
//       // Silently handle errors
//     } finally {
//       _isDetecting = false;
//     }
//   }
//
//   // --- LOGIC METHODS (Unchanged) ---
//   Future<void> initializeCamera() async {
//     try {
//       cameras = await availableCameras();
//       _controller = CameraController(cameras[1], ResolutionPreset.medium);
//       await _controller.initialize();
//       if (mounted) setState(() => _cameraInitialized = true);
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Camera error: $e");
//     }
//   }
//
//   Future<void> _initializeSpeechRecognizer() async {
//     bool available = await _speech.initialize();
//     if (!available) Fluttertoast.showToast(msg: "Speech recognition unavailable.");
//   }
//
//   Future<void> _initializeTts() async {
//     await _flutterTts.setLanguage("en-US");
//     await _flutterTts.setSpeechRate(0.5);
//     _flutterTts.setStartHandler(() => setState(() => _isSpeaking = true));
//     _flutterTts.setCompletionHandler(() => setState(() => _isSpeaking = false));
//   }
//
//   Future<void> _speakQuestion() async {
//     if (questions_.isNotEmpty && index < questions_.length) {
//       if (_isSpeaking) await _flutterTts.stop();
//       else await _flutterTts.speak(questions_[index]);
//     }
//   }
//
//   Future<void> _initializeNotifications() async {
//     _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
//     const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
//     await _flutterLocalNotificationsPlugin.initialize(const InitializationSettings(android: initializationSettingsAndroid));
//   }
//
//   Future<void> showNotification(String message) async {
//     const AndroidNotificationDetails androidDetails = AndroidNotificationDetails('interview_channel', 'Interview', importance: Importance.high, priority: Priority.high);
//     await _flutterLocalNotificationsPlugin.show(0, 'Response', message, const NotificationDetails(android: androidDetails));
//   }
//
//   void _startListening() async {
//     if (!_isListening) {
//       await _flutterTts.stop();
//       bool available = await _speech.listen(onResult: (result) {
//         setState(() {
//           _spokenText = result.recognizedWords;
//           addanswer.text = _spokenText;
//         });
//       });
//       if (available) setState(() => _isListening = true);
//     }
//   }
//
//   void _stopListening() async {
//     _speech.stop();
//     setState(() => _isListening = false);
//   }
//
//   void getData() async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = '${sh.getString('url')}/userviewquestion/';
//       final response = await http.post(Uri.parse(url), body: {'vid': sh.getString('vid').toString()});
//
//       if (response.statusCode == 200) {
//         var body = jsonDecode(response.body);
//         if (body['status'] == 'ok') {
//           var data = body['data'];
//           setState(() {
//             id_ = data.map((e) => e['id'].toString()).toList();
//             questions_ = data.map((e) => e['question'].toString()).toList();
//             answers_ = data.map((e) => e['answer'].toString()).toList();
//           });
//           if (questions_.isNotEmpty) Future.delayed(const Duration(seconds: 1), () => _speakQuestion());
//         }
//       }
//     } catch (e) { Fluttertoast.showToast(msg: e.toString()); }
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     _speech.stop();
//     _flutterTts.stop();
//     _pulseController.dispose();
//     _waveController.dispose();
//     _faceDetector.close();
//     super.dispose();
//   }
//
//   // --- UI BUILDING ---
//
//   @override
//   Widget build(BuildContext context) {
//     return
//       Scaffold(
//       backgroundColor: deepSpace,
//       body:
//       SafeArea(
//         child: questions_.isEmpty ? _buildLoadingScreen() : Stack(
//           children: [
//             // Animated Background
//             _buildAnimatedBackground(),
//
//             // Camera (Smaller, Circular in Corner)
//             if (_cameraInitialized) _buildCameraPreview(),
//
//             // Main Content
//             Positioned.fill(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   children: [
//                     _buildStatusBar(),
//                     const SizedBox(height: 30),
//                     _buildRobotAvatar(),
//                     const SizedBox(height: 30),
//                     _buildQuestionBubble(),
//                     const Spacer(),
//                     _buildResponseArea(),
//                     const SizedBox(height: 20),
//                     _buildControlButtons(),
//                     const SizedBox(height: 10),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLoadingScreen() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(color: neonCyan),
//           const SizedBox(height: 20),
//           Text(
//             "Initializing AI Interviewer...",
//             style: TextStyle(color: neonCyan, fontSize: 16, fontWeight: FontWeight.w600),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAnimatedBackground() {
//     return Positioned.fill(
//       child: Container(
//         decoration: BoxDecoration(
//           gradient: RadialGradient(
//             center: Alignment.topCenter,
//             radius: 1.5,
//             colors: [
//               neonPurple.withOpacity(0.1),
//               deepSpace,
//               deepSpace,
//             ],
//           ),
//         ),
//         child: CustomPaint(
//           painter: GridPainter(color: neonCyan.withOpacity(0.05)),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCameraPreview() {
//     return Positioned(
//       bottom: 590,
//       right: 20,
//       child: Container(
//         width: 120,
//         height: 120,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           border: Border.all(color: neonCyan, width: 2),
//           boxShadow: [
//             BoxShadow(color: neonCyan.withOpacity(0.5), blurRadius: 20, spreadRadius: 2),
//           ],
//         ),
//         child: ClipOval(
//           child: Stack(
//             children: [
//               CameraPreview(_controller),
//               // Face detection overlay
//               if (_detectedFaces.isNotEmpty)
//                 CustomPaint(
//                   painter: FaceDetectorPainter(
//                     faces: _detectedFaces,
//                     imageSize: Size(
//                       _controller.value.previewSize!.height,
//                       _controller.value.previewSize!.width,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatusBar() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Row(
//           children: [
//             Container(
//               width: 8,
//               height: 8,
//               decoration: BoxDecoration(
//                 color: hologramGreen,
//                 shape: BoxShape.circle,
//                 boxShadow: [BoxShadow(color: hologramGreen, blurRadius: 8)],
//               ),
//             ),
//             const SizedBox(width: 8),
//             Text(
//               "AI ACTIVE",
//               style: TextStyle(color: hologramGreen, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5),
//             ),
//           ],
//         ),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//           decoration: BoxDecoration(
//             color: neonCyan.withOpacity(0.15),
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: neonCyan.withOpacity(0.5)),
//           ),
//           child: Text(
//             "QUESTION ${index + 1}/${questions_.length}",
//             style: TextStyle(color: neonCyan, fontSize: 11, fontWeight: FontWeight.bold),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildRobotAvatar() {
//     return ScaleTransition(
//       scale: _pulseAnimation,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           // Outer glow rings
//           if (_isSpeaking) ...[
//             _buildGlowRing(120, neonCyan.withOpacity(0.3)),
//             _buildGlowRing(100, neonCyan.withOpacity(0.5)),
//           ],
//
//           // Robot Head
//           Container(
//             width: 80,
//             height: 80,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [neonCyan.withOpacity(0.8), neonPurple.withOpacity(0.8)],
//               ),
//               boxShadow: [
//                 BoxShadow(color: neonCyan.withOpacity(0.6), blurRadius: 30, spreadRadius: 5),
//               ],
//             ),
//             child: Stack(
//               alignment: Alignment.center,
//               children: [
//                 // Robot Eyes
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     _buildEye(),
//                     const SizedBox(width: 16),
//                     _buildEye(),
//                   ],
//                 ),
//
//                 // Voice indicator
//                 if (_isSpeaking)
//                   Positioned(
//                     bottom: 15,
//                     child: _buildVoiceWave(),
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildGlowRing(double size, Color color) {
//     return AnimatedBuilder(
//       animation: _waveController,
//       builder: (context, child) {
//         return Container(
//           width: size + (_waveController.value * 20),
//           height: size + (_waveController.value * 20),
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             border: Border.all(
//               color: color.withOpacity(1 - _waveController.value),
//               width: 2,
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildEye() {
//     return Container(
//       width: 8,
//       height: 8,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         shape: BoxShape.circle,
//         boxShadow: [BoxShadow(color: Colors.white, blurRadius: 4)],
//       ),
//     );
//   }
//
//   Widget _buildVoiceWave() {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: List.generate(5, (i) {
//         return AnimatedBuilder(
//           animation: _waveController,
//           builder: (context, child) {
//             double delay = i * 0.2;
//             double value = ((_waveController.value + delay) % 1.0);
//             return Container(
//               width: 2,
//               height: 3 + (value * 6),
//               margin: const EdgeInsets.symmetric(horizontal: 1),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             );
//           },
//         );
//       }),
//     );
//   }
//
//   Widget _buildQuestionBubble() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: deepSpace.withOpacity(0.8),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: neonCyan.withOpacity(0.3), width: 1),
//         boxShadow: [
//           BoxShadow(color: neonCyan.withOpacity(0.2), blurRadius: 20, spreadRadius: 1),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.psychology_rounded, color: neonPurple, size: 18),
//               const SizedBox(width: 8),
//               Text(
//                 "AI INQUIRY",
//                 style: TextStyle(color: neonPurple, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
//               ),
//               const Spacer(),
//               GestureDetector(
//                 onTap: _speakQuestion,
//                 child: Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: neonCyan.withOpacity(0.2),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     _isSpeaking ? Icons.volume_off_rounded : Icons.volume_up_rounded,
//                     color: neonCyan,
//                     size: 18,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Text(
//             questions_[index],
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 17,
//               fontWeight: FontWeight.w600,
//               height: 1.5,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildResponseArea() {
//     return Container(
//       height: 140,
//       width: double.infinity,
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: Colors.black.withOpacity(0.6),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: _isListening ? warningOrange : Colors.white10,
//           width: 2,
//         ),
//         boxShadow: _isListening
//             ? [BoxShadow(color: warningOrange.withOpacity(0.4), blurRadius: 20)]
//             : [],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 _isListening ? Icons.mic : Icons.edit_note_rounded,
//                 color: _isListening ? warningOrange : Colors.white38,
//                 size: 16,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 _isListening ? "LISTENING..." : "YOUR RESPONSE",
//                 style: TextStyle(
//                   color: _isListening ? warningOrange : Colors.white38,
//                   fontSize: 10,
//                   fontWeight: FontWeight.w900,
//                   letterSpacing: 1.2,
//                 ),
//               ),
//               if (_isListening) ...[
//                 const SizedBox(width: 8),
//                 SizedBox(
//                   width: 40,
//                   child: _buildVoiceWave(),
//                 ),
//               ]
//             ],
//           ),
//           const SizedBox(height: 10),
//           Expanded(
//             child: TextField(
//               controller: addanswer,
//               maxLines: null,
//               style: const TextStyle(color: Colors.white, fontSize: 15),
//               decoration: InputDecoration(
//                 hintText: "Speak or type your answer...",
//                 hintStyle: TextStyle(color: Colors.white.withOpacity(0.15), fontSize: 14),
//                 border: InputBorder.none,
//                 isDense: true,
//                 contentPadding: EdgeInsets.zero,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildControlButtons() {
//     return Row(
//       children: [
//         Expanded(
//           child: _buildControlButton(
//             icon: _isListening ? Icons.stop_circle_rounded : Icons.mic_rounded,
//             label: _isListening ? "STOP" : "SPEAK",
//             color: _isListening ? warningOrange : neonCyan,
//             onPressed: _isListening ? _stopListening : _startListening,
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: _buildControlButton(
//             icon: Icons.send_rounded,
//             label: "SUBMIT",
//             color: hologramGreen,
//             onPressed: _isSubmitting ? null : checkpronounciation,
//             isLoading: _isSubmitting,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildControlButton({
//     required IconData icon,
//     required String label,
//     required Color color,
//     required VoidCallback? onPressed,
//     bool isLoading = false,
//   }) {
//     return SizedBox(
//       height: 56,
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color.withOpacity(0.2),
//           foregroundColor: color,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           side: BorderSide(color: color.withOpacity(0.5), width: 1.5),
//           elevation: 0,
//           disabledBackgroundColor: color.withOpacity(0.1),
//           disabledForegroundColor: color.withOpacity(0.5),
//         ),
//         child: isLoading
//             ? SizedBox(
//           width: 20,
//           height: 20,
//           child: CircularProgressIndicator(
//             strokeWidth: 2,
//             valueColor: AlwaysStoppedAnimation<Color>(color),
//           ),
//         )
//             : Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 20),
//             const SizedBox(width: 8),
//             Text(
//               label,
//               style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1, fontSize: 13),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Future<void> checkpronounciation() async {
//     // Check for face detection
//     if (_detectedFaces.isEmpty) {
//       await _flutterTts.speak("No face detected. Please position yourself in the camera view.");
//       Fluttertoast.showToast(
//         msg: "No face detected!",
//         backgroundColor: warningOrange,
//         textColor: Colors.white,
//       );
//       return;
//     }
//
//     setState(() => _isSubmitting = true);
//
//     final image = await _controller.takePicture();
//     String img = "";
//
//     await image.readAsBytes().then((value) {
//       var bytes = Uint8List.fromList(value);
//       img = base64Encode(bytes);
//       Fluttertoast.showToast(msg: "Frame Captured");
//     });
//
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String url = sh.getString('url').toString();
//     String lid = sh.getString('lid').toString();
//     String vid = sh.getString('vid').toString();
//
//     try {
//       final response = await http.post(Uri.parse('$url/addanswer/'), body: {
//         'qid': id_[index],
//         'sid': vid,
//         'lid': lid,
//         'answer': addanswer.text,
//         'canswer': answers_[index],
//         'photo': img,
//       });
//
//       if (response.statusCode == 200) {
//         var res = jsonDecode(response.body);
//         if (res['status'] == 'ok') {
//           Fluttertoast.showToast(msg: "Success", backgroundColor: Colors.green);
//         } else if (res['status'] == 'na') {
//           showNotification(res['data']);
//         }
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Sync Error");
//     } finally {
//       setState(() => _isSubmitting = false);
//     }
//
//     addanswer.clear();
//
//     if (index < questions_.length - 1) {
//       setState(() => index++);
//       Future.delayed(const Duration(milliseconds: 500), () => _speakQuestion());
//     } else {
//       Fluttertoast.showToast(msg: "Evaluation Complete");
//       Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Home()));
//     }
//   }
// }
//
// // Custom Painter for Grid Background
// class GridPainter extends CustomPainter {
//   final Color color;
//
//   GridPainter({required this.color});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = color
//       ..strokeWidth = 0.5;
//
//     const spacing = 30.0;
//
//     for (double i = 0; i < size.height; i += spacing) {
//       canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
//     }
//
//     for (double i = 0; i < size.width; i += spacing) {
//       canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
//     }
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
//
// // Face Detection Painter
// class FaceDetectorPainter extends CustomPainter {
//   final List<Face> faces;
//   final Size imageSize;
//
//   FaceDetectorPainter({required this.faces, required this.imageSize});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final Paint paint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2.0
//       ..color = const Color(0xFF39FF14); // hologramGreen
//
//     for (final Face face in faces) {
//       final Rect boundingBox = face.boundingBox;
//
//       // Scale the bounding box to match the preview size
//       final double scaleX = size.width / imageSize.width;
//       final double scaleY = size.height / imageSize.height;
//
//       final Rect scaledBox = Rect.fromLTRB(
//         boundingBox.left * scaleX,
//         boundingBox.top * scaleY,
//         boundingBox.right * scaleX,
//         boundingBox.bottom * scaleY,
//       );
//
//       canvas.drawRect(scaledBox, paint);
//
//       // Draw corner accents
//       final double cornerLength = 20;
//       final Paint cornerPaint = Paint()
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = 3.0
//         ..color = const Color(0xFF00F0FF); // neonCyan
//
//       // Top-left corner
//       canvas.drawLine(
//         Offset(scaledBox.left, scaledBox.top),
//         Offset(scaledBox.left + cornerLength, scaledBox.top),
//         cornerPaint,
//       );
//       canvas.drawLine(
//         Offset(scaledBox.left, scaledBox.top),
//         Offset(scaledBox.left, scaledBox.top + cornerLength),
//         cornerPaint,
//       );
//
//       // Top-right corner
//       canvas.drawLine(
//         Offset(scaledBox.right, scaledBox.top),
//         Offset(scaledBox.right - cornerLength, scaledBox.top),
//         cornerPaint,
//       );
//       canvas.drawLine(
//         Offset(scaledBox.right, scaledBox.top),
//         Offset(scaledBox.right, scaledBox.top + cornerLength),
//         cornerPaint,
//       );
//
//       // Bottom-left corner
//       canvas.drawLine(
//         Offset(scaledBox.left, scaledBox.bottom),
//         Offset(scaledBox.left + cornerLength, scaledBox.bottom),
//         cornerPaint,
//       );
//       canvas.drawLine(
//         Offset(scaledBox.left, scaledBox.bottom),
//         Offset(scaledBox.left, scaledBox.bottom - cornerLength),
//         cornerPaint,
//       );
//
//       // Bottom-right corner
//       canvas.drawLine(
//         Offset(scaledBox.right, scaledBox.bottom),
//         Offset(scaledBox.right - cornerLength, scaledBox.bottom),
//         cornerPaint,
//       );
//       canvas.drawLine(
//         Offset(scaledBox.right, scaledBox.bottom),
//         Offset(scaledBox.right, scaledBox.bottom - cornerLength),
//         cornerPaint,
//       );
//     }
//   }
//
//   @override
//   bool shouldRepaint(FaceDetectorPainter oldDelegate) {
//     return oldDelegate.faces != faces;
//   }
// }

import 'dart:convert';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:camera/camera.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'home.dart';

class AttendInterviewNew extends StatefulWidget {
  const AttendInterviewNew({super.key, required this.title});

  final String title;

  @override
  State<AttendInterviewNew> createState() => _AttendInterviewNewState();
}

class _AttendInterviewNewState extends State<AttendInterviewNew> with TickerProviderStateMixin {
  // Futuristic Color Palette
  static const Color deepSpace = Color(0xFF0A0E27);
  static const Color neonCyan = Color(0xFF00F0FF);
  static const Color neonPurple = Color(0xFF9D4EDD);
  static const Color hologramGreen = Color(0xFF39FF14);
  static const Color warningOrange = Color(0xFFFF6B35);

  late CameraController _controller;
  late List<CameraDescription> cameras;
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;

  stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _spokenText = "";
  FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: true,
      enableClassification: true,
      enableLandmarks: true,
      enableTracking: true,
    ),
  );

  List<Face> _detectedFaces = [];
  Rect? _registeredFaceBounds; // Store registered face dimensions
  bool _isSubmitting = false;
  bool _isDetecting = false;
  bool _isAnalyzing = true;
  bool _faceRegistered = false;
  int _analysisCountdown = 5;
  int _postureWarningCount = 0;

  String _selectedVoice = 'female'; // 'male' or 'female'

  final ScrollController _scrollController = ScrollController();

  TextEditingController addanswer = TextEditingController();
  List id_ = [], questions_ = [], answers_ = [], CATEGORY_ = [];
  int index = 0;
  bool _cameraInitialized = false;

  @override
  void initState() {
    super.initState();

    // Pulse animation for robot
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Wave animation for voice
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();

    initializeCamera();
    getData();
    _initializeSpeechRecognizer();
    _initializeNotifications();
    _initializeTts();
  }

  void _startAnalysisCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _isAnalyzing && _analysisCountdown > 0) {
        setState(() => _analysisCountdown--);
        if (_analysisCountdown == 0) {
          _registerFace();
        } else {
          _startAnalysisCountdown();
        }
      }
    });
  }

  Future<void> _registerFace() async {
    if (_detectedFaces.isEmpty) {
      await _flutterTts.speak("No face detected during analysis. Please position yourself properly.");
      setState(() {
        _analysisCountdown = 5;
        _startAnalysisCountdown();
      });
      return;
    }

    setState(() {
      _registeredFaceBounds = _detectedFaces.first.boundingBox;
      _faceRegistered = true;
      _isAnalyzing = false;
    });

    await _flutterTts.speak("Face registered successfully. Interview will begin shortly.");
    Fluttertoast.showToast(
      msg: "✓ Face Registered Successfully",
      backgroundColor: hologramGreen,
      textColor: Colors.white,
    );

    // Start the interview after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && questions_.isNotEmpty) {
        _speakQuestion();
        _startFaceVerification();
      }
    });
  }

  void _startFaceDetection() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted && _cameraInitialized && !_isDetecting) {
        _detectFaces();
        _startFaceDetection();
      }
    });
  }

  void _startFaceVerification() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && _cameraInitialized && _faceRegistered) {
        _verifyFace();
        _startFaceVerification();
      }
    });
  }

  Future<void> _detectFaces() async {
    if (!_controller.value.isInitialized || _isDetecting) {
      return;
    }

    _isDetecting = true;

    try {
      final image = await _controller.takePicture();
      final inputImage = InputImage.fromFilePath(image.path);
      final faces = await _faceDetector.processImage(inputImage);

      if (mounted) {
        setState(() {
          _detectedFaces = faces;
        });

        // Check posture if face is registered
        if (_faceRegistered && faces.isNotEmpty) {
          _checkPosture(faces.first);
        }
      }
    } catch (e) {
      // Silently handle errors
    } finally {
      _isDetecting = false;
    }
  }

  void _checkPosture(Face face) {
    final headEulerAngleY = face.headEulerAngleY;
    final headEulerAngleZ = face.headEulerAngleZ;

    if (headEulerAngleY != null && headEulerAngleZ != null) {
      if (headEulerAngleY.abs() > 25 || headEulerAngleZ.abs() > 20) {
        _postureWarningCount++;
        if (_postureWarningCount >= 5) { // Warn every 5 detections
          _flutterTts.speak("Please sit straight and maintain proper posture.");
          Fluttertoast.showToast(
            msg: "⚠️ Maintain proper posture",
            backgroundColor: warningOrange,
          );
          _postureWarningCount = 0;
        }
      } else {
        _postureWarningCount = 0; // Reset if posture is good
      }
    }
  }

  Future<void> _verifyFace() async {
    if (_registeredFaceBounds == null || _detectedFaces.isEmpty) {
      await _flutterTts.speak("Warning! No face detected. Please ensure you are visible.");
      Fluttertoast.showToast(
        msg: "⚠️ No face detected!",
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
      );
      return;
    }

    try {
      final currentFace = _detectedFaces.first;
      final isSamePerson = _compareFaces(_registeredFaceBounds!, currentFace.boundingBox);

      if (!isSamePerson) {
        await _flutterTts.speak("Warning! Different person detected. Please ensure the registered candidate is present.");
        Fluttertoast.showToast(
          msg: "⚠️ Face mismatch! Different person detected!",
          backgroundColor: Colors.red,
          textColor: Colors.white,
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      // Handle errors silently
    }
  }

  bool _compareFaces(Rect registeredBounds, Rect currentBounds) {
    // Compare dimensions with tolerance
    final widthDiff = (registeredBounds.width - currentBounds.width).abs() / registeredBounds.width;
    final heightDiff = (registeredBounds.height - currentBounds.height).abs() / registeredBounds.height;

    // Compare position (person shouldn't move too much)
    final centerXDiff = (registeredBounds.center.dx - currentBounds.center.dx).abs() / registeredBounds.width;
    final centerYDiff = (registeredBounds.center.dy - currentBounds.center.dy).abs() / registeredBounds.height;

    // Stricter comparison: dimensions within 25% and position within 30%
    return widthDiff < 0.25 && heightDiff < 0.25 && centerXDiff < 0.3 && centerYDiff < 0.3;
  }

  Future<void> initializeCamera() async {
    try {
      cameras = await availableCameras();
      _controller = CameraController(
        cameras[1],
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await _controller.initialize();
      if (mounted) {
        setState(() => _cameraInitialized = true);
        _startFaceDetection();
        _startAnalysisCountdown();
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Camera error: $e");
    }
  }

  Future<void> _initializeSpeechRecognizer() async {
    bool available = await _speech.initialize();
    if (!available) Fluttertoast.showToast(msg: "Speech recognition unavailable.");
  }
  Future<void> _initializeTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(_selectedVoice == 'male' ? 0.8 : 1.0);
    _flutterTts.setStartHandler(() => setState(() => _isSpeaking = true));
    _flutterTts.setCompletionHandler(() => setState(() => _isSpeaking = false));
  }

  Future<void> _setVoice(String voice) async {
    await _flutterTts.setPitch(voice == 'male' ? 0.8 : 1.0);
  }

  Future<void> _changeVoice() async {
    setState(() => _selectedVoice = _selectedVoice == 'male' ? 'female' : 'male');
    await _setVoice(_selectedVoice);
    await _flutterTts.speak("Voice changed to ${_selectedVoice}");
  }

  Future<void> checkpronounciation() async {
    if (_detectedFaces.isEmpty) {
      await _flutterTts.speak("No face detected. Please position yourself in the camera view.");
      Fluttertoast.showToast(msg: "❌ No face detected!", backgroundColor: warningOrange);
      return;
    }

    if (_registeredFaceBounds != null && !_compareFaces(_registeredFaceBounds!, _detectedFaces.first.boundingBox)) {
      await _flutterTts.speak("Face verification failed. Different person detected.");
      Fluttertoast.showToast(msg: "❌ Face mismatch!", backgroundColor: Colors.red, toastLength: Toast.LENGTH_LONG);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final image = await _controller.takePicture();
      var bytes = await image.readAsBytes();
      String img = base64Encode(bytes);

      SharedPreferences sh = await SharedPreferences.getInstance();

      final response = await http.post(Uri.parse('${sh.getString('url')}/addanswer/'), body: {
        'qid': id_[index],
        'sid': sh.getString('vid'),
        'lid': sh.getString('lid'),
        'answer': addanswer.text,
        'canswer': answers_[index],
        'photo': img,
      });

      if (response.statusCode == 200) {
        var res = jsonDecode(response.body);
        if (res['status'] == 'ok') {
          Fluttertoast.showToast(msg: "✓ Success", backgroundColor: Colors.green);
        } else if (res['status'] == 'na') {
          showNotification(res['data']);
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "❌ Sync Error");
    }

    setState(() => _isSubmitting = false);
    addanswer.clear();

    if (index < questions_.length - 1) {
      setState(() => index++);
      Future.delayed(const Duration(milliseconds: 500), _speakQuestion);
    } else {
      await _flutterTts.speak("Evaluation Complete");
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home()));
    }
  }


  Future<void> _speakQuestion() async {
    if (questions_.isNotEmpty && index < questions_.length) {
      if (_isSpeaking) await _flutterTts.stop();
      else await _flutterTts.speak(questions_[index]);
    }
  }

  Future<void> _initializeNotifications() async {
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    await _flutterLocalNotificationsPlugin.initialize(
        const InitializationSettings(android: initializationSettingsAndroid)
    );
  }

  Future<void> showNotification(String message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'interview_channel',
        'Interview',
        importance: Importance.high,
        priority: Priority.high
    );
    await _flutterLocalNotificationsPlugin.show(
        0,
        'Response',
        message,
        const NotificationDetails(android: androidDetails)
    );
  }

  void _startListening() async {
    if (!_isListening) {
      await _flutterTts.stop();
      bool available = await _speech.listen(onResult: (result) {
        setState(() {
          _spokenText = result.recognizedWords;
          addanswer.text = _spokenText;
        });
      });
      if (available) setState(() => _isListening = true);
    }
  }

  void _stopListening() async {
    _speech.stop();
    setState(() => _isListening = false);
  }

  void getData() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String url = '${sh.getString('url')}/userviewquestion/';
      final response = await http.post(
          Uri.parse(url),
          body: {'vid': sh.getString('vid').toString()}
      );

      if (response.statusCode == 200) {
        var body = jsonDecode(response.body);
        if (body['status'] == 'ok') {
          var data = body['data'];
          setState(() {
            id_ = data.map((e) => e['id'].toString()).toList();
            questions_ = data.map((e) => e['question'].toString()).toList();
            answers_ = data.map((e) => e['answer'].toString()).toList();
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _speech.stop();
    _flutterTts.stop();
    _pulseController.dispose();
    _waveController.dispose();
    _faceDetector.close();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: deepSpace,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: _isAnalyzing
            ? _buildAnalysisScreen()
            : questions_.isEmpty
            ? _buildLoadingScreen()
            : SingleChildScrollView(
          controller: _scrollController,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: IntrinsicHeight(
              child: Stack(
                children: [
                  _buildAnimatedBackground(),
                  if (_cameraInitialized) _buildCameraPreview(),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildStatusBar(),
                        const SizedBox(height: 30),
                        _buildRobotAvatar(),
                        const SizedBox(height: 30),
                        _buildQuestionBubble(),
                        const SizedBox(height: 20),
                        _buildResponseArea(),
                        const SizedBox(height: 20),
                        _buildControlButtons(),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisScreen() {
    return Stack(
      children: [
        _buildAnimatedBackground(),
        if (_cameraInitialized) _buildFullCameraPreview(),
        Center(
          child: Container(
            margin: const EdgeInsets.all(40),
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: deepSpace.withOpacity(0.9),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: neonCyan, width: 2),
              boxShadow: [
                BoxShadow(color: neonCyan.withOpacity(0.3), blurRadius: 30, spreadRadius: 5),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.face_retouching_natural, color: neonCyan, size: 80),
                const SizedBox(height: 20),
                Text(
                  "ANALYZING CANDIDATE",
                  style: TextStyle(
                    color: neonCyan,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  _detectedFaces.isEmpty
                      ? "Position your face in camera view"
                      : "Registering in $_analysisCountdown...",
                  style: TextStyle(
                    color: _detectedFaces.isEmpty ? warningOrange : hologramGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(neonCyan),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  "• Face the camera directly\n• Ensure good lighting\n• Maintain neutral expression",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                    height: 1.8,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFullCameraPreview() {
    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_controller),
          if (_detectedFaces.isNotEmpty)
            CustomPaint(
              painter: FaceDetectorPainter(
                faces: _detectedFaces,
                imageSize: Size(
                  _controller.value.previewSize!.height,
                  _controller.value.previewSize!.width,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: neonCyan),
          const SizedBox(height: 20),
          Text(
            "Loading Questions...",
            style: TextStyle(color: neonCyan, fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.5,
            colors: [
              neonPurple.withOpacity(0.1),
              deepSpace,
              deepSpace,
            ],
          ),
        ),
        child: CustomPaint(
          painter: GridPainter(color: neonCyan.withOpacity(0.05)),
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    return Positioned(
      top: 20,
      right: 20,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
              color: _detectedFaces.isEmpty ? warningOrange : neonCyan,
              width: 3
          ),
          boxShadow: [
            BoxShadow(
                color: (_detectedFaces.isEmpty ? warningOrange : neonCyan).withOpacity(0.5),
                blurRadius: 20,
                spreadRadius: 2
            ),
          ],
        ),
        child: ClipOval(
          child: Transform.scale(
            scale: 1.5,
            child: Center(
              child: AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CameraPreview(_controller),
                    if (_detectedFaces.isNotEmpty)
                      CustomPaint(
                        painter: FaceDetectorPainter(
                          faces: _detectedFaces,
                          imageSize: Size(
                            _controller.value.previewSize!.height,
                            _controller.value.previewSize!.width,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _detectedFaces.isEmpty ? warningOrange : hologramGreen,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: _detectedFaces.isEmpty ? warningOrange : hologramGreen,
                      blurRadius: 8
                  )
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _detectedFaces.isEmpty ? "NO FACE" : "VERIFIED",
              style: TextStyle(
                  color: _detectedFaces.isEmpty ? warningOrange : hologramGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5
              ),
            ),
          ],
        ),
        Row(
          children: [
            GestureDetector(
              onTap: _changeVoice,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: neonPurple.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: neonPurple.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    Icon(
                      _selectedVoice == 'male' ? Icons.man : Icons.woman,
                      color: neonPurple,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _selectedVoice.toUpperCase(),
                      style: TextStyle(
                        color: neonPurple,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: neonCyan.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: neonCyan.withOpacity(0.5)),
              ),
              child: Text(
                "Q ${index + 1}/${questions_.length}",
                style: TextStyle(color: neonCyan, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRobotAvatar() {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_isSpeaking) ...[
            _buildGlowRing(120, neonCyan.withOpacity(0.3)),
            _buildGlowRing(100, neonCyan.withOpacity(0.5)),
          ],
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [neonCyan.withOpacity(0.8), neonPurple.withOpacity(0.8)],
              ),
              boxShadow: [
                BoxShadow(color: neonCyan.withOpacity(0.6), blurRadius: 30, spreadRadius: 5),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildEye(),
                    const SizedBox(width: 16),
                    _buildEye(),
                  ],
                ),
                if (_isSpeaking)
                  Positioned(
                    bottom: 15,
                    child: _buildVoiceWave(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowRing(double size, Color color) {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        return Container(
          width: size + (_waveController.value * 20),
          height: size + (_waveController.value * 20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: color.withOpacity(1 - _waveController.value),
              width: 2,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEye() {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.white, blurRadius: 4)],
      ),
    );
  }

  Widget _buildVoiceWave() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return AnimatedBuilder(
          animation: _waveController,
          builder: (context, child) {
            double delay = i * 0.2;
            double value = ((_waveController.value + delay) % 1.0);
            return Container(
              width: 2,
              height: 3 + (value * 6),
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildQuestionBubble() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: deepSpace.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: neonCyan.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(color: neonCyan.withOpacity(0.2), blurRadius: 20, spreadRadius: 1),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology_rounded, color: neonPurple, size: 18),
              const SizedBox(width: 8),
              Text(
                "AI INQUIRY",
                style: TextStyle(
                    color: neonPurple,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _speakQuestion,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: neonCyan.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isSpeaking ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    color: neonCyan,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            questions_[index],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponseArea() {
    return Container(
        height: 140,
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isListening ? warningOrange : Colors.white10,
            width: 2,
          ),
          boxShadow: _isListening
              ? [BoxShadow(color: warningOrange.withOpacity(0.4), blurRadius: 20)]
              : [],
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
        Row(
        children: [
          Icon(
            _isListening ? Icons.mic : Icons.edit_note_rounded,
            color: _isListening ? warningOrange : Colors.white38,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            _isListening ? "LISTENING..." : "YOUR RESPONSE",
            style: TextStyle(
              color: _isListening ? warningOrange : Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          if (_isListening) ...[
            const SizedBox(width: 8),
            SizedBox(
              width: 40,
              child: _buildVoiceWave(),
            ),
          ]
        ],
        ),
              const SizedBox(height: 10),
              Expanded(
                child: TextField(
                  controller: addanswer,
                  maxLines: null,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: "Speak or type your answer...",
                    hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.15),
                        fontSize: 14
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
        ),
    );
  }

  Widget _buildControlButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildControlButton(
            icon: _isListening ? Icons.stop_circle_rounded : Icons.mic_rounded,
            label: _isListening ? "STOP" : "SPEAK",
            color: _isListening ? warningOrange : neonCyan,
            onPressed: _isListening ? _stopListening : _startListening,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildControlButton(
            icon: Icons.send_rounded,
            label: "SUBMIT",
            color: hologramGreen,
            onPressed: _isSubmitting ? null : checkpronounciation,
            isLoading: _isSubmitting,
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
    bool isLoading = false,
  }) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.2),
          foregroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: color.withOpacity(0.5), width: 1.5),
          elevation: 0,
          disabledBackgroundColor: color.withOpacity(0.1),
          disabledForegroundColor: color.withOpacity(0.5),
        ),
        child: isLoading
            ? SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  fontSize: 13
              ),
            ),
          ],
        ),
      ),
    );
  }

}

// Custom Painter for Grid Background
class GridPainter extends CustomPainter {
  final Color color;

  GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.5;

    const spacing = 30.0;

    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }

    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Face Detection Painter
class FaceDetectorPainter extends CustomPainter {
  final List<Face> faces;
  final Size imageSize;

  FaceDetectorPainter({required this.faces, required this.imageSize});

  @override
  void paint(Canvas canvas, Size size) {
    if (faces.isEmpty) return;

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFF39FF14);

    for (final Face face in faces) {
      final Rect boundingBox = face.boundingBox;
      final double scaleX = size.width / imageSize.width;
      final double scaleY = size.height / imageSize.height;

      final Rect scaledBox = Rect.fromLTRB(
        boundingBox.left * scaleX,
        boundingBox.top * scaleY,
        boundingBox.right * scaleX,
        boundingBox.bottom * scaleY,
      );

      canvas.drawRect(scaledBox, paint);

      final double cornerLength = 10;
      final Paint cornerPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = const Color(0xFF00F0FF);

      // Top-left corner
      canvas.drawLine(
        Offset(scaledBox.left, scaledBox.top),
        Offset(scaledBox.left + cornerLength, scaledBox.top),
        cornerPaint,
      );
      canvas.drawLine(
        Offset(scaledBox.left, scaledBox.top),
        Offset(scaledBox.left, scaledBox.top + cornerLength),
        cornerPaint,
      );

      // Top-right corner
      canvas.drawLine(
        Offset(scaledBox.right, scaledBox.top),
        Offset(scaledBox.right - cornerLength, scaledBox.top),
        cornerPaint,
      );
      canvas.drawLine(
        Offset(scaledBox.right, scaledBox.top),
        Offset(scaledBox.right, scaledBox.top + cornerLength),
        cornerPaint,
      );

      // Bottom-left corner
      canvas.drawLine(
        Offset(scaledBox.left, scaledBox.bottom),
        Offset(scaledBox.left + cornerLength, scaledBox.bottom),
        cornerPaint,
      );
      canvas.drawLine(
        Offset(scaledBox.left, scaledBox.bottom),
        Offset(scaledBox.left, scaledBox.bottom - cornerLength),
        cornerPaint,
      );

      // Bottom-right corner
      canvas.drawLine(
        Offset(scaledBox.right, scaledBox.bottom),
        Offset(scaledBox.right - cornerLength, scaledBox.bottom),
        cornerPaint,
      );
      canvas.drawLine(
        Offset(scaledBox.right, scaledBox.bottom),
        Offset(scaledBox.right, scaledBox.bottom - cornerLength),
        cornerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(FaceDetectorPainter oldDelegate) {
    return oldDelegate.faces != faces;
  }
}