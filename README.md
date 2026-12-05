# MEDITIBASOSA

Aplicación móvil (Android) para la **administración y recordatorio de medicamentos** de adultos mayores de Tibasosa, Boyacá.
Proyecto académico — Corporación Universitaria Iberoamericana, Ingeniería de Software.

## 1. Qué incluye el código

| Componente | Archivos | Estado |
|---|---|---|
| Arranque, tema, idioma español, navegación | `lib/main.dart`, `core/app_theme.dart`, `features/home/main_shell.dart` | ✅ Listo |
| Constantes, formatos y observador de cambios | `core/constants.dart` | ✅ Listo |
| Seguridad (hash de claves y PIN) | `core/seguridad.dart` | ✅ Listo |
| Base de datos SQLite (6 tablas) + datos de ejemplo | `data/database.dart` | ✅ Listo |
| Modelos: Usuario, AdultoMayor, Medicamento, Tratamiento, Recordatorio, Historial | `data/models/` | ✅ Listo |
| Repositorios con CRUD y consultas (herencia de `Repositorio<T>`) | `data/repositories/` | ✅ Listo |
| Servicio de sesión | `services/auth_service.dart` | ✅ Listo |
| Servicio de PIN de 4 dígitos | `services/pin_service.dart`, `features/auth/pin_dialog.dart` | ✅ Listo |
| Notificaciones locales programadas (semanales y "recordar en 10 min") | `services/notification_service.dart` | ✅ Listo (falta probar en celular) |
| Pantalla 00 · Inicio de sesión | `features/auth/login_screen.dart` | ✅ Listo (sirve de ejemplo) |
| Pruebas unitarias de modelos | `test/modelos_test.dart` | ✅ Listo |
| Pantallas 01 a 07 | `lib/features/*` | 🔧 **Pendientes** (ver sección 3) |

## 2. Cómo está integrado (arquitectura)

```
Pantalla (features) ──▶ Repositorio (data/repositories) ──▶ SQLite (data/database.dart)
        │                                                          
        ├──▶ Servicios: AuthService · PinService · NotificationService
        └──▶ Observador: refrescoGlobal  (todas las pantallas se recargan al cambiar los datos)
```

```
lib/
├── main.dart                  # arranque: BD, notificaciones, idioma, rutas
├── core/                      # tema, constantes, formatos, seguridad, widget "pantalla pendiente"
├── data/
│   ├── database.dart          # esquema SQLite + datos demo
│   ├── models/                # entidades (encapsulamiento)
│   └── repositories/          # Repositorio<T> abstracto + 6 hijos (herencia, polimorfismo)
├── services/                  # sesión, PIN y notificaciones
└── features/                  # UNA carpeta por módulo → aquí trabaja el equipo
    ├── auth/        login_screen ✅ · pin_dialog ✅
    ├── home/        main_shell ✅ · home_screen 🔧
    ├── medications/ medications_screen 🔧 · add_medication_screen 🔧
    ├── schedules/   schedules_screen 🔧 · schedule_config_screen 🔧
    ├── reminder/    reminder_screen 🔧
    └── history/     history_screen 🔧
```

**Flujo de navegación ya conectado**
```mermaid
flowchart LR
  L[00 Login] --> S[MainShell]
  S --> H[01 Inicio]
  S --> M[02 Medicamentos]
  S --> HO[06 Horarios]
  S --> HI[07 Historial]
  M --> A[03 Agregar] --> C[04 Configurar horario]
  HO --> C
  H --> R[05 Recordatorio]
  N((Notificación)) --> R
```

**Modelo de datos (SQLite, 6 tablas)**
```mermaid
erDiagram
  USUARIO ||--o{ ADULTO_MAYOR : registra
  ADULTO_MAYOR ||--o{ TRATAMIENTO : tiene
  MEDICAMENTO ||--o{ TRATAMIENTO : se_usa_en
  TRATAMIENTO ||--o{ RECORDATORIO : programa
  RECORDATORIO ||--o{ HISTORIAL : registra
```

## 3. Lo que falta por desarrollar

Cada archivo pendiente trae en su comentario superior **qué debe mostrar y el código exacto para conectarse a los datos**. No hay que tocar la base de datos para construir la interfaz.

| # | Pantalla | Archivo | Historia | Qué debe hacer | 
|---|---|---|---|---|
| 01 | Inicio | `features/home/home_screen.dart` | HU-02 | Saludo, progreso del día, próxima toma con "Ya lo tomé", lista "Más tarde" | 
| 02 | Mis medicamentos | `features/medications/medications_screen.dart` | HU-03 | Listar medicamentos, cambiar horario y eliminar (con PIN) | 
| 03 | Agregar medicamento | `features/medications/add_medication_screen.dart` | HU-03 | Formulario con validación (paso 1 de 2) |
| 04 | Horario de toma | `features/schedules/schedule_config_screen.dart` | HU-04 | Días, horas, recordatorio, fecha de inicio; guardar o editar |
| 05 | Recordatorio | `features/reminder/reminder_screen.dart` | HU-05 | "Ya lo tomé", "Recordar en 10 min", "No lo tomé" | 
| 06 | Horarios | `features/schedules/schedules_screen.dart` | HU-04 | Horarios agrupados por día, "Cambiar horario", "Añadir horario" | 
| 07 | Historial | `features/history/history_screen.dart` | HU-06 | Semana/mes, agrupado por día, con el estado de cada toma |

**Otras tareas pendientes**
- Primera compilación y prueba en celular o emulador (el código base aún no se ha ejecutado).
- Configurar permisos y receptores de notificaciones en Android → `docs/03_manual_tecnico/configuracion_android.md`.
- Agregar el logo en `assets/images/logo.png`.
- Decidir si habrá pantalla para **crear usuarios** (el diseño de Figma no la incluye; hoy solo existe el usuario de ejemplo).
- Probar el flujo completo con los casos de `docs/03_manual_tecnico/casos_de_prueba.md`.
- Pruebas automáticas de repositorios y servicios.
- Manual técnico en PDF → `tools/generar_manual_pdf.sh` (necesita pandoc y xelatex).
- Subir a `docs/` los PDF de las actividades 2 y 4.

## 4. Usuario de demostración
La primera vez que se abre la app se crean datos de ejemplo (se apagan en `lib/core/constants.dart` con `sembrarDatosDemo = false`):

| Dato | Valor |
|---|---|
| Usuario | `maria` |
| Contraseña | `maria123` |
| PIN | `1234` |

Incluye 3 medicamentos (Losartán, Metformina, Atorvastatina) con horarios y el historial de ayer.

## 5. Cómo ejecutar
```bash
flutter create . --platforms=android   # solo la primera vez (genera la carpeta android/)
flutter pub get
flutter test
flutter run
```

### Configuración de Android (necesaria para las notificaciones)
Después de `flutter create`, editar estos archivos:

**`android/app/src/main/AndroidManifest.xml`** — dentro de `<manifest>`, antes de `<application>`:
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.VIBRATE"/>
```
y dentro de `<application>`:
```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
  <intent-filter>
    <action android:name="android.intent.action.BOOT_COMPLETED"/>
    <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
    <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
    <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
  </intent-filter>
</receiver>
```

**`android/app/build.gradle`** (o `build.gradle.kts`):
```gradle
android {
    compileOptions {
        coreLibraryDesugaringEnabled true
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }
}
dependencies {
    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'
}
```
`minSdkVersion` debe ser 21 o mayor.

## 6. Reglas para trabajar en equipo
1. **Una rama por pantalla:** `feature/home`, `feature/medicamentos`, `feature/horarios`, `feature/historial`, `feature/recordatorio`. Se integra a `main` con *pull request* (hay plantilla en `.github/`).
2. **Solo se edita el archivo de la pantalla asignada.** Si hace falta cambiar `data/`, `services/` o `core/`, avisar al grupo antes.
3. **Siempre usar los repositorios**; no escribir SQL dentro de las pantallas.
4. **Después de guardar o cambiar datos:** llamar `notificarCambioDatos()`; si se cambian horarios o medicamentos, también `NotificationService.instance.reprogramarTodo()`.
5. **Acciones delicadas** (eliminar un medicamento o cambiar un horario) piden el PIN con `pedirPin(context)`.
6. **Accesibilidad para adultos mayores:** letra grande (mínimo 16), botones de al menos 48 px de alto, buen contraste y mensajes claros en español.
7. **Mensajes de commit:** `feat: pantalla de inicio`, `fix: validación del formulario`, `docs: README`.
8. Reemplazar `PantallaPendiente` por la pantalla real; quitar el emoji 🔧 del comentario y marcar la fila en la tabla de este README.

## 7. Alcance del piloto
Solo Android · datos locales (SQLite) · sin notificaciones a terceros · interfaz accesible · Ley 1581 de 2012 (protección de datos personales).
