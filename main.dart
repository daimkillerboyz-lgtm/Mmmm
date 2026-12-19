import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const FriendApp());

class FriendApp extends StatelessWidget {
  const FriendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0B1E),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _controller = TextEditingController(
    text: 'Hi! I am your friend. Tap the button and I will talk to you.',
  );
  bool _speaking = false;
  String _status = 'Mic button dabao';

  @override
  void initState() {
    super.initState();
    _setupTts();
  }

  Future<void> _setupTts() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.15);
      _tts.setStartHandler(() => setState(() {
            _speaking = true;
            _status = 'Bol rahi hoon...';
          }));
      _tts.setCompletionHandler(() => setState(() {
            _speaking = false;
            _status = 'Mic button dabao';
          }));
      _tts.setErrorHandler((msg) => setState(() {
            _speaking = false;
            _status = 'Voice error: $msg';
          }));
    } catch (e) {
      setState(() => _status = 'TTS setup error: $e');
    }
  }

  Future<void> _speak() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    if (_speaking) {
      await _tts.stop();
      return;
    }
    await _tts.speak(text);
  }

  @override
  void dispose() {
    _tts.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Text(
                'Meri Dost',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(_status, style: const TextStyle(color: Colors.white70)),
              const Spacer(),
              GestureDetector(
                onTap: _speak,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _speaking ? 170 : 140,
                  height: _speaking ? 170 : 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8E54E9), Color(0xFF4776E6)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8E54E9)
                            .withOpacity(_speaking ? 0.7 : 0.35),
                        blurRadius: _speaking ? 50 : 25,
                      ),
                    ],
                  ),
                  child: Icon(
                    _speaking ? Icons.stop : Icons.mic,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              TextField(
                controller: _controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Ye likha hua bolegi',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
