import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class TextToSpeechScreen extends StatefulWidget {
  const TextToSpeechScreen({super.key});

  @override
  State<TextToSpeechScreen> createState() => _TextToSpeechScreenState();
}

class _TextToSpeechScreenState extends State<TextToSpeechScreen> {
  final FlutterTts flutterTts = FlutterTts();
  final TextEditingController textController = TextEditingController();
  String selectedLanguage = 'fr-FR';
  bool isSpeaking = false;
  double volume = 1.0;
  double pitch = 1.0;
  double speechRate = 0.5;
  bool isLoading = false;

  final Map<String, String> languages = {
    'fr-FR': 'Français',
    'en-US': 'Anglais (États-Unis)',
    'en-GB': 'Anglais (Royaume-Uni)',
    'es-ES': 'Espagnol (Espagne)',
    'de-DE': 'Allemand (Allemagne)',
    'it-IT': 'Italien (Italie)',
    'pt-BR': 'Portugais (Brésil)',
    'ar-SA': 'Arabe (Arabie Saoudite)',
    'wo-SE': 'Wolof (Sénégal)',
  };

  @override
  void initState() {
    super.initState();
    _initializeTts();
    textController.addListener(() => setState(() {}));
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await Permission.microphone.request();
    await Permission.storage.request();
  }

  Future<void> _initializeTts() async {
    await flutterTts.setLanguage(selectedLanguage);
    await flutterTts.setVolume(volume);
    await flutterTts.setPitch(pitch);
    await flutterTts.setSpeechRate(speechRate);

    flutterTts.setStartHandler(() => setState(() {
          isSpeaking = true;
          isLoading = false;
        }));
    flutterTts.setCompletionHandler(() => setState(() => isSpeaking = false));
    flutterTts.setErrorHandler((msg) {
      setState(() {
        isSpeaking = false;
        isLoading = false;
      });
      _showSnackBar('Erreur: $msg');
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _speak() async {
    if (textController.text.trim().isEmpty) {
      _showSnackBar('Veuillez entrer du texte à prononcer');
      return;
    }

    setState(() => isLoading = true);
    await flutterTts.speak(textController.text);
  }

  Future<void> _stopSpeaking() async {
    await flutterTts.stop();
    setState(() {
      isSpeaking = false;
      isLoading = false;
    });
  }

  Future<void> _saveAudio() async {
    if (textController.text.trim().isEmpty) {
      _showSnackBar('Aucun texte à enregistrer');
      return;
    }

    final status = await Permission.storage.status;
    if (!status.isGranted) {
      await Permission.storage.request();
      return;
    }

    setState(() => isLoading = true);

    try {
      final directory = await getTemporaryDirectory();
      final audioFile = File('${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.wav');
      
      await flutterTts.synthesizeToFile(
        textController.text,
        audioFile.path,
      );
      
      if (mounted) {
        setState(() => isLoading = false);
        _showSnackBar('Audio enregistré avec succès');
        await Share.shareXFiles(
          [XFile(audioFile.path)],
          text: 'Voici le fichier audio généré',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        _showSnackBar('Erreur lors de l\'enregistrement: $e');
      }
    }
  }

  void _shareText() {
    if (textController.text.trim().isEmpty) {
      _showSnackBar('Aucun texte à partager');
      return;
    }
    Share.share(
      textController.text,
      subject: 'Texte généré par l\'application',
    );
  }

  @override
  void dispose() {
    flutterTts.stop();
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Synthèse Vocale Avancée'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'Synthèse Vocale',
              applicationVersion: '1.0.0',
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Section Paramètres
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Sélection de la langue
                        _buildLanguageDropdown(),
                        const SizedBox(height: 20),
                        
                        // Paramètres vocaux
                        Text(
                          'PARAMÈTRES VOCAUX',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(height: 10),
                        
                        // Volume
                        _buildSliderSetting(
                          label: 'Volume',
                          value: volume,
                          icon: Icons.volume_up,
                          onChanged: (value) async {
                            setState(() => volume = value);
                            await flutterTts.setVolume(value);
                          },
                        ),
                        
                        // Vitesse
                        _buildSliderSetting(
                          label: 'Vitesse',
                          value: speechRate,
                          icon: Icons.speed,
                          onChanged: (value) async {
                            setState(() => speechRate = value);
                            await flutterTts.setSpeechRate(value);
                          },
                        ),
                        
                        // Hauteur
                        _buildSliderSetting(
                          label: 'Hauteur',
                          value: pitch,
                          icon: Icons.music_note,
                          onChanged: (value) async {
                            setState(() => pitch = value);
                            await flutterTts.setPitch(value);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Zone de texte
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'ENTRER VOTRE TEXTE',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                            if (textController.text.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                onPressed: () => textController.clear(),
                                tooltip: 'Effacer le texte',
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        
                        Container(
                          constraints: const BoxConstraints(minHeight: 150),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Theme.of(context).dividerColor,
                              width: 0.5,
                            ),
                          ),
                          child: TextField(
                            controller: textController,
                            maxLines: null,
                            minLines: 5,
                            keyboardType: TextInputType.multiline,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: 'Écrivez ou collez votre texte ici...',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(12),
                            ),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${textController.text.length} caractères',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Boutons d'action
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Bouton Lecture/Arrêt
                    FloatingActionButton(
                      heroTag: 'play_button',
                      onPressed: isSpeaking ? _stopSpeaking : _speak,
                      backgroundColor: isSpeaking ? Colors.red : Theme.of(context).primaryColor,
                      child: Icon(
                        isSpeaking ? Icons.stop : Icons.play_arrow,
                        color: Colors.white,
                      ),
                    ),
                    
                    // Bouton Sauvegarder
                    ElevatedButton.icon(
                      onPressed: _saveAudio,
                      icon: const Icon(Icons.save_alt),
                      label: const Text('SAUVEGARDER'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    
                    // Bouton Partager
                    ElevatedButton.icon(
                      onPressed: _shareText,
                      icon: const Icon(Icons.share),
                      label: const Text('PARTAGER'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }

  Widget _buildLanguageDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedLanguage,
      decoration: InputDecoration(
        labelText: 'Langue de synthèse',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      items: languages.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
      onChanged: (language) async {
        setState(() => selectedLanguage = language!);
        await flutterTts.setLanguage(language!);
      },
    );
  }

  Widget _buildSliderSetting({
    required String label,
    required double value,
    required IconData icon,
    required Function(double) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 14),
              ),
              const Spacer(),
              Text(
                value.toStringAsFixed(1),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Slider(
            value: value,
            min: label == 'Volume' ? 0.0 : 0.1,
            max: label == 'Hauteur' ? 2.0 : 1.0,
            divisions: 10,
            onChanged: onChanged,
            activeColor: Theme.of(context).primaryColor,
            inactiveColor: Colors.grey[300],
          ),
        ],
      ),
    );
  }
} 