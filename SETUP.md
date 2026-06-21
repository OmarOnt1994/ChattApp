# Firebase Setup Guía

Esta guía te ayudará a configurar Firebase para el Chat App.

## 1. Requisitos previos

- **Flutter SDK** instalado
- **Dart SDK** instalado (viene con Flutter)
- **FlutterFire CLI** instalado:
  ```bash
  dart pub global activate flutterfire_cli
  ```
- Cuenta de **Google** o **Firebase** (gratis)

## 2. Crear proyecto en Firebase

1. Ir a [Firebase Console](https://console.firebase.google.com/)
2. Click en **"Crear proyecto"** (o **"Add project"**)
3. Ingresa un nombre (ej: `chat-app`)
4. Acepta los términos
5. Desactiva **Google Analytics** (opcional)
6. Click en **"Crear proyecto"**
7. Espera a que se cree el proyecto

## 3. Configurar FlutterFire

En la terminal, en la raíz del proyecto:

```bash
flutterfire configure
```

Esto te hará preguntas:

```
? Which platforms would you like to configure?
  ✓ android
  ✓ ios
  ✓ web
  ✓ windows
  ✓ macos
  ✓ linux

? Do you want to use Firebase Local Emulator Suite for this project?
  No (selecciona esto)

? Which Firebase project do you want to use?
  Selecciona tu proyecto creado anteriormente

? Which Firebase hosting project do you want to use?
  Presiona Enter (no necesario)
```

**Esto generará automáticamente:**
- `firebase_options.dart` con las credenciales correctas
- Configuración para Android, iOS, Web, etc.

## 4. Habilitar Firestore Database

1. En Firebase Console, ve a **Firestore Database**
2. Click en **"Crear base de datos"**
3. Selecciona ubicación (ej: `us-central1`)
4. Elige modo: **"Comenzar en modo prueba"** (importante para desarrollo)
5. Click en **"Crear"**

> ⚠️ **IMPORTANTE:** El modo prueba permite lectura/escritura sin autenticación. Usa esto solo para desarrollo.

## 5. Habilitar Authentication

1. En Firebase Console, ve a **Authentication**
2. Click en **"Comenzar"**
3. Selecciona **"Correo electrónico/Contraseña"**
4. Activa la opción **"Correo electrónico/Contraseña"**
5. Click en **"Guardar"**

## 6. Estructura de Firestore necesaria

**Colecciones requeridas:**

### `users` (para perfiles)
```
users/
  {userId}/
    uid: string
    email: string
    displayName: string
    photoUrl: string (opcional)
    bio: string (opcional)
    phone: string (opcional)
    isOnline: boolean
    lastSeenAt: timestamp
    createdAt: timestamp
    updatedAt: timestamp
```

### `chats` (para conversaciones)
```
chats/
  {chatId}/
    type: string ("direct" o "group")
    name: string
    photoUrl: string (opcional)
    participantIds: array
    lastMessageId: string
    lastMessageContent: string
    lastMessageSenderName: string
    lastMessageAt: timestamp
    unreadCount: number
    createdAt: timestamp
    messages/           # Subcollection
      {messageId}/
        id: string
        chatId: string
        senderId: string
        senderName: string
        senderPhotoUrl: string
        content: string
        type: string ("text", "image", "file", "system")
        timestamp: timestamp
        editedAt: timestamp (opcional)
        isRead: boolean
        imageUrl: string (opcional)
        fileUrl: string (opcional)
        fileName: string (opcional)
```

## 7. Configurar reglas de Firestore (Desarrollo)

1. En Firestore, ve a **Rules**
2. Reemplaza las reglas con esto (SOLO PARA DESARROLLO):

```firestore
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    // Permitir lectura/escritura total en modo desarrollo
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

3. Click en **"Publicar"**

> ⚠️ **IMPORTANTE:** Para producción, configura reglas más restrictivas.

## 8. Ejecutar la app

```bash
# Instalar dependencias
flutter pub get

# Ejecutar en emulador o dispositivo
flutter run
```

## 9. Probar autenticación

1. **Registrarse:**
   - Abre la app
   - Click en "Registrate"
   - Ingresa email, contraseña y nombre
   - Click en "Registrarse"

2. **Ver usuario en Firebase:**
   - Ve a Firebase Console → Authentication
   - Deberías ver tu usuario creado

3. **Ver perfil en Firestore:**
   - Ve a Firestore → Collection `users`
   - Deberías ver tu perfil creado

## 10. Troubleshooting

### "Error: Imports not found"
```bash
flutter pub get
flutter clean
flutter pub get
```

### "Firebase no conecta"
- Verifica que `firebase_options.dart` exista y tenga datos
- Verifica que tu proyecto en Firebase esté activo
- Verifica las credenciales en `firebase_options.dart`

### "Permission denied en Firestore"
- Ve a Firestore → Rules
- Cambia `allow read, write: if request.auth != null;`
  a `allow read, write;` (solo desarrollo)

### "No se ve la app después de Login"
- Verifica que el routing esté correcto
- Verifica que haya datos en Firestore

## 11. Estructura de carpetas después de configure

```
Chat/
├── android/
│   └── app/
│       └── google-services.json  ✅ Generado por flutterfire
├── ios/
│   └── Runner/
│       └── GoogleService-Info.plist  ✅ Generado por flutterfire
├── lib/
│   └── firebase_options.dart  ✅ Generado por flutterfire
└── pubspec.yaml
```

## 12. Próximos pasos

- [ ] Configurar Storage para imágenes
- [ ] Implementar notificaciones con Firebase Cloud Messaging
- [ ] Crear reglas de Firestore más seguras
- [ ] Implementar pruebas unitarias

---

**¡Ya estás listo para desarrollar!** 🚀
