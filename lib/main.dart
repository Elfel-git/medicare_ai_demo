import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart'; // Để dùng biến kIsWeb

// --- CẤU HÌNH ---
//Dán API Key 
const String YOUR_GEMINI_API_KEY = "outdated"; 

void main() {
  runApp(const MediCareApp());
}

class MediCareApp extends StatelessWidget {
  const MediCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediCare TES',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6592E6)),
      ),
      home: const HomeScreen(),
    );
  }
}

// ==========================================
// MÀN HÌNH CHÍNH (HOME) - MENU ĐIỀU HƯỚNG
// ==========================================
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            // [SỬA 1] Dùng ảnh nền local
            image: AssetImage('assets/background.png'), 
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                // Mascot lớn ở trang chủ
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0,10))]
                  ),
                  child: const CircleAvatar(
                    radius: 80,
                    backgroundColor: Colors.white,
                    // [SỬA 2] Dùng ảnh mascot local
                    backgroundImage: AssetImage('assets/mascot.png'), 
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "MediCare AI",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5),
                ),
                const Text(
                  "Trợ lý sức khỏe của bạn",
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const Spacer(),
                
                // Nút 1: Chatbot
                _buildMenuButton(
                  context,
                  icon: Icons.chat_bubble_outline,
                  label: "Trò chuyện với TES",
                  desc: "Hỏi đáp thuốc & sức khỏe",
                  color: Colors.blue.shade600,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen())),
                ),
                const SizedBox(height: 16),
                
                // Nút 2: AI OCR
                _buildMenuButton(
                  context,
                  icon: Icons.document_scanner_outlined,
                  label: "Quét Đơn Thuốc",
                  desc: "Đọc chữ bác sĩ bằng AI",
                  color: const Color(0xFFE74C3C), // Màu đỏ san hô
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OcrScreen())),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, {required IconData icon, required String label, required String desc, required Color color, required VoidCallback onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 5,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
                  Text(desc, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                ],
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// TÍNH NĂNG 1: AI CHATBOT (GIAO DIỆN TES)
// ==========================================
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  late final GenerativeModel _model;
  late final ChatSession _chat;

  @override
  void initState() {
    super.initState();
    _model = GenerativeModel(model: 'models/gemini-2.5-flash', apiKey: YOUR_GEMINI_API_KEY);
    _chat = _model.startChat(history: [
      Content.text("Bạn là TES - Trợ lý y tế. Trả lời ngắn gọn, thân thiện. Luôn nhắc hỏi bác sĩ."),
    ]);
    _messages.insert(0, ChatMessage(text: "Chào bạn! Tôi là TES. Tôi có thể giúp gì cho sức khỏe của bạn hôm nay?", isUser: false));
  }

  Future<void> _sendMessage() async {
    if (_controller.text.isEmpty) return;
    final text = _controller.text;
    setState(() {
      _messages.insert(0, ChatMessage(text: text, isUser: true));
      _isLoading = true;
    });
    _controller.clear();

    try {
      final response = await _chat.sendMessage(Content.text(text));
      setState(() {
        _messages.insert(0, ChatMessage(text: response.text ?? "Lỗi phản hồi", isUser: false));
      });
    } catch (e) {
      setState(() {
        _messages.insert(0, ChatMessage(text: "Lỗi kết nối: $e", isUser: false));
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            // [SỬA 3] Dùng ảnh nền local cho màn hình chat luôn cho đồng bộ
            image: AssetImage('assets/background.png'), 
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              // [SỬA 4] Dùng ảnh mascot local
              Image.asset('assets/mascot.png', height: 120), 
              const Text("TES", style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2)),
              const SizedBox(height: 20),

              Expanded(
                child: ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) => ChatBubble(message: _messages[index]),
                ),
              ),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text("TES đang suy nghĩ...", style: TextStyle(color: Colors.white70)),
                ),

              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0,5))],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: "Message...",
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    Icon(Icons.mic_none, color: Colors.grey[600]),
                    const SizedBox(width: 10),
                    Icon(Icons.emoji_emotions_outlined, color: Colors.grey[600]),
                    const SizedBox(width: 10),
                    IconButton(
                      icon: const Icon(Icons.send_rounded),
                      color: const Color(0xFF6592E6),
                      onPressed: _isLoading ? null : _sendMessage,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget Bong bóng chat
class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              // [SỬA 5] Avatar nhỏ trong chat cũng dùng mascot local
              backgroundImage: AssetImage('assets/mascot.png'),
            ),
            const SizedBox(width: 8),
          ],

          Flexible(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isUser 
                    ? const Color(0xFF8CABFF).withOpacity(0.9) 
                    : Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: isUser ? const Radius.circular(20) : const Radius.circular(4),
                  bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(20),
                ),
              ),
              child: Text(
                message.text,
                style: TextStyle(color: isUser ? Colors.white : Colors.black87, fontSize: 15),
              ),
            ),
          ),

          if (isUser) ...[
            const SizedBox(width: 8),
            const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFF4D03F),
              child: Icon(Icons.person, color: Colors.white, size: 20),
            ),
          ],
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

// ==========================================
// TÍNH NĂNG 2: AI OCR SCANNER (QUÉT ĐƠN THUỐC)
// ==========================================
class OcrScreen extends StatefulWidget {
  const OcrScreen({super.key});

  @override
  State<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends State<OcrScreen> {
  File? _image;
  String _result = "";
  bool _scanning = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _result = "";
      });
    }
  }

  Future<void> _scanPrescription() async {
    if (_image == null) return;
    setState(() {
      _scanning = true;
      _result = "TES đang đọc chữ bác sĩ...";
    });

    try {
      final model = GenerativeModel(model: 'models/gemini-2.5-flash', apiKey: YOUR_GEMINI_API_KEY);
      final imageBytes = await _image!.readAsBytes();
      final content = Content.multi([
        TextPart("Hãy đóng vai dược sĩ. Đọc đơn thuốc này và liệt kê: Tên thuốc, Liều lượng, Cách dùng. Định dạng ngắn gọn."),
        DataPart('image/jpeg', imageBytes),
      ]);

      final response = await model.generateContent([content]);
      setState(() => _result = response.text ?? "Không đọc được.");
    } catch (e) {
      setState(() => _result = "Lỗi: $e");
    } finally {
      setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quét Đơn Thuốc"), elevation: 1),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: _image == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, size: 60, color: Colors.grey[400]),
                        const SizedBox(height: 10),
                        Text("Chụp ảnh đơn thuốc", style: TextStyle(color: Colors.grey[600])),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                                            // Thay thế dòng: child: Image.file(_image!, fit: BoxFit.cover),
                      // Bằng đoạn này:

                      child: kIsWeb
                          ? Image.network(_image!.path, fit: BoxFit.cover) // Nếu là Web
                          : Image.file(_image!, fit: BoxFit.cover),        // Nếu là Mobile
                    ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Camera"),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text("Thư viện"),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: (_image != null && !_scanning) ? _scanPrescription : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE74C3C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _scanning 
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text("GIẢI MÃ ĐƠN THUỐC", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 30),
            if (_result.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: const [Icon(Icons.health_and_safety, color: Colors.blue), SizedBox(width: 10), Text("Kết quả phân tích:", style: TextStyle(fontWeight: FontWeight.bold))]),
                    const Divider(),
                    Text(_result, style: const TextStyle(fontSize: 16, height: 1.5)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}