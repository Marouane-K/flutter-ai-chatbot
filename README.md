# Chatbot Gemini (Flutter Web)

Application web Flutter : un chatbot qui utilise l'API Gemini, avec saisie vocale (micro) et navigation entre plusieurs écrans (TP Navigation, Atelier 5).

## Fonctionnalités
- Chat avec Gemini : champ de texte, bouton Envoyer (ou Entrée), liste des messages.
- Micro : reconnaissance vocale (`speech_to_text`), le texte est écrit dans le champ de saisie.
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

## Structure
| Fichier | Contenu |
|---|---|
| `lib/main.dart` | `main()` avec `routes` et `onGenerateRoute`, `_buildPageRoute` (animation), `HomeScreen` (barre de navigation), `AccueilPage`, `RecherchePage`, `ProfilPage`, `ThirdScreen`, `Message`, `ChatPage` (assistant vocal) |
| `lib/menu.dart` | `Menu` : le Drawer (avatar, nom, entrées de navigation) |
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
