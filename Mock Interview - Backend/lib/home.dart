import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mock/predict_career.dart';
import 'package:mock/view_companies.dart';
import 'Change Password.dart';
import 'Login.dart';
import 'Manage Profile.dart';
import 'View Applied Vacancy.dart';
import 'View Shortlist.dart';
import 'complaint_response.dart';
import 'View Vacancy.dart';
import 'feedback.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // Brand Identity Colors
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Subtle light grey background
      body: Column(
        children: [
          // Header Section with Gradient and Branding
          _buildHeader(),

          // Scrollable Grid Area
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              transform: Matrix4.translationValues(0, -30, 0), // Pulls grid up slightly
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 18,
                crossAxisSpacing: 18,
                childAspectRatio: 1.1,
                children: [
                  _buildServiceCard('Profile', FontAwesomeIcons.userPen, crimsonRed, const Profile()),
                  _buildServiceCard('Vacancies', FontAwesomeIcons.briefcase, navyDark, const ViewVacancies()),
                  _buildServiceCard('Companies', FontAwesomeIcons.building, navyDark, CompanyHubPage()),
                  _buildServiceCard('Complaints', FontAwesomeIcons.fileCircleExclamation, navyDark, ViewComplaints()),
                  _buildServiceCard('Feedbacks', FontAwesomeIcons.commentDots, navyDark, ViewFeedback()),
                  _buildServiceCard('Status', FontAwesomeIcons.chartLine, navyDark, ApplicationStatus()),
                  _buildServiceCard('Shortlist', FontAwesomeIcons.award, navyDark, ViewShortlist()),
                  _buildServiceCard('Predict', FontAwesomeIcons.diagramPredecessor, navyDark, ResumeUploadScreen()),
                  _buildServiceCard('Security', FontAwesomeIcons.userShield, navyDark, ChangePassword()),
                  // _buildServiceCard('Prediction', FontAwesomeIcons.userShield, navyDark, ChangePassword()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 250,
      width: double.infinity,
      padding: const EdgeInsets.only(left: 30, right: 30, top: 60),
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
          Row(
            // Correct
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('MOCK INTERVIEW',
                  style: TextStyle(color: techBlue, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              IconButton(
                icon: const Icon(FontAwesomeIcons.powerOff, color: crimsonRed, size: 20),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text("Logout"),
                      content: const Text("Are you sure you want to logout?"),
                      actions: [

                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text("Cancel"),
                        ),

                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          },
                          child: const Text("Yes"),
                        ),

                      ],
                    ),
                  );
                },
              )            ],
          ),
          const SizedBox(height: 20),
          const Text('Welcome,', style: TextStyle(color: Colors.white60, fontSize: 18)),
          const Text('Ready for your next\ncareer move?',
              style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, height: 1.2)),
        ],
      ),
    );
  }

  Widget _buildServiceCard(String title, IconData icon, Color accent, Widget? page) {
    return GestureDetector(
      onTap: () {
        if (page != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => page));
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: navyDark.withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: accent, size: 35),
            const SizedBox(height: 15),
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold, color: navyDark, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}