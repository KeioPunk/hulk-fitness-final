import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // KASUTAME SINU PILDIL OLNUD KOODE:
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyBEPYZDEQ46335uzyLaZmaMiAk4cR3YXcA",
      authDomain: "hulk-fitness-final.firebaseapp.com",
      projectId: "hulk-fitness-final",
      storageBucket: "hulk-fitness-final.firebasestorage.app",
      messagingSenderId: "30634476230",
      appId: "1:30634476230:web:e90e9b66f7b9ffdef1cdc7",
    ),
  );

  runApp(Provider(create: (_) => FirebaseService(), child: const HulkApp()));
}

class HulkApp extends StatelessWidget {
  const HulkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.orange,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.orange,
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<FirebaseService>(context);

    if (service.currentUser != null) {
      return const WorkoutListPage();
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.fitness_center, size: 100, color: Colors.orange),
            const SizedBox(height: 20),
            const Text(
              "HULK FITNESS",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _email,
              decoration: const InputDecoration(
                labelText: "E-mail",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pass,
              decoration: const InputDecoration(
                labelText: "Parool",
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 24),

            if (_isLoading)
              const CircularProgressIndicator(color: Colors.orange)
            else
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () async {
                    setState(() => _isLoading = true);
                    final user = await service.signInOrSignUp(
                      _email.text.trim(),
                      _pass.text.trim(),
                    );

                    if (!context.mounted) return;

                    setState(() => _isLoading = false);

                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Sisselogimine ebaõnnestus! Kontrolli Firebase Authentication seadeid.",
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text("SISENE JÕUSAALI"),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class WorkoutListPage extends StatelessWidget {
  const WorkoutListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<FirebaseService>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("MINU TRENNID"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => service.signOut(),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: service.getWorkouts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Nimekiri on tühi."));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              return ListTile(
                leading: const Icon(Icons.flash_on, color: Colors.orange),
                title: Text(doc['name']),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WorkoutDetailPage(name: doc['name']),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: () => _showAddDialog(context, service),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  void _showAddDialog(BuildContext context, FirebaseService service) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Lisa uus trenn"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "nt: Rinnapäev"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tühista"),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                service.addWorkout(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text("Salvesta"),
          ),
        ],
      ),
    );
  }
}

class WorkoutDetailPage extends StatelessWidget {
  final String name;
  const WorkoutDetailPage({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: Center(child: Text("Detailid: $name")),
    );
  }
}
