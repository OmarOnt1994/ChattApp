import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart'; 
import '../../domain/entities/message.dart';
import '../viewmodel/chat_controller.dart';
import '../../../auth/presentation/viewmodel/auth_controller.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../profile/presentation/viewmodel/profile_controller.dart';
import '../../domain/entities/chat.dart';
import '../../../../core/services/image_service.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;

  const ChatScreen({
    super.key,
    required this.chatId,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  late TextEditingController _messageController;
  final ScrollController _scrollController = ScrollController();
  String _chatName = 'Chat';

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _loadChatName();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadChatName() async {
    try {
      final chat = await ref.read(chatRepositoryProvider).getChat(widget.chatId);
      final authState = ref.read(authStateProvider);
      final user = authState.valueOrNull;
      
      if (user != null) {
        final chatName = _getChatName(chat, user.uid);
        setState(() {
          _chatName = chatName;
        });
      }
    } catch (e) {
      print('❌ Error al cargar nombre del chat: $e');
    }
  }

  String _getChatName(Chat chat, String currentUserId) {
    if (chat.type == ChatType.group && chat.name.isNotEmpty) {
      return chat.name;
    }
    
    if (chat.type == ChatType.direct) {
      final otherUserId = chat.participantIds
          .where((id) => id != currentUserId)
          .firstOrNull;
      
      if (otherUserId != null) {
        return chat.name.isNotEmpty ? chat.name : 'Usuario';
      }
      return 'Chat';
    }
    
    return chat.name.isNotEmpty ? chat.name : 'Chat';
  }

  // ============================================================
  // 📸 MÉTODOS PARA IMÁGENES
  // ============================================================

  Future<void> _pickImage(AppUser user, ImageSource source) async {
    final imageService = ref.read(imageServiceProvider);
    File? imageFile;

    if (source == ImageSource.camera) {
      imageFile = await imageService.takePhoto();
    } else {
      imageFile = await imageService.pickImageFromGallery();
    }

    if (imageFile != null) {
      await ref.read(chatProvider.notifier).sendImage(
        chatId: widget.chatId,
        senderId: user.uid,
        senderName: user.displayName ?? user.email,
        senderPhotoUrl: user.photoUrl,
        imageFile: imageFile,
      );
    }
  }

  // ============================================================
  // 🖼️ MOSTRAR IMAGEN EN PANTALLA COMPLETA
  // ============================================================

  void _showFullScreenImage(String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: Center(
            child: InteractiveViewer(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                errorWidget: (context, url, error) => const Icon(
                  Icons.broken_image,
                  color: Colors.white,
                  size: 64,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 🏗️ BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final messagesStream = ref.watch(chatMessagesProvider(widget.chatId));
    final chatState = ref.watch(chatProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: Text('Not authenticated')),
          );
        }

        return PopScope(
          canPop: true,
          child: Scaffold(
            appBar: AppBar(
              title: Text(_chatName),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/chat-list'),
              ),
            ),
            body: Column(
              children: [
                // ============================================================
                // 💬 LISTA DE MENSAJES
                // ============================================================
                Expanded(
                  child: messagesStream.when(
                    data: (messages) {
                      final sortedMessages = [...messages]..sort(
                        (a, b) => b.timestamp.compareTo(a.timestamp),
                      );

                      return ListView.builder(
                        reverse: true,
                        controller: _scrollController,
                        itemCount: sortedMessages.length,
                        itemBuilder: (context, index) {
                          final message = sortedMessages[index];
                          final isOwnMessage = message.senderId == user.uid;

                          return _buildMessage(message, isOwnMessage);
                        },
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (error, stackTrace) => Center(
                      child: Text('Error loading messages: $error'),
                    ),
                  ),
                ),

                // ============================================================
                // ⚠️ ERROR MESSAGE
                // ============================================================
                if (chatState.errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.red.shade100,
                    child: Text(
                      chatState.errorMessage!,
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),

                // ============================================================
                // 📝 INPUT DE MENSAJES CON BOTONES DE IMAGEN
                // ============================================================
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      // 📎 Botón para adjuntar imagen
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.attach_file),
                        onSelected: (value) async {
                          if (value == 'camera') {
                            await _pickImage(user, ImageSource.camera);
                          } else if (value == 'gallery') {
                            await _pickImage(user, ImageSource.gallery);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'camera',
                            child: Row(
                              children: [
                                Icon(Icons.camera_alt, color: Colors.blue),
                                SizedBox(width: 8),
                                Text('Tomar foto'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'gallery',
                            child: Row(
                              children: [
                                Icon(Icons.photo_library, color: Colors.green),
                                SizedBox(width: 8),
                                Text('Seleccionar de galería'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(width: 4),

                      // 📝 Campo de texto
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                          enabled: !chatState.isSendingMessage,
                          onSubmitted: (value) {
                            if (value.isNotEmpty) {
                              _sendMessage(user);
                            }
                          },
                        ),
                      ),
                      
                      const SizedBox(width: 8),

                      // 📨 Botón enviar
                      FloatingActionButton(
                        mini: true,
                        onPressed: chatState.isSendingMessage
                            ? null
                            : () {
                                if (_messageController.text.isEmpty) return;
                                _sendMessage(user);
                              },
                        child: chatState.isSendingMessage
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send),
                      ),
                    ],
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

  // ============================================================
  // 🖼️ CONSTRUIR MENSAJE (con soporte para imágenes)
  // ============================================================

  Widget _buildMessage(Message message, bool isOwnMessage) {
    return Align(
      alignment: isOwnMessage ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isOwnMessage ? Colors.blue : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 👤 Nombre del remitente (solo si no es propio)
            if (!isOwnMessage)
              Text(
                message.senderName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            
            const SizedBox(height: 4),

            // 🖼️ IMAGEN (si existe)
            if (message.imageUrl != null)
              GestureDetector(
                onTap: () => _showFullScreenImage(message.imageUrl!),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: message.imageUrl!,
                    width: 200,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 200,
                      height: 150,
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: 200,
                      height: 150,
                      color: Colors.grey.shade300,
                      child: const Icon(
                        Icons.broken_image,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),

            // 📝 TEXTO (si es mensaje de texto o tiene contenido adicional)
            if (message.type != MessageType.image && message.content.isNotEmpty)
              Text(
                message.content,
                style: TextStyle(
                  color: isOwnMessage ? Colors.white : Colors.black,
                ),
              ),

            // ⏰ Hora del mensaje (opcional)
            const SizedBox(height: 4),
            Text(
              _formatTime(message.timestamp),
              style: TextStyle(
                fontSize: 10,
                color: isOwnMessage ? Colors.white70 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ⏰ FORMATO DE HORA
  // ============================================================

  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  // ============================================================
  // 📨 ENVIAR MENSAJE
  // ============================================================

  void _sendMessage(AppUser user) {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty) return;

    ref.read(chatProvider.notifier).sendMessage(
          chatId: widget.chatId,
          senderId: user.uid,
          senderName: user.displayName ?? user.email,
          senderPhotoUrl: user.photoUrl,
          messageContent: messageText,
        );

    _messageController.clear();
  }
}