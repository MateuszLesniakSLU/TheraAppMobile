import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.teal),
            child: Text(
              "TheraApp Menu",
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Strona główna"),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false);
            },
          ),
          ListTile(
            leading: const Icon(Icons.assignment),
            title: const Text("Wypełnij ankietę"),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/survey', (r) => false);
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text("Historia ankiet"),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/history', (r) => false);
            },
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text("Statystyki"),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/stats', (r) => false);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text("Ustawienia"),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/settings', (r) => false);
            },
          ),
        ],
      ),
    );
  }
}
