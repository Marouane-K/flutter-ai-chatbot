import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart';

import 'firebase_options.dart';
import 'menu.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // prépare Flutter avant Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // initialise Firebase
  await dotenv.load(fileName: '.env');
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/', // écran de démarrage
      routes: {
        '/': (context) => const HomeScreen(), // écran 1 : accueil
      },
      // Routes avec animation personnalisée
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/second': // écran 2 : assistant vocal
            return _buildPageRoute(
              const ChatPage(),
              const Offset(1.0, 0.0), // glissement depuis la droite
            );
          case '/third': // écran 3
            return _buildPageRoute(
              const ThirdScreen(),
              const Offset(0.0, 1.0), // glissement depuis le bas
            );
          default:
            return null;
        }
      },
    ),
  );
}

// Écran 3 : troisième page, avec un bouton pour revenir à l'assistant vocal
class ThirdScreen extends StatelessWidget {
  const ThirdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Troisième Page')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Retour à l'assistant vocal"),
        ),
      ),
    );
  }
}

// Crée une route avec une transition de glissement (SlideTransition)
PageRouteBuilder _buildPageRoute(Widget page, Offset beginOffset) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final tween = Tween(begin: beginOffset, end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeInOut));
      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}

// Écran 1 : écran principal avec la barre de navigation inférieure
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0; // onglet actif
  final List<Widget> _pages = [
    const AccueilPage(),
    const RecherchePage(),
    const ProfilPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accueil')),
      drawer: const Menu(),
      body: _pages[_currentIndex], // affiche la page de l'onglet actif
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index; // change d'onglet et redessine
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Recherche'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

// Onglet 1 : les boutons de navigation vers l'assistant vocal
class AccueilPage extends StatelessWidget {
  const AccueilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 1) Route NOMMÉE + animation (onGenerateRoute → glissement)
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/second'),
            child: const Text("Route nommée + animation"),
          ),
          const SizedBox(height: 12),
          // 2) Route NON nommée + transition simple (par défaut)
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChatPage()),
            ),
            child: const Text("Route non nommée + transition simple"),
          ),
          const SizedBox(height: 12),
          // 3) Route NON nommée + animation (PageRouteBuilder direct)
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              _buildPageRoute(const ChatPage(), const Offset(0.0, 1.0)),
            ),
            child: const Text("Route non nommée + animation"),
          ),
        ],
      ),
    );
  }
}

// Onglet 2
class RecherchePage extends StatelessWidget {
  const RecherchePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Page Recherche', style: TextStyle(fontSize: 24)),
    );
  }
}

// Onglet 3
class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Page Profil', style: TextStyle(fontSize: 24)),
    );
  }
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
      appBar: AppBar(
        title: const Text('Chatbot Gemini'),
        actions: [
          // Bouton vers l'écran 3
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/third'),
            child: const Text('Troisième page'),
          ),
        ],
      ),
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
