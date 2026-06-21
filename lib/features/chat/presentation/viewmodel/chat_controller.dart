import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/chat.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/create_or_get_direct_chat.dart';
import '../../domain/usecases/get_chats_stream.dart';
import '../../domain/usecases/get_messages_stream.dart';
import '../../domain/usecases/send_text_message.dart';
import '../../../auth/presentation/viewmodel/auth_controller.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/image_service.dart';

// ============================================================
// 📦 PROVIDERS PARA INYECCIÓN DE DEPENDENCIAS
// ============================================================

final chatRemoteDataSourceProvider = Provider<ChatRemoteDataSource>((ref) {
  return ChatRemoteDataSourceImpl();
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final dataSource = ref.watch(chatRemoteDataSourceProvider);
  return ChatRepositoryImpl(remoteDataSource: dataSource);
});

final getChatsStreamUseCaseProvider = Provider<GetChatsStreamUseCase>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return GetChatsStreamUseCase(repository);
});

final getMessagesStreamUseCaseProvider = Provider<GetMessagesStreamUseCase>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return GetMessagesStreamUseCase(repository);
});

final sendTextMessageUseCaseProvider = Provider<SendTextMessageUseCase>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return SendTextMessageUseCase(repository);
});

final createOrGetDirectChatUseCaseProvider = Provider<CreateOrGetDirectChatUseCase>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return CreateOrGetDirectChatUseCase(repository);
});

// ✅ NUEVO: Provider para StorageService
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// ✅ NUEVO: Provider para ImageService
final imageServiceProvider = Provider<ImageService>((ref) {
  return ImageService();
});

// ============================================================
// 📋 STREAM PROVIDERS
// ============================================================

// Stream provider para obtener todos los chats del usuario
final userChatsProvider = StreamProvider.family<List<Chat>, String>((ref, userId) {
  final useCase = ref.watch(getChatsStreamUseCaseProvider);
  return useCase(userId);
});

// Stream provider para obtener mensajes de un chat
final chatMessagesProvider = StreamProvider.family<List<Message>, String>((ref, chatId) {
  final useCase = ref.watch(getMessagesStreamUseCaseProvider);
  return useCase(chatId);
});

// ============================================================
// 🧠 CHAT STATE
// ============================================================

class ChatState {
  final bool isLoadingMessages;
  final bool isSendingMessage;
  final String? errorMessage;
  final List<Message> messages;

  ChatState({
    this.isLoadingMessages = false,
    this.isSendingMessage = false,
    this.errorMessage,
    this.messages = const [],
  });

  ChatState copyWith({
    bool? isLoadingMessages,
    bool? isSendingMessage,
    String? errorMessage,
    List<Message>? messages,
  }) {
    return ChatState(
      isLoadingMessages: isLoadingMessages ?? this.isLoadingMessages,
      isSendingMessage: isSendingMessage ?? this.isSendingMessage,
      errorMessage: errorMessage,
      messages: messages ?? this.messages,
    );
  }
}

// ============================================================
// 🎯 CHAT NOTIFIER
// ============================================================

class ChatNotifier extends StateNotifier<ChatState> {
  final SendTextMessageUseCase _sendTextMessageUseCase;
  final CreateOrGetDirectChatUseCase _createOrGetDirectChatUseCase;
  final ChatRepository _chatRepository;
  final StorageService _storageService;

  ChatNotifier({
    required SendTextMessageUseCase sendTextMessageUseCase,
    required CreateOrGetDirectChatUseCase createOrGetDirectChatUseCase,
    required ChatRepository chatRepository,
    required StorageService storageService,
  })  : _sendTextMessageUseCase = sendTextMessageUseCase,
        _createOrGetDirectChatUseCase = createOrGetDirectChatUseCase,
        _chatRepository = chatRepository,
        _storageService = storageService,
        super(ChatState());

  // ============================================================
  // 💬 ENVIAR MENSAJE DE TEXTO
  // ============================================================

  Future<void> sendMessage({
    required String chatId,
    required String senderName,
    required String? senderPhotoUrl,
    required String senderId,
    required String messageContent,
  }) async {
    state = state.copyWith(isSendingMessage: true, errorMessage: null);
    try {
      final message = Message(
        id: const Uuid().v4(),
        chatId: chatId,
        senderId: senderId,
        senderName: senderName,
        senderPhotoUrl: senderPhotoUrl,
        content: messageContent,
        timestamp: DateTime.now(),
        type: MessageType.text,
      );

      await _sendTextMessageUseCase(chatId: chatId, message: message);
      state = state.copyWith(isSendingMessage: false);
    } catch (e) {
      state = state.copyWith(
        isSendingMessage: false,
        errorMessage: e.toString(),
      );
    }
  }

  // ============================================================
  // 📸 ENVIAR IMAGEN (NUEVO)
  // ============================================================

  Future<void> sendImage({
    required String chatId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required File imageFile,
  }) async {
    state = state.copyWith(isSendingMessage: true, errorMessage: null);
    
    try {
      // 1. Subir imagen a Firebase Storage
      final imageUrl = await _storageService.uploadChatImage(
        chatId: chatId,
        imageFile: imageFile,
      );
      
      // 2. Enviar mensaje con la imagen
      await _chatRepository.sendImageMessage(
        chatId: chatId,
        senderId: senderId,
        senderName: senderName,
        imageUrl: imageUrl,
        senderPhotoUrl: senderPhotoUrl,
      );
      
      state = state.copyWith(isSendingMessage: false);
    } catch (e) {
      state = state.copyWith(
        isSendingMessage: false,
        errorMessage: e.toString(),
      );
    }
  }

  // ============================================================
  // 🆕 CREAR O OBTENER CHAT
  // ============================================================

  Future<Chat> createOrGetDirectChat({
    required String userId,
    required String otherUserId,
  }) async {
    try {
      return await _createOrGetDirectChatUseCase(
        userId: userId,
        otherUserId: otherUserId,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      rethrow;
    }
  }

  // ============================================================
  // 🧹 LIMPIAR ERRORES
  // ============================================================

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

// ============================================================
// 🔌 PROVIDER PRINCIPAL
// ============================================================

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final sendTextMessageUseCase = ref.watch(sendTextMessageUseCaseProvider);
  final createOrGetDirectChatUseCase = ref.watch(createOrGetDirectChatUseCaseProvider);
  final chatRepository = ref.watch(chatRepositoryProvider);
  final storageService = ref.watch(storageServiceProvider);

  return ChatNotifier(
    sendTextMessageUseCase: sendTextMessageUseCase,
    createOrGetDirectChatUseCase: createOrGetDirectChatUseCase,
    chatRepository: chatRepository,
    storageService: storageService,
  );
});