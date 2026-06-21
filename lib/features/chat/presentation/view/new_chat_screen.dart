import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodel/chat_controller.dart';
import '../../../auth/presentation/viewmodel/auth_controller.dart';
import '../../../profile/presentation/viewmodel/profile_controller.dart';

class NewChatScreen extends ConsumerStatefulWidget {
  const NewChatScreen({super.key});

  @override
  ConsumerState<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends ConsumerState<NewChatScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final searchResults = ref.watch(searchUsersProvider(_searchQuery));
    final chatState = ref.watch(chatProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: Text('Not authenticated')),
          );
        }

        // ✅ Manejar el botón de atrás (vuelve a ChatList)
        return PopScope(
          canPop: true, // ✅ Permite volver a la pantalla anterior
          child: Scaffold(
            appBar: AppBar(
              title: const Text('New Chat'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/chat-list'),
              ),
            ),
            body: Column(
              children: [
                // 🔍 Campo de búsqueda
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar por email...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.trim();
                      });
                    },
                  ),
                ),

                // Mensaje de error
                if (chatState.errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: Colors.red.shade100,
                    child: Text(
                      chatState.errorMessage!,
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),

                // 📋 Resultados de búsqueda
                Expanded(
                  child: _searchQuery.isEmpty
                      ? const Center(
                          child: Text('Busca un usuario por email para empezar a chatear'),
                        )
                      : searchResults.when(
                          data: (users) {
                            // Filtrar al usuario actual
                            final filteredUsers = users.where((p) => p.uid != user.uid).toList();

                            if (filteredUsers.isEmpty) {
                              return const Center(
                                child: Text('No se encontraron usuarios'),
                              );
                            }

                            return ListView.builder(
                              itemCount: filteredUsers.length,
                              itemBuilder: (context, index) {
                                final profile = filteredUsers[index];

                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundImage: profile.photoUrl != null
                                        ? NetworkImage(profile.photoUrl!)
                                        : null,
                                    child: profile.photoUrl == null
                                        ? Text(profile.displayName[0].toUpperCase())
                                        : null,
                                  ),
                                  title: Text(profile.displayName),
                                  subtitle: Text(profile.email),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.chat, color: Colors.blue),
                                    onPressed: chatState.isSendingMessage
                                        ? null
                                        : () async {
                                            try {
                                              final chat = await ref
                                                  .read(chatProvider.notifier)
                                                  .createOrGetDirectChat(
                                                    userId: user.uid,
                                                    otherUserId: profile.uid,
                                                  );
                                              if (mounted) {
                                                context.go('/chat/${chat.id}');
                                              }
                                            } catch (e) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('Error: $e'),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                          },
                                  ),
                                );
                              },
                            );
                          },
                          loading: () => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          error: (error, stack) => Center(
                            child: Text('Error al buscar usuarios: $error'),
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        body: Center(child: Text('Error: $error')),
      ),
    );
  }
}