import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatPage extends StatefulWidget {
  final String companyId;
  final String companyName;
  final String companyPhotoUrl;

  const ChatPage({
    Key? key,
    required this.companyId,
    required this.companyName,
    required this.companyPhotoUrl,
  }) : super(key: key);

  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with SingleTickerProviderStateMixin {
  // Brand Identity Colors
  static const Color navyDark = Color(0xFF0F172A);
  static const Color crimsonRed = Color(0xFFDC2626);
  static const Color techBlue = Color(0xFF38BDF8);
  static const Color bgLight = Color(0xFFF8FAFC);

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  List<Map<String, dynamic>> _messages = [];
  String? _userId;
  String? _baseUrl;
  String? _lid;
  bool _isInitialLoading = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _initializeSharedPreferences();

    // Auto-polling for real-time feel
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 4));
      if (mounted) {
        await _fetchMessages(isInitial: false);
        return true;
      }
      return false;
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _initializeSharedPreferences() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    setState(() {
      _userId = sh.getString('lid') ?? '';
      _baseUrl = sh.getString('url') ?? '';
      _lid = sh.getString('lid') ?? '';
    });
    await _fetchMessages(isInitial: true);
  }

  Future<void> _fetchMessages({required bool isInitial}) async {
    if (_lid == null || _baseUrl == null) return;
    if (isInitial) setState(() => _isInitialLoading = true);

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/User_viewchat/'),
        body: {'from_id': _lid, 'to_id': widget.companyId},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          final newMessages = List<Map<String, dynamic>>.from(data['data']);
          if (_messages.length != newMessages.length) {
            setState(() => _messages = newMessages);
            _scrollToBottom();
          }
        }
      }
    } catch (e) {
      debugPrint("Fetch Error: $e");
    } finally {
      if (isInitial) setState(() => _isInitialLoading = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;
    setState(() => _isSending = true);

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/User_sendchat/'),
        body: {
          'from_id': _lid,
          'to_id': widget.companyId,
          'message': _messageController.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        _messageController.clear();
        await _fetchMessages(isInitial: false);
      }
    } finally {
      setState(() => _isSending = false);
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
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: techBlue,
              backgroundImage: NetworkImage(widget.companyPhotoUrl),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.companyName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                  const Text('Recruitment Representative',
                      style: TextStyle(fontSize: 10, color: techBlue, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isInitialLoading
                ? const Center(child: CircularProgressIndicator(color: techBlue))
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['from'].toString() == _userId;
                return _buildChatBubble(msg['msg'], isMe, msg['date']);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isMe, String date) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isMe ? navyDark : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 18),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)],
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(text, style: TextStyle(color: isMe ? Colors.white : navyDark, fontSize: 14, height: 1.4)),
            const SizedBox(height: 4),
            Text(DateFormat('hh:mm a').format(DateTime.parse(date)),
                style: TextStyle(fontSize: 9, color: isMe ? techBlue : Colors.grey, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(color: bgLight, borderRadius: BorderRadius.circular(15)),
              child: TextField(
                controller: _messageController,
                focusNode: _focusNode,
                decoration: const InputDecoration(hintText: "Type your message...", border: InputBorder.none, hintStyle: TextStyle(fontSize: 14)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _isSending ? null : _sendMessage,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: navyDark, shape: BoxShape.circle),
              child: _isSending
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: techBlue, strokeWidth: 2))
                  : const Icon(Icons.send_rounded, color: techBlue, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}