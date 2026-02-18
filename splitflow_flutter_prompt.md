# 📱 Prompt: Aplicación Móvil de Gestión de Gastos Compartidos en Flutter

---

## 🎯 Rol y Contexto

Actúa como un **arquitecto de software senior** especializado en aplicaciones móviles con Flutter y experiencia en finanzas personales. Diseña una aplicación móvil completa llamada **"SplitFlow"** para la gestión inteligente de gastos compartidos.

La app debe funcionar para usuarios **individuales**, **parejas** o **grupos de amigos/familia**, con soporte completo para colaboración en tiempo real, presupuestos inteligentes y alertas personalizadas.

---

## 🗂️ Tipos de Espacios (Grupos)

La app soporta tres tipos de espacios de gestión. Un mismo usuario puede pertenecer a múltiples espacios simultáneamente.

| Tipo          | Participantes | Descripción                                                     |
| ------------- | ------------- | --------------------------------------------------------------- |
| **Personal**  | 1 usuario     | Gestión individual sin compartir con nadie                      |
| **En Pareja** | 2 usuarios    | Espacio financiero compartido con visibilidad total entre ambos |
| **Grupo**     | 3–20 personas | Roommates, amigos o familia con balance y liquidación de deudas |

---

## 👥 Sistema de Roles y Permisos

Dentro de cada espacio existen los siguientes roles:

### Administrador

- Editar configuración del espacio y gestionar miembros
- Establecer presupuestos globales
- Archivar o eliminar el espacio
- Ver todos los reportes y analíticas

### Editor

- Registrar y editar sus propios gastos
- Registrar gastos compartidos
- Ver balances del grupo

### Observador

- Solo lectura: ver gastos y reportes sin poder registrar ni editar

---

## ⚙️ Funcionalidades Core

### 📝 Registro de Gastos

- Campos requeridos: **monto, fecha, categoría, descripción, método de pago**
- Campos opcionales: comprobante fotográfico y etiquetas personalizadas
- Tipo de gasto:
  - **Personal** → solo del usuario que lo registra
  - **Compartido** → dividido entre algunos o todos los miembros
- Métodos de división para gastos compartidos:
  - Igualitaria
  - Por porcentajes personalizados
  - Por montos fijos
- Soporte para **gastos recurrentes**: semanal, quincenal, mensual y anual
- Registro en **distintas monedas** con conversión automática

---

### 🏷️ Categorías

- **Categorías predeterminadas:**
  - 🍔 Alimentación · 🚗 Transporte · 🏠 Vivienda · 🎬 Entretenimiento
  - 💊 Salud · 📚 Educación · 👗 Ropa · ✈️ Viajes · 💡 Servicios
  - 🐾 Mascotas · 📦 Otros

- **Categorías personalizadas** con nombre, ícono y color definidos por el usuario
- **Subcategorías** dentro de cada categoría principal
- Cada categoría puede tener su propio **presupuesto asignado**

---

### 💰 Sistema de Presupuestos

- Períodos disponibles: semanal, mensual y anual
- **Presupuesto global** del espacio
- **Presupuesto por categoría**
- **Presupuestos individuales** dentro de un espacio compartido
- Visualización de progreso con **barra de porcentaje consumido**
- **Proyección de gasto** al ritmo actual para anticipar si se superará el límite

---

### 🔔 Sistema de Alertas y Notificaciones

| Evento                            | Tipo de Alerta                                    |
| --------------------------------- | ------------------------------------------------- |
| 70% del presupuesto consumido     | Notificación suave informativa                    |
| 90% del presupuesto consumido     | Notificación de advertencia urgente               |
| 100% del presupuesto alcanzado    | Notificación crítica con sugerencias de ajuste    |
| Presupuesto superado              | Notificación indicando el monto de exceso         |
| Gasto inusual detectado           | Alerta por patrón fuera del historial del usuario |
| Nuevo gasto compartido registrado | Push a todos los miembros del espacio             |
| Gasto recurrente próximo a vencer | Recordatorio preventivo                           |
| Cierre de período                 | Resumen semanal/mensual automático con insights   |

---

### ⚖️ Balance y Liquidación de Deudas

- Cálculo automático de **quién debe a quién** dentro del grupo
- **Simplificación de deudas**: calcular el mínimo de pagos necesarios para saldar todo
- Registro de pagos entre miembros para liquidar deudas
- Historial completo de liquidaciones anteriores
- Generación de **enlace o resumen compartible** para recordarle a alguien su deuda pendiente

---

### 📊 Reportes y Analítica

- **Dashboard principal** con: total gastado, presupuesto restante y top categorías del período
- Gráfica **donut/pie** con distribución por categorías
- Gráfica de **barras** con comparativa entre meses
- **Línea de tendencia** de gasto a lo largo del tiempo
- Comparativa entre miembros del grupo
- Exportación de reportes en **PDF** y **CSV**
- Filtros por: rango de fechas, categoría, miembro y método de pago

---

## 🎨 Experiencia de Usuario (UX/UI)

- Diseño **minimalista y moderno** con paleta de colores en tonos **azul índigo** o **verde esmeralda**
- **Onboarding en 3 pasos**: Crear perfil → Elegir o crear espacio → Configurar primer presupuesto
- **Modo oscuro y modo claro** con cambio automático según sistema
- Botón flotante **"+"** accesible desde cualquier pantalla para registro rápido de gasto
- Autenticación biométrica: **Face ID y huella dactilar**
- Interfaz disponible en **español e inglés** (i18n con `flutter_localizations`)
- Soporte para **tablets** con layout adaptativo

---

## 🏗️ Arquitectura Técnica

### Flutter (Frontend)

```
Framework:        Flutter (Dart) — multiplataforma iOS/Android
Estado:           Riverpod (flutter_riverpod + hooks_riverpod)
Navegación:       GoRouter con rutas protegidas por autenticación
UI:               Material 3 con ThemeData personalizado
Inyección:        get_it + injectable
```

### Backend

```
Plataforma:       Firebase
Autenticación:    Firebase Auth (email, Google, Apple)
Base de datos:    Cloud Firestore (tiempo real)
Funciones:        Cloud Functions (Node.js / TypeScript)
Notificaciones:   Firebase Cloud Messaging (FCM)
Almacenamiento:   Firebase Storage (comprobantes fotográficos)
Analítica:        Firebase Analytics
```

---

## 🗃️ Estructura de Datos (Firestore)

### Colección: `users`

```json
{
  "uid": "string",
  "displayName": "string",
  "email": "string",
  "photoURL": "string",
  "preferredCurrency": "COP | USD | EUR",
  "language": "es | en",
  "biometricEnabled": "boolean",
  "createdAt": "timestamp",
  "spaces": ["spaceId1", "spaceId2"]
}
```

### Colección: `spaces`

```json
{
  "id": "string",
  "name": "string",
  "type": "personal | couple | group",
  "currency": "string",
  "createdBy": "userId",
  "createdAt": "timestamp",
  "members": {
    "userId": {
      "role": "admin | editor | viewer",
      "joinedAt": "timestamp",
      "displayName": "string"
    }
  }
}
```

### Colección: `expenses` (subcolección de `spaces`)

```json
{
  "id": "string",
  "amount": "number",
  "currency": "string",
  "convertedAmount": "number",
  "description": "string",
  "categoryId": "string",
  "subcategoryId": "string",
  "date": "timestamp",
  "paymentMethod": "cash | card | transfer | other",
  "type": "personal | shared",
  "paidBy": "userId",
  "splitMethod": "equal | percentage | fixed",
  "splits": {
    "userId": {
      "amount": "number",
      "percentage": "number",
      "settled": "boolean"
    }
  },
  "receiptURL": "string",
  "tags": ["string"],
  "isRecurring": "boolean",
  "recurrenceRule": "weekly | biweekly | monthly | yearly",
  "createdBy": "userId",
  "createdAt": "timestamp"
}
```

### Colección: `budgets` (subcolección de `spaces`)

```json
{
  "id": "string",
  "period": "weekly | monthly | yearly",
  "totalAmount": "number",
  "startDate": "timestamp",
  "endDate": "timestamp",
  "categoryBudgets": {
    "categoryId": { "amount": "number", "spent": "number" }
  },
  "memberBudgets": {
    "userId": { "amount": "number", "spent": "number" }
  },
  "alertThresholds": [70, 90, 100],
  "alertsSent": [70]
}
```

### Colección: `categories` (global + personalizadas por espacio)

```json
{
  "id": "string",
  "name": "string",
  "icon": "string",
  "color": "string (hex)",
  "isDefault": "boolean",
  "spaceId": "string | null",
  "subcategories": [{ "id": "string", "name": "string" }]
}
```

### Colección: `balances` (subcolección de `spaces`)

```json
{
  "fromUserId": "string",
  "toUserId": "string",
  "amount": "number",
  "currency": "string",
  "updatedAt": "timestamp"
}
```

### Colección: `payments` (subcolección de `spaces`)

```json
{
  "id": "string",
  "fromUserId": "string",
  "toUserId": "string",
  "amount": "number",
  "note": "string",
  "date": "timestamp",
  "createdBy": "userId"
}
```

---

## 📁 Estructura de Carpetas del Proyecto

```
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/
│   │   └── app_router.dart
│   └── theme/
│       ├── app_theme.dart
│       ├── dark_theme.dart
│       └── light_theme.dart
├── core/
│   ├── constants/
│   ├── extensions/
│   ├── utils/
│   │   ├── currency_converter.dart
│   │   └── debt_simplifier.dart
│   └── errors/
├── data/
│   ├── datasources/
│   │   └── firebase/
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── space_model.dart
│   │   ├── expense_model.dart
│   │   ├── budget_model.dart
│   │   └── balance_model.dart
│   └── repositories/
│       ├── auth_repository.dart
│       ├── space_repository.dart
│       ├── expense_repository.dart
│       └── budget_repository.dart
├── domain/
│   ├── entities/
│   ├── use_cases/
│   │   ├── expenses/
│   │   ├── budgets/
│   │   └── balances/
│   └── repositories/ (interfaces)
└── presentation/
    ├── auth/
    │   ├── login_screen.dart
    │   └── register_screen.dart
    ├── onboarding/
    ├── home/
    │   └── dashboard_screen.dart
    ├── spaces/
    │   ├── create_space_screen.dart
    │   └── space_settings_screen.dart
    ├── expenses/
    │   ├── add_expense_screen.dart
    │   ├── expense_list_screen.dart
    │   └── expense_detail_screen.dart
    ├── budgets/
    │   ├── budget_screen.dart
    │   └── budget_progress_widget.dart
    ├── balances/
    │   ├── balance_screen.dart
    │   └── settlement_screen.dart
    ├── reports/
    │   ├── reports_screen.dart
    │   └── widgets/
    │       ├── donut_chart_widget.dart
    │       ├── bar_chart_widget.dart
    │       └── trend_line_widget.dart
    └── shared/
        ├── widgets/
        └── providers/
```

---

## 📦 Dependencias Principales (`pubspec.yaml`)

```yaml
dependencies:
  flutter_riverpod: ^2.x
  hooks_riverpod: ^2.x
  go_router: ^13.x
  firebase_core: ^2.x
  firebase_auth: ^4.x
  cloud_firestore: ^4.x
  firebase_storage: ^11.x
  firebase_messaging: ^14.x
  firebase_analytics: ^10.x
  fl_chart: ^0.68.x # Gráficas
  intl: ^0.19.x # Internacionalización y monedas
  image_picker: ^1.x # Comprobantes fotográficos
  local_auth: ^2.x # Biometría
  flutter_local_notifications: ^17.x
  get_it: ^7.x
  injectable: ^2.x
  freezed: ^2.x # Modelos inmutables
  json_serializable: ^6.x
  shared_preferences: ^2.x
  pdf: ^3.x # Exportación PDF
  csv: ^6.x # Exportación CSV
  currency_picker: ^2.x
  cached_network_image: ^3.x
```

---

## 🔒 Reglas de Seguridad (Firestore)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Usuarios: solo el propio usuario puede leer y editar su perfil
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }

    // Espacios: solo miembros pueden leer; solo admins pueden editar
    match /spaces/{spaceId} {
      allow read: if request.auth.uid in resource.data.members;
      allow create: if request.auth != null;
      allow update, delete: if resource.data.members[request.auth.uid].role == 'admin';

      // Gastos: miembros con rol editor o admin pueden crear
      match /expenses/{expenseId} {
        allow read: if request.auth.uid in get(/databases/$(database)/documents/spaces/$(spaceId)).data.members;
        allow create: if get(/databases/$(database)/documents/spaces/$(spaceId)).data.members[request.auth.uid].role in ['admin', 'editor'];
        allow update, delete: if resource.data.createdBy == request.auth.uid
          || get(/databases/$(database)/documents/spaces/$(spaceId)).data.members[request.auth.uid].role == 'admin';
      }

      // Presupuestos: solo admins crean/editan, todos los miembros leen
      match /budgets/{budgetId} {
        allow read: if request.auth.uid in get(/databases/$(database)/documents/spaces/$(spaceId)).data.members;
        allow write: if get(/databases/$(database)/documents/spaces/$(spaceId)).data.members[request.auth.uid].role == 'admin';
      }
    }
  }
}
```

---

## 🚀 Entregables a Generar (en orden)

Solicita que se genere el proyecto de forma **incremental** en este orden:

1. **Configuración inicial** del proyecto Flutter con Firebase, Riverpod y GoRouter
2. **Modelos de datos** con Freezed y serialización JSON
3. **Sistema de autenticación** con email/password, Google y Apple Sign-In
4. **CRUD de espacios** y gestión de miembros con roles
5. **CRUD de gastos** con lógica de división y gastos compartidos
6. **Sistema de categorías** (predeterminadas + personalizadas)
7. **Sistema de presupuestos** con cálculo de alertas y proyecciones
8. **Notificaciones push** con Firebase Cloud Messaging
9. **Algoritmo de simplificación de deudas** y pantalla de balances
10. **Dashboard y reportes** con fl_chart (donut, barras, tendencia)
11. **Exportación** de reportes en PDF y CSV
12. **Tests unitarios** para lógica de negocio crítica (división de gastos, simplificación de deudas, cálculo de alertas)

---

## ✅ Criterios de Aceptación

- [ ] Un usuario puede pertenecer a múltiples espacios simultáneamente
- [ ] Los gastos compartidos se calculan y dividen correctamente bajo los tres métodos
- [ ] Las alertas de presupuesto se disparan en los umbrales correctos (70%, 90%, 100%)
- [ ] El algoritmo de simplificación de deudas minimiza el número de transacciones necesarias
- [ ] Las reglas de Firestore impiden acceso no autorizado entre espacios
- [ ] La app funciona offline con sincronización posterior al reconectar
- [ ] Los reportes se exportan correctamente en PDF y CSV
- [ ] La interfaz está disponible en español e inglés
- [ ] El modo oscuro y el modo claro funcionan en ambas plataformas (iOS y Android)

---
