import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'song_list_screen.dart';


class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  _AuthPageState createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String status = "";

  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Authentifizierung")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: "Email",
                hintText: "name@example.com",
              ),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: "Passwort"),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                try {
                  final cred = await _auth.createUserWithEmailAndPassword(
                    email: emailController.text.trim(),
                    password: passwordController.text.trim(),
                  );

                  // Debug-Ausgabe
                  print("User created: ${cred.user?.uid}");

                  // Weiterleitung NUR wenn kein Fehler
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SongListScreen(),
                    ),
                  );
                } on FirebaseAuthException catch (e) {
                  setState(() {
                    status = "Auth-Fehler: ${e.code} – ${e.message}";
                  });
                  print("Auth error: ${e.code} – ${e.message}");
                } catch (e) {
                  setState(() {
                    status = "Unbekannter Fehler: $e";
                  });
                  print("Unknown error: $e");
                }
              },
              child: const Text("Registrieren"),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _auth.signInWithEmailAndPassword(
                    email: emailController.text.trim(),
                    password: passwordController.text.trim(),
                  );

                  // Weiterleitung nach Login
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SongListScreen(),
                    ),
                  );
                } catch (e) {
                  setState(() => status = "Fehler: $e");
                }
              },
              child: const Text("Login"),
            ),
            ElevatedButton(
              onPressed: () async {
                await _auth.signOut();
                setState(() => status = "Abgemeldet");
              },
              child: const Text("Logout"),
            ),
            const SizedBox(height: 20),
            Text(status),
          ],
        ),
      ),
    );
  }
}
