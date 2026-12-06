import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ViewComplaints extends StatefulWidget {
  const ViewComplaints({super.key});

  @override
  State<ViewComplaints> createState() => _ViewComplaintsState();
}

class _ViewComplaintsState extends State<ViewComplaints> {
  // Brand Identity Colors
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);
  static const Color bgLight = Color(0xFFF8FAFC);

  List<dynamic> complaints = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  Future<void> fetchComplaints() async {
    final sh = await SharedPreferences.getInstance();
    String? url = sh.getString("url");
    String? lid = sh.getString("lid");

    try {
      var response = await http.post(
        Uri.parse('$url/Complaints/'),
        body: {'lid': lid},
      );
      var data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        setState(() {
          complaints = data['data'];
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        title: const Text(
          "INCIDENT REPORTS",
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5, color: Colors.white),
        ),
        backgroundColor: navyDark,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: techBlue))
          : complaints.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
        onRefresh: fetchComplaints,
        color: techBlue,
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: complaints.length,
          itemBuilder: (context, index) {
            return _buildComplaintCard(complaints[index]);
          },
        ),
      ),
    );
  }

  Widget _buildComplaintCard(Map<String, dynamic> item) {
    bool isPending = item['reply'] == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: navyDark.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Company & Date
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.business_rounded, color: techBlue, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      item['COMPANY'].toString().toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: navyDark),
                    ),
                  ],
                ),
                Text(
                  item['date'],
                  style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // Complaint Text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              item['complaint'],
              style: const TextStyle(fontSize: 15, color: Color(0xFF475569), height: 1.5),
            ),
          ),

          const SizedBox(height: 20),

          // Reply Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isPending ? crimsonRed.withOpacity(0.03) : Colors.green.withOpacity(0.03),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
              border: Border(
                top: BorderSide(color: Colors.grey.shade100),
              ),
            ),
            child: isPending ? _buildPendingAnimation() : _buildResolvedView(item['reply']),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingAnimation() {
    return Row(
      children: [
        const SizedBox(
          width: 15,
          height: 15,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(crimsonRed),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "STATUS: PENDING",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: crimsonRed, letterSpacing: 1),
              ),
              Text(
                "The administration is reviewing your report...",
                style: TextStyle(fontSize: 12, color: crimsonRed.withOpacity(0.7)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResolvedView(String replyText) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.verified_rounded, color: Colors.green, size: 20),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "OFFICIAL RESPONSE",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.green, letterSpacing: 1),
              ),
              const SizedBox(height: 5),
              Text(
                replyText,
                style: const TextStyle(fontSize: 13, color: navyDark, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_turned_in_rounded, size: 80, color: navyDark.withOpacity(0.05)),
          const SizedBox(height: 20),
          const Text(
            "Clear Record",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: navyDark),
          ),
          const Text(
            "You haven't filed any complaints yet.",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}