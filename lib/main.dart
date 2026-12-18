import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart';

Future<void> main() async {
  await dotenv.load(fileName: '.env');
  runApp(const MaterialApp(home: ChatPage(), debugShowCheckedModeBanner: false));
}

// Un message = un texte + qui l'a écrit
class Message {
  final String text;
  final bool isUser;
  Message(this.text, this.isUser);
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final List<Message> messages = []; // tableau des messages affichés
  final controller = TextEditingController();
  final speech = SpeechToText();
  bool listening = false;
  bool loading = false;

  // ---- Micro : parole -> texte ----
  Future<void> toggleMic() async {
    if (listening) {
      await speech.stop();
      setState(() => listening = false);
      return;
    }
    final ok = await speech.initialize(
      onStatus: (s) {
        if (s == 'done' || s == 'notListening') setState(() => listening = false);
      },
    );
    if (!ok) return;
    setState(() => listening = true);
    speech.listen(
      listenOptions: SpeechListenOptions(localeId: 'fr_FR'),
      onResult: (r) => setState(() => controller.text = r.recognizedWords),
    );
  }

  // ---- Envoi du message à Gemini ----
  Future<void> send() async {
    final text = controller.text.trim();
    if (text.isEmpty || loading) return;
    controller.clear();
    setState(() {
      messages.add(Message(text, true));
      loading = true;
    });

    final key = dotenv.env['GEMINI_API_KEY'];
    final model = dotenv.env['GEMINI_MODEL'] ?? 'gemini-3.5-flash-lite';
    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$key');

    String answer;
    try {
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            for (final m in messages)
              {
                'role': m.isUser ? 'user' : 'model',
                'parts': [
                  {'text': m.text}
                ]
              }
          ]
        }),
      );
      final data = jsonDecode(res.body);
      answer = res.statusCode == 200
          ? data['candidates'][0]['content']['parts'][0]['text']
          : 'Erreur ${res.statusCode} : ${data['error']?['message']}';
    } catch (e) {
      answer = 'Erreur : $e';
    }

    setState(() {
      messages.add(Message(answer, false));
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chatbot Gemini')),
      body: Column(
        children: [
          // Liste des résultats
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, i) {
                final m = messages[i];
                return Align(
                  alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 600),
                    decoration: BoxDecoration(
                      color: m.isUser ? Colors.blue.shade100 : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SelectableText(m.text),
                  ),
                );
              },
            ),
          ),
          if (loading) const LinearProgressIndicator(),
          // Barre du bas : micro + champ texte + envoyer
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                IconButton(
                  onPressed: toggleMic,
                  icon: Icon(listening ? Icons.mic : Icons.mic_none),
                  color: listening ? Colors.red : null,
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onSubmitted: (_) => send(),
                    decoration: const InputDecoration(
                      hintText: 'Écris un message...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(onPressed: send, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
