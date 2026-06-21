## 16. Patrón de diseño y arquitectura seleccionada

Para este proyecto utilizaremos:

- **Arquitectura:** **Clean Architecture** (arquitectura por capas)
- **Patrón en capa de presentación:** **MVVM**
- **Gestión de estado:** **Riverpod** (`AsyncNotifier` / `StateNotifier`)
- **Acceso a datos:** **Repository Pattern**
- **Navegación:** **go_router**

### 16.1 Justificación técnica

Esta combinación fue elegida porque:

1. **Escalabilidad**  
   Permite crecer de chat directo a grupos, notificaciones, estados de lectura y offline sin rehacer la base.

2. **Bajo acoplamiento**  
   La UI no depende directamente de Firebase. Cambios de proveedor backend impactan menos.

3. **Testeabilidad**  
   Casos de uso y repositorios se pueden probar con mocks sin necesidad de UI.

4. **Mantenibilidad**  
   Cada capa tiene una responsabilidad clara, facilitando trabajo en equipo.

5. **Reactividad natural para mensajería**  
   Riverpod + Streams de Firestore simplifican actualizaciones en tiempo real.

---

## 17. Estructura de carpetas recomendada (Flutter)

```text
lib/
  core/
    constants/
    errors/
    utils/
    services/               # wrappers compartidos (logger, connectivity, etc.)
    router/
      app_router.dart

  features/
    auth/
      domain/
        entities/
          app_user.dart
        repositories/
          auth_repository.dart
        usecases/
          sign_in.dart
          sign_up.dart
          sign_out.dart
          auth_state_changes.dart

      data/
        models/
          app_user_model.dart
        datasources/
          auth_remote_datasource.dart
        repositories/
          auth_repository_impl.dart

      presentation/
        view/
          login_screen.dart
          register_screen.dart
          splash_auth_gate.dart
        viewmodel/
          auth_controller.dart
        widgets/

    chat/
      domain/
        entities/
          chat.dart
          message.dart
        repositories/
          chat_repository.dart
        usecases/
          get_chats_stream.dart
          get_messages_stream.dart
          send_text_message.dart
          send_image_message.dart
          create_or_get_direct_chat.dart

      data/
        models/
          chat_model.dart
          message_model.dart
        datasources/
          chat_remote_datasource.dart
          storage_remote_datasource.dart
        repositories/
          chat_repository_impl.dart

      presentation/
        view/
          chat_list_screen.dart
          chat_screen.dart
          new_chat_screen.dart
        viewmodel/
          chat_list_controller.dart
          chat_controller.dart
          new_chat_controller.dart
        widgets/
          message_bubble.dart
          message_input_bar.dart
          chat_tile.dart

    profile/
      domain/
        entities/
          profile.dart
        repositories/
          profile_repository.dart
        usecases/
          get_my_profile.dart
          update_my_profile.dart

      data/
        models/
          profile_model.dart
        datasources/
          profile_remote_datasource.dart
        repositories/
          profile_repository_impl.dart

      presentation/
        view/
          profile_screen.dart
        viewmodel/
          profile_controller.dart
        widgets/

  app.dart
  main.dart
```

### 17.1 Relación entre capas

- **Presentation (MVVM):**
  - `View`: renderiza UI y eventos de usuario.
  - `ViewModel/Controller`: expone estado (`loading/data/error`) y acciones (`sendMessage`, `logout`).

- **Domain:**
  - Entidades puras de negocio.
  - Contratos de repositorio.
  - Casos de uso (reglas del negocio).

- **Data:**
  - Implementaciones concretas de repositorios.
  - Conexión con Firebase Auth / Firestore / Storage.
  - Mapeo Model <-> Entity.

### 17.2 Flujo de datos (unidireccional)

`UI (View) -> ViewModel -> UseCase -> Repository -> Firebase -> Stream -> ViewModel -> UI`

---

### 17.3 Convenciones recomendadas

- Toda operación asíncrona debe exponer estado `AsyncValue` (Riverpod).
- No acceder a Firebase directamente desde widgets.
- Cada feature encapsula sus capas (`auth`, `chat`, `profile`).
- Mantener entidades de `domain` libres de dependencias de Firebase.
- Usar `serverTimestamp()` en creación de mensajes para orden consistente.