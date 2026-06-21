import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodel/auth_controller.dart';

class SplashAuthGate extends ConsumerWidget {
  const SplashAuthGate({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        // Si hay usuario, ir a chat-list, si no, ir a login
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (user != null) {
            context.go('/chat-list');
          } else {
            context.go('/login');
          }
        });

        return Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
      loading: () {
        return Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
      error: (error, stackTrace) {
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text('Error de autenticación'),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.go('/login'),
                  child: Text('Ir a Login'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
