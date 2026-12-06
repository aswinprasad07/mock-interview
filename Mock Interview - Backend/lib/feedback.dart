import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ViewFeedback extends StatefulWidget {
  const ViewFeedback({super.key});

  @override
  State<ViewFeedback> createState() => _ViewFeedbackState();
}

class _ViewFeedbackState extends State<ViewFeedback> {
  // Brand Identity Colors
  static const Color navyDark = Color(0xFF0F172A);
  static const Color techBlue = Color(0xFF38BDF8);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color bgLight = Color(0xFFF8FAFC);

  List<dynamic> feedbackList = [];
  bool isLoading = true;
  final TextEditingController _feedbackController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchFeedback();
  }

  Future<void> fetchFeedback() async {
    final sh = await SharedPreferences.getInstance();
    String? url = sh.getString("url");
    String? imgBaseUrl = sh.getString("img_url");

    try {
      var response = await http.get(Uri.parse('$url/Feedback/'));
      var data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        setState(() {
          feedbackList = data['data'].map((item) {
            // Ensure full image URL for user photos
            item['USER_PHOTO'] = imgBaseUrl! + item['USER_PHOTO'];
            return item;
          }).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Feedback Fetch Error: $e");
    }
  }

  Future<void> _submitFeedback() async {
    if (_feedbackController.text.isEmpty) return;

    final sh = await SharedPreferences.getInstance();
    String? url = sh.getString("url");
    String? lid = sh.getString("lid");

    try {
      var response = await http.post(
        Uri.parse('$url/SendFeedback/'),
        body: {
          'lid': lid,
          'feedback': _feedbackController.text,
        },
      );

      if (jsonDecode(response.body)['status'] == 'ok') {
        _feedbackController.clear();
        if (mounted) Navigator.pop(context); // Close bottom sheet
        fetchFeedback(); // Refresh stream
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Feedback Transmitted"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint("Post Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("COMMUNITY FEEDBACK",
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1.5, color: Colors.white)),
        backgroundColor: navyDark,
        elevation: 0,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: techBlue))
          : RefreshIndicator(
        onRefresh: fetchFeedback,
        color: techBlue,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          itemCount: feedbackList.length,
          itemBuilder: (context, index) {
            return _buildFeedbackCard(feedbackList[index]);
          },
        ),
      ),
      // Stunning Floating Action Button to trigger submission
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFeedbackSheet(),
        backgroundColor: navyDark,
        icon: const Icon(Icons.add_comment_rounded, color: techBlue),
        label: const Text("GIVE FEEDBACK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildFeedbackCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: navyDark.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(item['USER_PHOTO']),
                backgroundColor: navyDark.withOpacity(0.1),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['USER'],
                        style: const TextStyle(fontWeight: FontWeight.bold, color: navyDark, fontSize: 14)),
                    Text(item['date'],
                        style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
              ),
              const Icon(Icons.format_quote_rounded, color: techBlue, size: 30),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            item['feedback'],
            style: const TextStyle(fontSize: 14, color: Color(0xFF475569), height: 1.5, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  void _showFeedbackSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 30,
          left: 30, right: 30, top: 30,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Share your Experience",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: navyDark)),
            const SizedBox(height: 10),
            Text("Your feedback helps us optimize the recruitment experience for everyone.",
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            const SizedBox(height: 25),
            TextField(
              controller: _feedbackController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Enter your suggestions or comments...",
                hintStyle: const TextStyle(fontSize: 14),
                filled: true,
                fillColor: bgLight,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: techBlue)),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _submitFeedback,
                style: ElevatedButton.styleFrom(
                  backgroundColor: navyDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                ),
                child: const Text("POST FEEDBACK",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}