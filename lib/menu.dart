import 'package:flutter/material.dart';

// Menu latéral (Drawer), utilisé dans main.dart : drawer: const Menu()
class Menu extends StatelessWidget {
  const Menu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            // Avatar : initiales de l'utilisateur
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text('NP', style: TextStyle(fontSize: 24, color: Colors.blue)),
            ),
            // Nom et prénom de l'utilisateur
            accountName: Text('Nom Prénom', style: TextStyle(fontSize: 18)),
            accountEmail: Text('nom.prenom@exemple.com'),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Accueil'),
            onTap: () {
              Navigator.pushNamed(context, '/');
            },
          ), 
          ExpansionTile(
            leading: const Icon(Icons.pages),
            title: const Text('Pages'),
            children: [
              ListTile(
                leading: const Icon(Icons.looks_one),
                title: const Text('Page 1'),
                onTap: () {
                  Navigator.pushNamed(context, '/second');
                },
              ),
              ListTile(
                leading: const Icon(Icons.looks_two),
                title: const Text('Page 2'),
                onTap: () {
                  Navigator.pushNamed(context, '/third');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
