import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import '../viewmodel/chat_controller.dart';
import '../../../auth/presentation/viewmodel/auth_controller.dart';
import '../../../profile/presentation/viewmodel/profile_controller.dart';
import '../../domain/entities/chat.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: Text('No user logged in')),
          );
        }

        final chatsStream = ref.watch(userChatsProvider(user.uid));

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
              title: const Text('Chats'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.person),
                  onPressed: () => context.go('/profile'),
                ),
              ],
            ),
            body: chatsStream.when(
              data: (chats) {
                if (chats.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text('No chats yet'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => context.go('/new-chat'),
                          child: const Text('Start a chat'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    final chat = chats[index];
                    
                    // ✅ Obtener el nombre del chat (el nombre de la otra persona)
                    final chatName = _getChatName(chat, user.uid);
                    
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          chatName.isNotEmpty ? chatName[0].toUpperCase() : '?',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        chatName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        chat.lastMessageContent ?? 'No messages',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: chat.unreadCount > 0
                          ? CircleAvatar(
                              backgroundColor: Colors.blue,
                              child: Text(
                                chat.unreadCount.toString(),
                                style: const TextStyle(color: Colors.white),
                              ),
                            )
                          : null,
                      onTap: () => context.go('/chat/${chat.id}'),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Text('Error: $error'),
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => context.go('/new-chat'),
              child: const Icon(Icons.add_comment),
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

  // ✅ Función para obtener el nombre del chat (el nombre de la otra persona)
  String _getChatName(Chat chat, String currentUserId) {
    // Si es un chat grupal y tiene nombre, usarlo
    if (chat.type == ChatType.group && chat.name.isNotEmpty) {
      return chat.name;
    }
    
    // Si es un chat directo, obtener el nombre del otro usuario
    if (chat.type == ChatType.direct) {
      // Buscar el ID del otro usuario
      final otherUserId = chat.participantIds
          .where((id) => id != currentUserId)
          .firstOrNull;
      
      // Si tenemos el ID, buscar su nombre
      if (otherUserId != null) {
        // Intentamos obtener el nombre del chat desde el objeto
        // Si no tenemos el nombre, usamos un placeholder
        return chat.name.isNotEmpty ? chat.name : 'Usuario';
      }
      
      return 'Chat';
    }
    
    // Fallback
    return chat.name.isNotEmpty ? chat.name : 'Chat';
  }
}