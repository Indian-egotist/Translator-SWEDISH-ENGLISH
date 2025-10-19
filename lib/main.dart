import 'package:flutter/material.dart';
import 'package:translator/translator.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(const TranslationApp());
}

class TranslationApp extends StatelessWidget {
  const TranslationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Translation App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
      home: const TranslationScreen(),
    );
  }
}

class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  // Existing state variables
  String _fromLanguage = 'Swedish';
  String _toLanguage = 'English';
  final List<String> _languages = ['Swedish', 'Hindi', 'English'];
  final TextEditingController _inputController = TextEditingController();
  String _outputText = 'Translation will appear here...';
  final Map<String, String> _languageCodes = {
    'Swedish': 'sv', 'Hindi': 'hi', 'English': 'en'
  };

  // New state variables for voice features
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  /// Initializes the speech-to-text engine.
  void _initSpeech() async {
    await _speechToText.initialize();
  }

  /// Starts listening for speech and updates the input text field.
  void _startListening() async {
    if (!_isListening) {
      bool available = await _speechToText.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speechToText.listen(
          onResult: (result) => setState(() {
            _inputController.text = result.recognizedWords;
          }),
        );
      }
    }
  }

  /// Stops the speech-to-text engine.
  void _stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      setState(() => _isListening = false);
    }
  }

  /// Speaks the translated text using the text-to-speech engine.
  Future<void> _speak() async {
    if (_outputText.isNotEmpty && _outputText != 'Translation will appear here...') {
      await _flutterTts.setLanguage(_languageCodes[_toLanguage]!);
      await _flutterTts.speak(_outputText);
    }
  }

  void _swapLanguages() {
    setState(() {
      final temp = _fromLanguage;
      _fromLanguage = _toLanguage;
      _toLanguage = temp;
    });
  }

  void _translateText() async {
    if (_inputController.text.isEmpty) {
      setState(() => _outputText = 'Please enter text to translate.');
      return;
    }
    setState(() => _outputText = 'Translating...');
    final translator = GoogleTranslator();
    final fromCode = _languageCodes[_fromLanguage]!;
    final toCode = _languageCodes[_toLanguage]!;
    try {
      final translation = await translator.translate(
        _inputController.text, from: fromCode, to: toCode,
      );
      setState(() => _outputText = translation.text);
    } catch (e) {
      setState(() => _outputText = 'Error: Could not translate. Check internet connection.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Translate'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Input Area
            Card(
              elevation: 2.0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: TextField(
                  controller: _inputController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Enter text to translate...',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Language Selection
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLanguageSelector(_fromLanguage, (newValue) {
                  setState(() => _fromLanguage = newValue!);
                }),
                IconButton(
                  icon: const Icon(Icons.swap_horiz, color: Colors.blue),
                  onPressed: _swapLanguages,
                  tooltip: 'Swap languages',
                ),
                _buildLanguageSelector(_toLanguage, (newValue) {
                  setState(() => _toLanguage = newValue!);
                }),
              ],
            ),
            const SizedBox(height: 20),
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _translateText,
                    icon: const Icon(Icons.translate),
                    label: const Text('Translate'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Microphone button with animation
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTapDown: (_) => _startListening(),
                    onTapUp: (_) => _stopListening(),
                    onTapCancel: () => _stopListening(),
                    customBorder: const CircleBorder(), // Makes the splash effect circular
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _isListening ? Colors.red.withOpacity(0.2) : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    child: Icon(
                      Icons.mic,
                      size: 30,
                      color: _isListening ? Colors.red : Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                )],
            ),
            const SizedBox(height: 20),
            // Output Area
            Card(
              elevation: 0,
              color: Colors.grey[200],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
              child: Container(
                padding: const EdgeInsets.all(16.0),
                width: double.infinity,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _outputText,
                        style: TextStyle(fontSize: 16, color: Colors.grey[800]),
                      ),
                    ),
                    // Speaker button
                    IconButton(
                      onPressed: _speak,
                      icon: const Icon(Icons.volume_up),
                      color: Colors.black54,
                      tooltip: 'Listen to translation',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(String value, ValueChanged<String?> onChanged) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            icon: const Icon(Icons.arrow_drop_down),
            onChanged: onChanged,
            items: _languages.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
          ),
        ),
      ),
    );
  }
}