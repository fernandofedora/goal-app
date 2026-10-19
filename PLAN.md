# Goals App — Plan de la versión móvil (Android)

App móvil nativa de **Goals System** que consume el mismo backend que la web (`goals-server`, Express 5 + MySQL, `/api/*`). Objetivo: una app Android amigable y minimalista centrada en el uso diario (registrar gastos rápido, ver cómo voy este mes).

## 1. Decisión técnica: Flutter

| Opción | Pros | Contras |
|---|---|---|
| **Flutter (elegida)** | UI propia muy pulida (Material 3), un solo código para Android y luego iOS, gran rendimiento, buen soporte de gráficos (`fl_chart`) | Dart es un lenguaje nuevo para el equipo; no reutiliza código React |
| React Native / Expo | Reutiliza conocimiento de React y algo de lógica del cliente web | La UI web (Tailwind/Radix/Recharts) no se reutiliza de todos modos; más fricción con librerías nativas |

Flutter encaja porque la web no comparte componentes con móvil, y Material 3 da una base minimalista lista para usar.

### Stack propuesto
- **Flutter 3.47 estable**, Dart 3, Material 3 (tema claro/oscuro con la paleta de goalssis.org: esmeralda `#059669` y grises neutros; logo e ícono iguales al favicon del sitio).
- **Estado:** `flutter_riverpod`.
- **Navegación:** `go_router` (con redirect según sesión).
- **HTTP:** `dio` con interceptor (Bearer JWT, logout automático en 401 fuera de `/auth/*`, igual que `src/api.js` de la web).
- **Modelos:** clases escritas a mano con `fromJson` (son pocas y simples; se descartó `freezed`/`json_serializable` para no depender de generación de código).
- **Almacenamiento seguro del token:** `flutter_secure_storage`; preferencias con `shared_preferences` (con namespace por `publicId`, igual que `userStorage.js`).
- **i18n:** `flutter_localizations` + ARB (`en`, `es`), con textos derivados de `goals-client/src/locales/*.json`.
- **Gráficos:** `fl_chart`. **Formato moneda/fechas:** `intl`.
- **Configuración por entorno:** `--dart-define=API_URL=...` (sin `/api`, mismo criterio que `VITE_API_URL`).

## 2. Contrato con el API existente

Ya disponible, no requiere cambios para el MVP:
- `POST /auth/login` → `{ token, user }` (JWT de 7 días; payload `id`, `isSuperAdmin`). Errores 400/403 con `message`.
- `POST /auth/register`, `/auth/reset-start`, `/auth/reset-password`.
- `GET /user/me`, `PUT /user/profile`, `POST /user/change-password`.
- CRUD: `/transactions`, `/categories`, `/accounts`, `/cards`, `/budgets`, `/scheduled-payments`.
- Ahorro: `/savings/plans`, `/savings/plans/:id/summary`, `/savings/contributions`.
- Estadísticas: `GET /stats/summary?period=all|YYYY|YYYY-MM`, `GET /stats/categories-timeline`.
- CORS ya está abierto (`app.use(cors())`); en móvil nativo no aplica de todos modos.

Pendientes a revisar en `goals-server` (fase posterior):
- Verificación de email y reset de contraseña envían links a `FRONTEND_URL` (web). En el MVP se abren en el navegador; más adelante, deep links (App Links) hacia la app.
- No hay refresh token: al expirar (7 días) se pide login de nuevo. Evaluar refresh token o login biométrico.
- Notificaciones push de pagos programados (requiere FCM y tabla de device tokens).

## 3. Alcance por fases

> **Estado (2026-10-18):** Fases 0–3 implementadas y probadas en emulador contra goals-server local; CI en verde en GitHub. Pendiente: Fase 4 (calidad y lanzamiento).
>
> Decisiones tomadas al implementar:
> - Inicio, Movimientos y Presupuesto comparten un selector de **mes** (‹ octubre 2026 ›); no se ofrece "año" ni "todo" en móvil.
> - "Presupuesto" combina el presupuesto total del mes (`/budgets`) y los límites mensuales por categoría (`monthlyBudget`).
> - El historial se descarga completo y se filtra en el cliente (igual que la web), porque los filtros por tipo no existen en el API.
> - Si la descripción queda vacía al registrar rápido, se usa el nombre de la categoría (el servidor la exige).
> - Modo sin conexión: cada lista guarda su última respuesta por usuario y la muestra (con aviso) si no hay red. Es de solo lectura: guardar cambios requiere conexión.
> - Gráficas: evolución mensual por categoría de un año (`/stats/categories-timeline?period=YYYY`), con las 5 de mayor gasto activas por defecto.

### Fase 0 — Preparación (semana 1)
- Instalar Flutter SDK, Android Studio, SDK/emulador Android; `flutter doctor` en verde.
- Crear proyecto en `goal-app/` (`flutter create --org com.goals --platforms android .`).
- Estructura por features, lints (`flutter_lints`), CI básica (GitHub Actions: analyze + test + build APK).
- Configurar `API_URL` para dev (emulador: `http://10.0.2.2:4000`) y prod.

### Fase 1 — Fundamentos (semanas 2–3)
- Sistema de diseño: tema, tipografía, espaciados, componentes base (tarjeta, botón, input, monto con moneda, estado vacío, skeletons).
- Cliente HTTP + manejo de errores + modelo de sesión.
- Login, registro, recuperar contraseña; splash con chequeo de expiración del token.
- Navegación principal: barra inferior con **Inicio · Movimientos · [+] · Presupuestos · Más**.
- i18n en/es y moneda del usuario (desde `/user/me`).

### Fase 2 — MVP (semanas 4–6)
- **Dashboard:** saldo del mes, ingresos vs gastos, top categorías (gráfico dona), últimos movimientos. Selector de periodo.
- **Movimientos:** lista agrupada por día, scroll infinito, filtros (tipo, categoría, cuenta, fecha), deslizar para borrar, editar.
- **Agregar transacción rápida:** botón central, teclado numérico grande, categoría con chips, cuenta/tarjeta, fecha. Meta: registrar un gasto en < 5 segundos.
- **Categorías, cuentas y tarjetas:** CRUD simple.
- **Presupuestos:** lista con barra de progreso y alertas de exceso.
- **Perfil y ajustes:** nombre, email, moneda, idioma, tema, cambiar contraseña, cerrar sesión.

### Fase 3 — Funciones complementarias (semanas 7–8)
- Planes de ahorro con aportes y progreso.
- Pagos programados (listar, crear, pausar).
- Gráficas por categoría en el tiempo (`categories-timeline`).
- Pull-to-refresh, caché local ligera para arrancar rápido y modo sin conexión de solo lectura.

### Fase 4 — Calidad y lanzamiento (semanas 9–10)
- Tests unitarios (repositorios, parseo), widget tests de pantallas clave, prueba en dispositivos reales.
- Ícono, splash nativo, nombre de app, firma de release, `appbundle`.
- Política de privacidad, ficha de Play Store, prueba interna/cerrada en Google Play Console.

### Después (backlog)
- Deep links para verificación/reset, notificaciones push, login biométrico, widgets de pantalla de inicio, iOS, inversiones (beta cerrada) y administración de usuarios (solo superadmin; probablemente se queda en web).

## 4. Principios de UX (minimalista)
- Una acción principal por pantalla; el botón "+" siempre a mano.
- Números grandes y legibles, color solo para significado (verde ingreso, rojo gasto, ámbar alerta).
- Mucho espacio en blanco, tarjetas con bordes suaves, iconos lineales.
- Estados vacíos con guía ("Agrega tu primer gasto"), skeletons en vez de spinners.
- Modo oscuro desde el día 1. Accesibilidad: contraste AA, tamaños táctiles ≥ 48dp.

## 5. Estructura de carpetas propuesta
```
lib/
  main.dart
  app/            # router, tema, providers globales
  core/           # api client, storage, errores, formato, i18n
  features/
    auth/  dashboard/  transactions/  categories/  accounts/
    cards/ budgets/   savings/        scheduled/   profile/
      data/       # modelos + repositorio (llamadas al API)
      presentation/  # pantallas, widgets, controllers (Riverpod)
l10n/             # app_en.arb, app_es.arb
```

## 6. Definition of Done
- Funciona en Android 8+ (minSdk 26), claro y oscuro, en/es.
- Errores del API mostrados al usuario de forma clara; 401 → vuelve al login.
- `flutter analyze` sin warnings y tests en verde en CI.
