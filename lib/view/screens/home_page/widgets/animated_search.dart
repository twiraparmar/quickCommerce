import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../search/search_screen.dart';

class AnimatedSearchBarHint extends StatefulWidget {
  const AnimatedSearchBarHint({Key? key}) : super(key: key);

  @override
  State<AnimatedSearchBarHint> createState() => _AnimatedSearchBarHintState();
}

class _AnimatedSearchBarHintState extends State<AnimatedSearchBarHint> {
  final List<String> searchSuggestions = [
    'Search "Fruits"',
    'Search "Vegetables"',
    'Search "Dairy Products"',
    'Search "Personal Care"',
    'Search "Home Essentials"',
  ];

  late stt.SpeechToText _speech;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initializeSpeech();
  }

  void _initializeSpeech() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done') {
          setState(() {
            _isListening = false;
          });
        }
      },
      onError: (error) {
        setState(() {
          _isListening = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $error')),
        );
      },
    );

    if (!available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech recognition not available')),
      );
    }
  }

  void _startListening() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) {
            // You can navigate to search page with the result or handle it as needed
            if (result.finalResult) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SearchPage(), // Remove initialQuery parameter
                ),
              );
              // You might want to pass the recognized text through a different method
              // like using a state management solution or callback
            }
          },

          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 5),
          partialResults: true,
          localeId: 'en_US',
        );
      }
    }
  }

  void _stopListening() {
    if (_isListening) {
      _speech.stop();
      setState(() => _isListening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => SearchPage()),
        );
      },

      child: Container(
        height: 40,
       // margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: Colors.grey),
            const SizedBox(width: 10),
            Expanded(
              child: AnimatedTextKit(
                animatedTexts: searchSuggestions
                    .map((text) => FadeAnimatedText(
                  text,
                  textStyle: const TextStyle(
                    fontSize: 16.0,
                    color: Colors.grey,
                  ),
                  duration: const Duration(seconds: 3),
                ))
                    .toList(),
                repeatForever: true,
                pause: const Duration(milliseconds: 500),
                isRepeatingAnimation: true,
              ),
            ),


            // Microphone Icon Button
            GestureDetector(
              onTap: () {
                if (_isListening) {
                  _stopListening();
                } else {
                  _startListening();
                }
              },
              child: Icon(
                _isListening ? Icons.mic : Icons.mic_none,
                color: _isListening ? Colors.orange : Colors.grey,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }
}