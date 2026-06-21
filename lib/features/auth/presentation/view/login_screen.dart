import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import '../viewmodel/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  bool _saveCredentials = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    
    // ✅ Verificar disponibilidad de biometría al iniciar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBiometricAvailability();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ✅ Método para verificar biometría
  Future<void> _checkBiometricAvailability() async {
    final notifier = ref.read(authFormProvider.notifier);
    await notifier.checkBiometricAvailability();
    
    // ✅ Forzar rebuild después de verificar
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final authForm = ref.watch(authFormProvider);
    
    // ✅ Print para depuración
    print('🔍 isBiometricAvailable: ${authForm.isBiometricAvailable}');

    ref.listen(authFormProvider, (previous, next) {
      if (next.user != null && next.errorMessage == null) {
        context.go('/chat-list');
      }
    });

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          final shouldPop = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Salir de la app'),
              content: const Text('¿Estás seguro de que quieres salir?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Salir'),
                ),
              ],
            ),
          ) ?? false;
          
          if (shouldPop) {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Iniciar Sesión'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              Text(
                'Chat App',
                style: Theme.of(context).textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              // 📧 Campo de correo
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Correo',
                  hintText: 'tu@email.com',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              // 🔒 Campo de contraseña
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),

              // ✅ Checkbox para guardar credenciales
              Row(
                children: [
                  Checkbox(
                    value: _saveCredentials,
                    onChanged: (value) {
                      setState(() {
                        _saveCredentials = value ?? false;
                      });
                    },
                  ),
                  const Text('Guardar credenciales para inicio rápido'),
                ],
              ),
              const SizedBox(height: 16),

              // ✅ Botón de inicio de sesión con huella
              // Se muestra SOLO si la biometría está disponible
              if (authForm.isBiometricAvailable)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: ElevatedButton.icon(
                    onPressed: authForm.isLoading
                        ? null
                        : () {
                            ref.read(authFormProvider.notifier).signInWithBiometrics();
                          },
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Iniciar sesión con huella'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),

              // ❌ Mensaje de error
              if (authForm.errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    authForm.errorMessage!,
                    style: TextStyle(color: Colors.red.shade900),
                  ),
                ),
              const SizedBox(height: 16),

              // 📨 Botón de inicio de sesión
              ElevatedButton(
                onPressed: authForm.isLoading
                    ? null
                    : () {
                        ref.read(authFormProvider.notifier).signIn(
                              email: _emailController.text,
                              password: _passwordController.text,
                              saveCredentials: _saveCredentials,
                            );
                      },
                child: authForm.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Iniciar Sesión'),
              ),
              const SizedBox(height: 16),

              // 🔗 Link a registro
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿No tienes cuenta? '),
                  TextButton(
                    onPressed: () => context.go('/register'),
                    child: const Text('Registrate'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}