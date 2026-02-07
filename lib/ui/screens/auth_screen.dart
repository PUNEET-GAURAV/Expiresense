import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expscanner/data/repositories/auth_repository.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF6366F1).withOpacity(0.8),
              const Color(0xFFEC4899).withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                elevation: 12,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: const BoxDecoration(
                              color: Color(0xFF67B7D1),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 70,
                            height: 70,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.access_time_filled_rounded, size: 40, color: Color(0xFF333333)),
                          ),
                          Transform.rotate(
                            angle: -0.5,
                            child: Icon(Icons.sync_rounded, size: 130, color: const Color(0xFF333333).withOpacity(0.8)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'ExpireSensor',
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1, color: Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 48),
                      const Text("Welcome", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text("Sign in with your Google account", style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 4),
                      const Text("New users will create an account automatically", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                              try {
                                  await context.read<AuthRepository>().signInWithGoogle();
                              } catch (e) {
                                  if(context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                                  }
                              }
                          },
                          icon: const Icon(Icons.g_mobiledata, size: 32, color: Colors.red),
                          label: const Text('Sign in with Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                          style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              side: const BorderSide(color: Colors.grey)
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
