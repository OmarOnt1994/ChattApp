# Chat App - Flutter

Aplicación de chat en tiempo real con **Clean Architecture**, **MVVM**, **Riverpod** y **Firebase**.

## 🏗️ Arquitectura

```
Clean Architecture + MVVM
├── Domain Layer (Entities, Repositories, UseCases)
├── Data Layer (Models, DataSources, Repository Implementations)
└── Presentation Layer (UI, ViewModel Controllers)
```

## 📁 Estructura del Proyecto

```
lib/
├── core/
│   ├── constants/        # Constantes globales
│   ├── errors/           # Excepciones personalizadas
│   ├── utils/            # Utilidades
│   ├── services/         # Servicios compartidos
│   └── router/
│       └── app_router.dart

├── features/
│   ├── auth/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── app_user.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart
│   │   │   └── usecases/
│   │   │       ├── sign_in.dart
│   │   │       ├── sign_up.dart
│   │   │       ├── sign_out.dart
│   │   │       └── auth_state_changes.dart
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   └── app_user_model.dart
│   │   │   ├── datasources/
│   │   │   │   └── auth_remote_datasource.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   └── presentation/
│   │       ├── view/
│   │       │   ├── splash_auth_gate.dart
│   │       │   ├── login_screen.dart
│   │       │   └── register_screen.dart
│   │       ├── viewmodel/
│   │       │   └── auth_controller.dart
│   │       └── widgets/
│   │
│   ├── chat/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── chat.dart
│   │   │   │   └── message.dart
│   │   │   ├── repositories/
│   │   │   │   └── chat_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_chats_stream.dart
│   │   │       ├── get_messages_stream.dart
│   │   │       ├── send_text_message.dart
│   │   │       └── create_or_get_direct_chat.dart
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── chat_model.dart
│   │   │   │   └── message_model.dart
│   │   │   ├── datasources/
│   │   │   │   └── chat_remote_datasource.dart
│   │   │   └── repositories/
│   │   │       └── chat_repository_impl.dart
│   │   └── presentation/
│   │       ├── view/
│   │       │   ├── chat_list_screen.dart
│   │       │   ├── chat_screen.dart
│   │       │   └── new_chat_screen.dart
│   │       ├── viewmodel/
│   │       │   └── chat_controller.dart
│   │       └── widgets/
│   │           ├── message_bubble.dart
│   │           ├── message_input_bar.dart
│   │           └── chat_tile.dart
│   │
│   └── profile/
│       ├── domain/
│       │   ├── entities/
│       │   │   └── profile.dart
│       │   ├── repositories/
│       │   │   └── profile_repository.dart
│       │   └── usecases/
│       │       ├── get_my_profile.dart
│       │       └── update_my_profile.dart
│       ├── data/
│       │   ├── models/
│       │   │   └── profile_model.dart
│       │   ├── datasources/
│       │   │   └── profile_remote_datasource.dart
│       │   └── repositories/
│       │       └── profile_repository_impl.dart
│       └── presentation/
│           ├── view/
│           │   └── profile_screen.dart
│           ├── viewmodel/
│           │   └── profile_controller.dart
│           └── widgets/
│
├── main.dart
├── app.dart
└── firebase_options.dart
```

## 🚀 Rutas Disponibles

| Ruta | Pantalla | Descripción |
|------|----------|-------------|
| `/` | SplashAuthGate | Validación de autenticación |
| `/login` | LoginScreen | Iniciar sesión |
| `/register` | RegisterScreen | Crear cuenta |
| `/chat-list` | ChatListScreen | Lista de chats |
| `/chat/:chatId` | ChatScreen | Conversación |
| `/new-chat` | NewChatScreen | Crear nuevo chat |
| `/profile` | ProfileScreen | Perfil del usuario |

## 🔧 Dependencias Principales

```yaml
Firebase:
  - firebase_core: ^2.24.0
  - firebase_auth: ^4.14.0
  - cloud_firestore: ^4.14.0
  - firebase_storage: ^11.5.0

State Management:
  - flutter_riverpod: ^2.4.8
  - riverpod: ^2.4.8

Routing:
  - go_router: ^12.1.0

Utilities:
  - equatable: ^2.0.5
  - uuid: ^4.0.0
```

## 🔐 Funcionalidades Implementadas

### ✅ Auth Feature
- [x] Registro de usuarios
- [x] Inicio de sesión
- [x] Cierre de sesión
- [x] Validación de estado de autenticación
- [x] Almacenamiento de perfil en Firestore

### ✅ Chat Feature
- [x] Listar chats del usuario
- [x] Ver mensajes en tiempo real
- [x] Enviar mensajes de texto
- [x] Crear chats directos
- [x] Actualizar último mensaje en chat
- [x] UI para mensajes propios y ajenos

### ✅ Profile Feature
- [x] Ver perfil del usuario
- [x] Editar perfil (nombre, bio, teléfono)
- [x] Ver estado online/offline
- [x] Actualizar información en tiempo real

## 📋 Requisitos para Ejecutar

1. **Flutter SDK** >= 3.0.0
2. **Dart SDK** >= 3.0.0
3. **Firebase Project** (gratis en firebase.google.com)
4. **FlutterFire CLI** para configuración

## 🚀 Instalación Rápida

```bash
# 1. Clonar/descargar proyecto
cd Chat

# 2. Instalar dependencias
flutter pub get

# 3. Configurar Firebase
flutterfire configure

# 4. Ejecutar en emulador
flutter run
```

Para instrucciones detalladas de Firebase, ver [SETUP.md](SETUP.md)

## 🎯 Patrones Utilizados

| Patrón | Ubicación | Descripción |
|--------|-----------|-------------|
| **Repository Pattern** | `data/repositories/` | Abstracción de acceso a datos |
| **DataSource Pattern** | `data/datasources/` | Conexión con Firebase |
| **UseCase Pattern** | `domain/usecases/` | Lógica de negocio |
| **MVVM** | `presentation/viewmodel/` | Separación UI/Lógica |
| **Dependency Injection** | `*_controller.dart` | Con Riverpod Providers |
| **State Management** | Riverpod | AsyncNotifier + StateNotifier |
| **Streaming** | Firebase + Riverpod | Datos en tiempo real |

## 📊 Flujo de Datos

```
Usuario interactúa en UI
    ↓
Widget llama al Provider
    ↓
Controller/ViewModel maneja el estado
    ↓
UseCase ejecuta lógica de negocio
    ↓
Repository abstrae el acceso a datos
    ↓
DataSource conecta con Firebase
    ↓
Datos se retornan y actualizan en el Provider
    ↓
UI se reconstruye con nuevos datos
```

## 🔄 Flujo de Autenticación

```
1. Usuario en LoginScreen ingresa credenciales
2. Click en "Iniciar Sesión"
3. AuthController.signIn() es llamado
4. SignInUseCase obtiene el UseCase
5. AuthRepository.signIn() se ejecuta
6. AuthRemoteDataSource conecta con Firebase Auth
7. Usuario es autenticado ✅
8. Perfil se guarda en Firestore
9. authStateProvider emite nuevo usuario
10. SplashAuthGate redirige a /chat-list
```

## 🔄 Flujo de Mensajería

```
Usuario escribe mensaje en ChatScreen
    ↓
Click en botón enviar
    ↓
ChatController.sendMessage() es llamado
    ↓
Message creado con UUID
    ↓
SendTextMessageUseCase.call()
    ↓
ChatRepository.sendMessage()
    ↓
ChatRemoteDataSource.sendMessage()
    ↓
Firebase Firestore: chats/{chatId}/messages/{messageId}
    ↓
Stream actualiza en ChatScreen
    ↓
Nuevo mensaje aparece en UI
```

## ⚙️ Configuración de Firestore

Ver [SETUP.md](SETUP.md) para estructura completa de Firestore y reglas de seguridad.

## 🧪 Testing (Próximo)

- [ ] Unit tests para UseCases
- [ ] Widget tests para Screens
- [ ] Integration tests para flujos completos
- [ ] Mock de Firebase para tests

## 📝 Características Futuras

- [ ] Chats de grupo
- [ ] Compartir imágenes y archivos
- [ ] Notificaciones push (FCM)
- [ ] Indicadores de escritura
- [ ] Búsqueda de mensajes
- [ ] Sincronización offline
- [ ] Encriptación end-to-end

## 🐛 Troubleshooting

### "Error: Imports not found"
```bash
flutter clean
flutter pub get
flutter run
```

### "Firebase no conecta"
- Ejecuta `flutterfire configure` de nuevo
- Verifica las credenciales en Firebase Console

### "Permisos denegados en Firestore"
- Ve a Firestore Rules y cambia a modo prueba
- Ver [SETUP.md](SETUP.md) para detalles

## 📚 Referencias

- [Flutter Docs](https://flutter.dev/docs)
- [Firebase Docs](https://firebase.google.com/docs)
- [Riverpod Docs](https://riverpod.dev)
- [Clean Architecture](https://resocoder.com/clean-architecture-tdd)

## 📄 Licencia

MIT License

---

**Desarrollado con ❤️ usando Flutter + Firebase**

¡Cualquier duda o sugerencia, abre un issue! 🚀
