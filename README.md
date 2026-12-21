# Chatbot Gemini (Flutter + Firebase)

Application Flutter : un chatbot qui utilise l'API Gemini, avec saisie vocale (micro), navigation entre plusieurs écrans (TP Navigation, Atelier 5) et connexion à Firebase. Testée sur le web ; les dossiers Android et iOS sont configurés mais pas encore testés.

## Fonctionnalités
- Chat avec Gemini : champ de texte, bouton Envoyer (ou Entrée), liste des messages.
- Micro : reconnaissance vocale (`speech_to_text`), le texte est écrit dans le champ de saisie.
- Firebase : projet `AssistantVocal` relié à l'application et initialisé au démarrage (`firebase_core`, `firebase_auth`).
- Navigation : routes nommées, routes non nommées, animation de glissement, Drawer, barre de navigation inférieure.

## Installation
1. Installer Flutter, puis les dépendances :
   ```
   flutter pub get
   ```
2. Copier `.env.example` en `.env` et renseigner la clé :
   ```
   GEMINI_API_KEY=ta_cle_ici
   GEMINI_MODEL=gemini-3.5-flash-lite
   ```
   Si le modèle est refusé par l'API, changer `GEMINI_MODEL`.
3. Lancer (Chrome ou Edge, la reconnaissance vocale ne marche pas sous Firefox) :
   ```
   flutter run -d chrome
   ```

> Sur le web, le fichier `.env` est embarqué dans l'application : la clé est visible dans le navigateur. À utiliser en local, ne pas publier avec une vraie clé. `.env` est dans `.gitignore`.

## Firebase
La configuration a été générée avec FlutterFire CLI (`lib/firebase_options.dart`, `firebase.json`, `android/app/google-services.json`).

Pour relier l'application à un autre projet Firebase :
```
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

`main()` appelle `WidgetsFlutterBinding.ensureInitialized()` puis `Firebase.initializeApp(...)` avant `runApp`.

À faire (cours Authentication) : la méthode E-mail / Mot de passe, l'écran d'inscription et de connexion (`createUserWithEmailAndPassword`, `signInWithEmailAndPassword`, `signOut`) et le suivi de l'état avec `authStateChanges()`.

## Structure
| Fichier | Contenu |
|---|---|
| `lib/main.dart` | `main()` avec `routes` et `onGenerateRoute`, `_buildPageRoute` (animation), `HomeScreen` (barre de navigation), `AccueilPage`, `RecherchePage`, `ProfilPage`, `ThirdScreen`, `Message`, `ChatPage` (assistant vocal) |
| `lib/menu.dart` | `Menu` : le Drawer (avatar, nom, entrées de navigation) |
| `lib/firebase_options.dart` | Configuration Firebase générée |
| `.env` / `.env.example` | Clé API et nom du modèle |
| `TP_Navigation_Notes.pdf` | Notes du TP : remarques de la prof, ce qui a été fait, réponses aux questions |

## Navigation (résumé)
- `'/'` : `HomeScreen` (dans `routes`).
- `'/second'` : `ChatPage`, glissement depuis la droite (`onGenerateRoute`).
- `'/third'` : `ThirdScreen`, glissement depuis le bas (`onGenerateRoute`).
- L'écran d'accueil montre les cas à essayer : route nommée + animation, route non nommée + transition simple, route non nommée + animation.

## Reste à faire
- 4e onglet « Paramètres » (`Icons.settings`) et pages du Drawer si demandées.
- Autres animations : fondu, `SharedAxisTransition`, sans animation.
- Streaming Gemini avec `StreamBuilder` (non fait : la réponse arrive en un seul bloc).
