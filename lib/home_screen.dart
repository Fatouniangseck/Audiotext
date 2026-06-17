import 'package:audio_text_converter_complete/screens/speech_to_text_screen.dart';
import 'package:audio_text_converter_complete/screens/text_to_speech_screen.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text.rich(
            TextSpan(
              children: [
                WidgetSpan(
                  child: Icon(Icons.auto_awesome, size: 28),
                ),
                TextSpan(text: ' AudioText Converter'),
              ],
            ),
          ),
          centerTitle: true,
          bottom: TabBar(
            indicatorWeight: 4,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: Theme.of(context).colorScheme.secondary,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            tabs: const [
              Tab(icon: Icon(Icons.mic), text: 'Parole → Texte'),
              Tab(icon: Icon(Icons.record_voice_over), text: 'Texte → Parole'),
            ],
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.1),
              ],
            ),
          ),
          child: const TabBarView(
            children: [
              SpeechToTextScreen(),
              TextToSpeechScreen(),
            ],
          ),
        ),
      ),
    );
  }
}