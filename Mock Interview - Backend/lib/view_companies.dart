import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CompanyHubPage extends StatefulWidget {
  const CompanyHubPage({super.key});

  @override
  State<CompanyHubPage> createState() => _CompanyHubPageState();
}

class _CompanyHubPageState extends State<CompanyHubPage> {
  // Brand Colors
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);

  List<dynamic> allCompanies = [];
  List<dynamic> filteredCompanies = [];
  bool isLoading = true;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCompanies();
  }

  Future<void> fetchCompanies() async {
    final sh = await SharedPreferences.getInstance();
    String? url = sh.getString("url");
    String? imgUrl = sh.getString("img_url");

    try {
      final response = await http.get(Uri.parse('$url/Viewcompany/'));
      final data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        setState(() {
          allCompanies = data['data'].map((item) {
            item['logo'] = imgUrl! + item['logo'];
            return item;
          }).toList();
          filteredCompanies = allCompanies;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Fetch Error: $e");
    }
  }

  void filterSearch(String query) {
    setState(() {
      filteredCompanies = allCompanies
          .where((c) => c['name'].toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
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
        backgroundColor: navyDark,
        elevation: 0,
        title: const Text("PARTNER DIRECTORY",
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5,color: Colors.white)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: TextField(
              controller: searchController,
              onChanged: filterSearch,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search company name...",
                hintStyle: const TextStyle(color: Colors.white60),
                prefixIcon: const Icon(Icons.search, color: techBlue),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: techBlue))
          : filteredCompanies.isEmpty
          ? const Center(child: Text("No companies found", style: TextStyle(color: navyDark)))
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: filteredCompanies.length,
        itemBuilder: (context, index) {
          var comp = filteredCompanies[index];
          return _buildCompanyCard(comp);
        },
      ),
    );
  }

  Widget _buildCompanyCard(Map<String, dynamic> comp) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: navyDark.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: Container(
          width: 55, height: 55,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(image: NetworkImage(comp['logo']), fit: BoxFit.contain),
            border: Border.all(color: Colors.grey.shade100),
          ),
        ),
        title: Text(comp['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: navyDark)),
        subtitle: Text(comp['email'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: techBlue),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => CompanyDetailsPage(company: comp))),
      ),
    );
  }
}

// -------------------------------------------------------------------
// COMPANY DETAILS PAGE
// -------------------------------------------------------------------
class CompanyDetailsPage extends StatefulWidget {
  final Map<String, dynamic> company;
  const CompanyDetailsPage({super.key, required this.company});

  @override
  State<CompanyDetailsPage> createState() => _CompanyDetailsPageState();
}

class _CompanyDetailsPageState extends State<CompanyDetailsPage> {
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);

  List<dynamic> filteredVacancies = [];
  List<dynamic> reviews = [];
  bool isJobLoading = true;
  double userRating = 5.0;

  @override
  void initState() {
    super.initState();
    fetchCompanyData();
  }

  Future<void> fetchCompanyData() async {
    final sh = await SharedPreferences.getInstance();
    String? url = sh.getString("url");
    String? lid = sh.getString("lid");
    String? imgUrl = sh.getString("img_url");

    // Fetch Filtered Vacancies
    var vRes = await http.post(Uri.parse('$url/Viewvacancy/'), body: {'lid': lid});
    var vData = jsonDecode(vRes.body);

    // Fetch Reviews
    var rRes = await http.post(Uri.parse('$url/Reviews/'), body: {'cid': widget.company['id'].toString()});
    var rData = jsonDecode(rRes.body);

    if (mounted) {
      setState(() {
        filteredVacancies = vData['data']
            .where((v) => v['COMPANY_id'].toString() == widget.company['id'].toString())
            .toList();

        reviews = rData['data'].map((item) {
          item['USER_PHOTO'] = imgUrl! + item['USER_PHOTO'];
          return item;
        }).toList();

        isJobLoading = false;
      });
    }
  }

  Future<void> applyJob(String vid) async {
    final sh = await SharedPreferences.getInstance();
    String? url = sh.getString("url");
    String? lid = sh.getString("lid");

    var res = await http.post(Uri.parse('$url/ApplyVacancy/'), body: {'lid': lid, 'vid': vid});
    if (jsonDecode(res.body)['status'] == 'ok') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Application Successful!")));
      fetchCompanyData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          backgroundColor: navyDark, title: Text(widget.company['name'],style: TextStyle(color: Colors.white),)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildBrandingHeader(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailSection(),
                  const SizedBox(height: 30),
                  _buildActionButtons(),
                  const SizedBox(height: 40),
                  _buildVacancySection(),
                  const SizedBox(height: 40),
                  _buildReviewSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandingHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: navyDark,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
      ),
      child: Column(
        children: [
          CircleAvatar(radius: 50, backgroundColor: Colors.white, backgroundImage: NetworkImage(widget.company['logo'])),
          const SizedBox(height: 15),
          Text(widget.company['name'], style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          Text(widget.company['type'], style: const TextStyle(color: techBlue, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildDetailSection() {
    return Column(
      children: [
        _detailTile(Icons.public, "Official Website", widget.company['website']),
        _detailTile(Icons.alternate_email, "Corporate Email", widget.company['email']),
        _detailTile(Icons.phone_android, "Contact", widget.company['phone']),
        _detailTile(Icons.map, "Location", "${widget.company['district']}, ${widget.company['state']}"),
      ],
    );
  }

  Widget _detailTile(IconData icon, String label, String val) {
    return ListTile(
      leading: Icon(icon, color: techBlue, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
      subtitle: Text(val, style: const TextStyle(color: navyDark, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _showReviewModal(),
            icon: const Icon(Icons.rate_review, size: 18),
            label: const Text("REVIEW"),
            style: ElevatedButton.styleFrom(backgroundColor: navyDark, foregroundColor: Colors.white, padding: const EdgeInsets.all(15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _showComplaintModal(),
            icon: const Icon(Icons.report, size: 18),
            label: const Text("REPORT"),
            style: ElevatedButton.styleFrom(backgroundColor: crimsonRed, foregroundColor: Colors.white, padding: const EdgeInsets.all(15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          ),
        ),
      ],
    );
  }

  Widget _buildVacancySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("OPEN POSITIONS", style: TextStyle(fontWeight: FontWeight.w900, color: navyDark, letterSpacing: 1)),
        const SizedBox(height: 15),
        if (filteredVacancies.isEmpty) const Text("No active vacancies found.", style: TextStyle(color: Colors.grey)),
        ...filteredVacancies.map((job) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            title: Text(job['position'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("Ends: ${job['end']}", style: const TextStyle(fontSize: 12)),
            trailing: job['applied']
                ? const Icon(Icons.check_circle, color: Colors.green)
                : ElevatedButton(
              onPressed: () => applyJob(job['id'].toString()),
              style: ElevatedButton.styleFrom(backgroundColor: techBlue, elevation: 0),
              child: const Text("APPLY", style: TextStyle(color: Colors.white, fontSize: 10)),
            ),
          ),
        )).toList()
      ],
    );
  }

  Widget _buildReviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("CANDIDATE REVIEWS", style: TextStyle(fontWeight: FontWeight.w900, color: navyDark, letterSpacing: 1)),
        const SizedBox(height: 15),
        if (reviews.isEmpty) const Text("No reviews yet.", style: TextStyle(color: Colors.grey)),
        ...reviews.map((r) => ListTile(
          leading: CircleAvatar(backgroundImage: NetworkImage(r['USER_PHOTO'])),
          title: Text(r['USER'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          subtitle: Text(r['review']),
          trailing: Text("⭐ ${r['rating']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
        )).toList()
      ],
    );
  }

  // --- COMPLAINT MODAL ---
  void _showComplaintModal() {
    TextEditingController ctrl = TextEditingController();
    _bottomSheet(
        "Lodge Complaint",
        Column(
          children: [
            TextField(controller: ctrl, maxLines: 4, decoration: const InputDecoration(hintText: "Reason for report...", border: OutlineInputBorder())),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final sh = await SharedPreferences.getInstance();
                await http.post(Uri.parse('${sh.getString("url")}/ComplaintAgainstCompany/'),
                    body: {'lid': sh.getString("lid"), 'cid': widget.company['id'].toString(), 'complaint': ctrl.text});
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: crimsonRed, minimumSize: const Size(double.infinity, 50)),
              child: const Text("SUBMIT REPORT", style: TextStyle(color: Colors.white)),
            )
          ],
        )
    );
  }

  // --- REVIEW MODAL ---
  void _showReviewModal() {
    TextEditingController ctrl = TextEditingController();

    // Reset rating to 5 whenever we open the modal
    userRating = 5.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => StatefulBuilder( // <--- Add this Builder
        builder: (BuildContext context, StateSetter setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 30, right: 30, top: 30,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Write a Review",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navyDark)),
                const SizedBox(height: 10),

                // Interactive Stars
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [1, 2, 3, 4, 5].map((i) => IconButton(
                    icon: Icon(
                      Icons.star,
                      size: 35,
                      color: userRating >= i ? Colors.orange : Colors.grey.shade300,
                    ),
                    onPressed: () {
                      // Use setModalState to refresh the UI inside the BottomSheet
                      setModalState(() {
                        userRating = i.toDouble();
                      });
                    },
                  )).toList(),
                ),

                const SizedBox(height: 15),
                TextField(
                  controller: ctrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Share your experience...",
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (ctrl.text.isEmpty) {
                        return;
                      }
                      final sh = await SharedPreferences.getInstance();
                      var res = await http.post(
                        Uri.parse('${sh.getString("url")}/SendCompanyReview/'),
                        body: {
                          'lid': sh.getString("lid"),
                          'cid': widget.company['id'].toString(),
                          'review': ctrl.text,
                          'rating': userRating.toString()
                        },
                      );
                      if (jsonDecode(res.body)['status'] == 'ok') {
                        Navigator.pop(context);
                        fetchCompanyData(); // Refresh the reviews list
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navyDark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: const Text("POST REVIEW", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  void _bottomSheet(String title, Widget body) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 30, right: 30, top: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            body,
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}