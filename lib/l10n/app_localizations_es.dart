// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Goals';

  @override
  String get tagline => 'Finanzas personales, simples.';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonComingSoon => 'Próximamente';

  @override
  String get commonSearch => 'Buscar';

  @override
  String get authEmail => 'Correo electrónico';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authShowPassword => 'Mostrar contraseña';

  @override
  String get authHidePassword => 'Ocultar contraseña';

  @override
  String get authSignIn => 'Iniciar sesión';

  @override
  String get authNoAccount => '¿No tienes cuenta?';

  @override
  String get authCreateOne => 'Crea una';

  @override
  String get authForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get authRegisterTitle => 'Crear cuenta';

  @override
  String get authName => 'Nombre';

  @override
  String get authSignUp => 'Registrarse';

  @override
  String get authHaveAccount => '¿Ya tienes una cuenta?';

  @override
  String get authSignInLink => 'Inicia sesión';

  @override
  String get authCheckEmailTitle => '¡Revisa tu correo!';

  @override
  String authCheckEmailBody(String email) {
    return 'Enviamos un enlace de verificación a $email. Verifica tu cuenta para poder iniciar sesión.';
  }

  @override
  String get authBackToLogin => 'Volver a iniciar sesión';

  @override
  String get authResetTitle => 'Recuperar contraseña';

  @override
  String get authResetBody =>
      'Escribe tu correo y te enviaremos un enlace para elegir una nueva contraseña.';

  @override
  String get authSendResetLink => 'Enviar enlace';

  @override
  String get authResetSent =>
      'Si el correo existe, recibirás un enlace de recuperación en breve.';

  @override
  String get authSessionExpired => 'Tu sesión expiró. Inicia sesión de nuevo.';

  @override
  String get validationRequired => 'Este campo es obligatorio';

  @override
  String get validationEmail => 'Escribe un correo válido';

  @override
  String get validationPasswordLength =>
      'La contraseña debe tener al menos 8 caracteres';

  @override
  String get errorInvalidCredentials => 'Correo o contraseña incorrectos';

  @override
  String get errorEmailNotVerified =>
      'Verifica tu correo electrónico antes de iniciar sesión.';

  @override
  String get errorAccountDisabled =>
      'Esta cuenta está desactivada. Contacta a un administrador.';

  @override
  String get errorEmailTaken => 'Ese correo ya está registrado';

  @override
  String get errorNetwork =>
      'No se puede conectar con el servidor. Revisa tu conexión.';

  @override
  String get errorTimeout => 'El servidor tardó demasiado en responder.';

  @override
  String get errorServer => 'Algo falló en el servidor. Inténtalo de nuevo.';

  @override
  String get errorUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get navHome => 'Inicio';

  @override
  String get navTransactions => 'Movimientos';

  @override
  String get navAdd => 'Agregar';

  @override
  String get navBudgets => 'Presupuesto';

  @override
  String get navMore => 'Más';

  @override
  String homeGreeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get homeBalanceLabel => 'Balance del mes';

  @override
  String get homeIncome => 'Ingresos';

  @override
  String get homeExpenses => 'Gastos';

  @override
  String get transactionsEmptyTitle => 'Aún no hay movimientos';

  @override
  String get transactionsEmptyBody => 'Toca + para registrar tu primer gasto.';

  @override
  String get moreAccountSection => 'Cuenta';

  @override
  String get moreFinanceSection => 'Finanzas';

  @override
  String get morePreferencesSection => 'Preferencias';

  @override
  String get moreProfile => 'Perfil';

  @override
  String get moreSavings => 'Planes de ahorro';

  @override
  String get moreScheduled => 'Pagos programados';

  @override
  String get moreCategories => 'Categorías';

  @override
  String get moreAccounts => 'Cuentas';

  @override
  String get moreCards => 'Tarjetas';

  @override
  String get moreLanguage => 'Idioma';

  @override
  String get moreTheme => 'Tema';

  @override
  String get moreCurrency => 'Moneda';

  @override
  String get moreLogout => 'Cerrar sesión';

  @override
  String get moreLogoutConfirm =>
      '¿Cerrar sesión de Goals en este dispositivo?';

  @override
  String moreVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get commonSeeAll => 'Ver todo';

  @override
  String get commonOptional => 'Opcional';

  @override
  String get commonToday => 'Hoy';

  @override
  String get commonYesterday => 'Ayer';

  @override
  String get commonAdd => 'Agregar';

  @override
  String get commonDeleteTitle => '¿Eliminar?';

  @override
  String get commonSaved => 'Guardado';

  @override
  String get commonDeleted => 'Eliminado';

  @override
  String get validationAmount => 'Escribe un monto mayor que 0';

  @override
  String get txExpense => 'Gasto';

  @override
  String get txIncome => 'Ingreso';

  @override
  String get txDescription => 'Descripción';

  @override
  String get txDescriptionHint => '¿Qué fue? (opcional)';

  @override
  String get txCategory => 'Categoría';

  @override
  String get txNoCategory => 'Sin categoría';

  @override
  String get txPaidWith => 'Pagado con';

  @override
  String get txReceivedIn => 'Recibido en';

  @override
  String get txCash => 'Efectivo';

  @override
  String get txDate => 'Fecha';

  @override
  String get txNew => 'Nuevo movimiento';

  @override
  String get txEdit => 'Editar movimiento';

  @override
  String get txDeleted => 'Movimiento eliminado';

  @override
  String get txSaved => 'Movimiento guardado';

  @override
  String get txSelectSource => 'Elige una tarjeta o cuenta';

  @override
  String get txDeleteConfirm => '¿Eliminar este movimiento?';

  @override
  String get txFilterAll => 'Todos';

  @override
  String get txFilterExpenses => 'Gastos';

  @override
  String get txFilterIncome => 'Ingresos';

  @override
  String get txEmptyFiltered => 'Nada coincide con este filtro';

  @override
  String get homeTopCategories => 'En qué gastaste';

  @override
  String get homeRecent => 'Últimos movimientos';

  @override
  String get homeNoExpenses => 'Sin gastos este mes';

  @override
  String get homeMonthlyBudget => 'Presupuesto del mes';

  @override
  String budgetLeft(String amount) {
    return 'Quedan $amount';
  }

  @override
  String budgetOver(String amount) {
    return '$amount por encima';
  }

  @override
  String budgetSpentOf(String spent, String total) {
    return '$spent de $total';
  }

  @override
  String get budgetsMonthlyTitle => 'Presupuesto del mes';

  @override
  String get budgetsSet => 'Definir presupuesto';

  @override
  String get budgetsNoMonthly => 'Aún no hay presupuesto para este mes.';

  @override
  String get budgetsByCategory => 'Por categoría';

  @override
  String get budgetsCategoryEmpty =>
      'Ponle un límite mensual a una categoría para seguirla aquí.';

  @override
  String get budgetsManageCategories => 'Gestionar categorías';

  @override
  String get budgetsAmount => 'Monto';

  @override
  String get budgetsDeleteConfirm => '¿Eliminar el presupuesto de este mes?';

  @override
  String get categoryName => 'Nombre';

  @override
  String get categoryType => 'Tipo';

  @override
  String get categoryColor => 'Color';

  @override
  String get categoryMonthlyLimit => 'Límite mensual';

  @override
  String get categoryNew => 'Nueva categoría';

  @override
  String get categoryEdit => 'Editar categoría';

  @override
  String get categoriesEmpty => 'Aún no hay categorías';

  @override
  String categoryDeleteConfirm(String name) {
    return '¿Eliminar \"$name\"? Sus movimientos quedarán sin categoría.';
  }

  @override
  String get accountName => 'Nombre';

  @override
  String get accountInitialBalance => 'Saldo inicial';

  @override
  String get accountExcluded => 'No sumar en totales';

  @override
  String get accountExcludedHint => 'Sus movimientos no cuentan en el inicio.';

  @override
  String get accountNew => 'Nueva cuenta';

  @override
  String get accountEdit => 'Editar cuenta';

  @override
  String get accountsEmpty => 'Aún no hay cuentas';

  @override
  String accountDeleteConfirm(String name) {
    return '¿Eliminar la cuenta \"$name\"?';
  }

  @override
  String get accountExcludedBadge => 'Fuera de totales';

  @override
  String get cardName => 'Nombre';

  @override
  String get cardLast4 => 'Últimos 4 dígitos';

  @override
  String get cardLast4Invalid => 'Escribe los últimos 4 dígitos';

  @override
  String get cardNew => 'Nueva tarjeta';

  @override
  String get cardEdit => 'Editar tarjeta';

  @override
  String get cardsEmpty => 'Aún no hay tarjetas';

  @override
  String cardDeleteConfirm(String name) {
    return '¿Eliminar la tarjeta \"$name\"?';
  }

  @override
  String get profileName => 'Nombre';

  @override
  String get profileEmail => 'Correo electrónico';

  @override
  String get profileCurrentPassword => 'Contraseña actual';

  @override
  String get profileCurrentPasswordHint =>
      'Solo hace falta para cambiar el correo';

  @override
  String get profileSaved => 'Perfil actualizado';

  @override
  String get profileChangePassword => 'Cambiar contraseña';

  @override
  String get profileNewPassword => 'Nueva contraseña';

  @override
  String get profilePasswordRule =>
      'Mínimo 8 caracteres, con mayúsculas, minúsculas y un número';

  @override
  String get profilePasswordChanged => 'Contraseña actualizada';

  @override
  String get offlineBanner => 'Sin conexión — mostrando datos guardados';

  @override
  String get savingsEmptyTitle => 'Aún no hay planes de ahorro';

  @override
  String get savingsEmptyBody => 'Crea una meta y sigue cuánto te falta.';

  @override
  String get savingsNew => 'Nuevo plan';

  @override
  String get savingsEdit => 'Editar plan';

  @override
  String get savingsName => 'Nombre';

  @override
  String get savingsTarget => 'Monto objetivo';

  @override
  String get savingsLinkedCategory => 'Categoría vinculada';

  @override
  String get savingsLinkedHint =>
      'Los movimientos de esta categoría cuentan como aportes.';

  @override
  String get savingsNoLink => 'Ninguna';

  @override
  String get savingsArchived => 'Archivado';

  @override
  String get savingsArchive => 'Archivar plan';

  @override
  String savingsDeleteConfirm(String name) {
    return '¿Eliminar el plan \"$name\" y sus aportes?';
  }

  @override
  String savingsRemaining(String amount) {
    return 'Faltan $amount';
  }

  @override
  String get savingsReached => '¡Meta alcanzada!';

  @override
  String get savingsContributions => 'Aportes';

  @override
  String get savingsAddContribution => 'Agregar aporte';

  @override
  String get savingsNoContributions => 'Aún no hay aportes';

  @override
  String savingsAuto(String category) {
    return 'Automático · $category';
  }

  @override
  String get savingsContributionDeleteConfirm => '¿Eliminar este aporte?';

  @override
  String get savingsNote => 'Nota';

  @override
  String get scheduledEmptyTitle => 'No hay pagos programados';

  @override
  String get scheduledEmptyBody =>
      'Ingresos y cuentas recurrentes se registran solos en su fecha.';

  @override
  String get scheduledNew => 'Nuevo pago programado';

  @override
  String get scheduledEdit => 'Editar pago programado';

  @override
  String get scheduledName => 'Nombre';

  @override
  String get scheduledPeriod => 'Se repite';

  @override
  String get scheduledStart => 'Empieza';

  @override
  String get scheduledEnd => 'Termina';

  @override
  String get scheduledNoEnd => 'Sin fecha de fin';

  @override
  String scheduledUntil(String date) {
    return 'Hasta $date';
  }

  @override
  String get scheduledOngoing => 'Indefinido';

  @override
  String scheduledNext(String date) {
    return 'Próximo: $date';
  }

  @override
  String get scheduledPaused => 'Pausado';

  @override
  String scheduledMonthlyEstimate(String amount) {
    return 'Unos $amount al mes en gastos activos';
  }

  @override
  String scheduledDeleteConfirm(String name) {
    return '¿Eliminar \"$name\"? Los movimientos ya registrados se mantienen.';
  }

  @override
  String get scheduledCategoryRequired => 'Elige una categoría';

  @override
  String get scheduledEndBeforeStart =>
      'La fecha de fin no puede ser anterior al inicio';

  @override
  String get periodDaily => 'Diario';

  @override
  String get periodWeekly => 'Semanal';

  @override
  String get periodBiWeekly => 'Quincenal';

  @override
  String get periodMonthly => 'Mensual';

  @override
  String get periodQuarterly => 'Trimestral';

  @override
  String get periodYearly => 'Anual';

  @override
  String get moreCharts => 'Gráficas';

  @override
  String get chartsTitle => 'Gasto por categoría';

  @override
  String get chartsEmpty => 'Sin gastos con categoría este año';

  @override
  String chartsTotalYear(String year) {
    return 'Total $year';
  }
}
