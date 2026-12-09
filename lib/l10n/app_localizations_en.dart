// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Goals';

  @override
  String get tagline => 'Personal finance, made simple.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonComingSoon => 'Coming soon';

  @override
  String get commonSearch => 'Search';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authNoAccount => 'No account?';

  @override
  String get authCreateOne => 'Create one';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authRegisterTitle => 'Create account';

  @override
  String get authName => 'Name';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authSignInLink => 'Sign in';

  @override
  String get authCheckEmailTitle => 'Check your email!';

  @override
  String authCheckEmailBody(String email) {
    return 'We\'ve sent a verification link to $email. Verify your account so you can sign in.';
  }

  @override
  String get authBackToLogin => 'Back to sign in';

  @override
  String get authResetTitle => 'Reset password';

  @override
  String get authResetBody =>
      'Enter your email and we\'ll send you a link to choose a new password.';

  @override
  String get authSendResetLink => 'Send link';

  @override
  String get authResetSent =>
      'If the email exists, you\'ll receive a recovery link shortly.';

  @override
  String get authSessionExpired =>
      'Your session expired. Please sign in again.';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationEmail => 'Enter a valid email';

  @override
  String get validationPasswordLength =>
      'Password must be at least 8 characters';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password';

  @override
  String get errorEmailNotVerified =>
      'Please verify your email before signing in.';

  @override
  String get errorAccountDisabled =>
      'This account is disabled. Contact an administrator.';

  @override
  String get errorEmailTaken => 'That email is already registered';

  @override
  String get errorNetwork => 'Can\'t reach the server. Check your connection.';

  @override
  String get errorTimeout => 'The server took too long to respond.';

  @override
  String get errorServer => 'Something went wrong on the server. Try again.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';

  @override
  String get navHome => 'Home';

  @override
  String get navTransactions => 'Activity';

  @override
  String get navAdd => 'Add';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navMore => 'More';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeBalanceLabel => 'Balance this month';

  @override
  String get homeIncome => 'Income';

  @override
  String get homeExpenses => 'Expenses';

  @override
  String get transactionsEmptyTitle => 'No transactions yet';

  @override
  String get transactionsEmptyBody => 'Tap + to record your first expense.';

  @override
  String get moreAccountSection => 'Account';

  @override
  String get moreFinanceSection => 'Finances';

  @override
  String get morePreferencesSection => 'Preferences';

  @override
  String get moreProfile => 'Profile';

  @override
  String get moreSavings => 'Savings plans';

  @override
  String get moreScheduled => 'Scheduled payments';

  @override
  String get moreCategories => 'Categories';

  @override
  String get moreAccounts => 'Accounts';

  @override
  String get moreCards => 'Cards';

  @override
  String get moreLanguage => 'Language';

  @override
  String get moreTheme => 'Theme';

  @override
  String get moreCurrency => 'Currency';

  @override
  String get moreLogout => 'Sign out';

  @override
  String get moreLogoutConfirm => 'Sign out of Goals on this device?';

  @override
  String moreVersion(String version) {
    return 'Version $version';
  }

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonDeleteTitle => 'Delete?';

  @override
  String get commonSaved => 'Saved';

  @override
  String get commonDeleted => 'Deleted';

  @override
  String get validationAmount => 'Enter an amount greater than 0';

  @override
  String get txExpense => 'Expense';

  @override
  String get txIncome => 'Income';

  @override
  String get txDescription => 'Description';

  @override
  String get txDescriptionHint => 'What was it? (optional)';

  @override
  String get txCategory => 'Category';

  @override
  String get txNoCategory => 'No category';

  @override
  String get txPaidWith => 'Paid with';

  @override
  String get txReceivedIn => 'Received in';

  @override
  String get txCash => 'Cash';

  @override
  String get txDate => 'Date';

  @override
  String get txNew => 'New transaction';

  @override
  String get txEdit => 'Edit transaction';

  @override
  String get txDeleted => 'Transaction deleted';

  @override
  String get txSaved => 'Transaction saved';

  @override
  String get txSelectSource => 'Choose a card or account';

  @override
  String get txDeleteConfirm => 'Delete this transaction?';

  @override
  String get txFilterAll => 'All';

  @override
  String get txFilterExpenses => 'Expenses';

  @override
  String get txFilterIncome => 'Income';

  @override
  String get txEmptyFiltered => 'Nothing matches this filter';

  @override
  String get homeTopCategories => 'Where your money went';

  @override
  String get homeRecent => 'Latest transactions';

  @override
  String get homeNoExpenses => 'No expenses this month';

  @override
  String get homeMonthlyBudget => 'Monthly budget';

  @override
  String budgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String budgetOver(String amount) {
    return '$amount over';
  }

  @override
  String budgetSpentOf(String spent, String total) {
    return '$spent of $total';
  }

  @override
  String get budgetsMonthlyTitle => 'Monthly budget';

  @override
  String get budgetsSet => 'Set budget';

  @override
  String get budgetsNoMonthly => 'No budget for this month yet.';

  @override
  String get budgetsByCategory => 'By category';

  @override
  String get budgetsCategoryEmpty =>
      'Give a category a monthly limit to track it here.';

  @override
  String get budgetsManageCategories => 'Manage categories';

  @override
  String get budgetsAmount => 'Amount';

  @override
  String get budgetsDeleteConfirm => 'Delete the budget for this month?';

  @override
  String get categoryName => 'Name';

  @override
  String get categoryType => 'Type';

  @override
  String get categoryColor => 'Color';

  @override
  String get categoryMonthlyLimit => 'Monthly limit';

  @override
  String get categoryNew => 'New category';

  @override
  String get categoryEdit => 'Edit category';

  @override
  String get categoriesEmpty => 'No categories yet';

  @override
  String categoryDeleteConfirm(String name) {
    return 'Delete \"$name\"? Its transactions will stay without a category.';
  }

  @override
  String get accountName => 'Name';

  @override
  String get accountInitialBalance => 'Initial balance';

  @override
  String get accountExcluded => 'Keep out of totals';

  @override
  String get accountExcludedHint =>
      'Its transactions won\'t count on the dashboard.';

  @override
  String get accountNew => 'New account';

  @override
  String get accountEdit => 'Edit account';

  @override
  String get accountsEmpty => 'No accounts yet';

  @override
  String accountDeleteConfirm(String name) {
    return 'Delete the account \"$name\"?';
  }

  @override
  String get accountExcludedBadge => 'Not in totals';

  @override
  String get cardName => 'Name';

  @override
  String get cardLast4 => 'Last 4 digits';

  @override
  String get cardLast4Invalid => 'Enter the last 4 digits';

  @override
  String get cardNew => 'New card';

  @override
  String get cardEdit => 'Edit card';

  @override
  String get cardsEmpty => 'No cards yet';

  @override
  String cardDeleteConfirm(String name) {
    return 'Delete the card \"$name\"?';
  }

  @override
  String get profileName => 'Name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileCurrentPassword => 'Current password';

  @override
  String get profileCurrentPasswordHint => 'Needed only to change your email';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String get profileChangePassword => 'Change password';

  @override
  String get profileNewPassword => 'New password';

  @override
  String get profilePasswordRule =>
      'At least 8 characters, with upper and lower case letters and a number';

  @override
  String get profilePasswordChanged => 'Password updated';

  @override
  String get offlineBanner => 'Offline — showing saved data';

  @override
  String get savingsEmptyTitle => 'No savings plans yet';

  @override
  String get savingsEmptyBody => 'Create a goal and track how close you are.';

  @override
  String get savingsNew => 'New plan';

  @override
  String get savingsEdit => 'Edit plan';

  @override
  String get savingsName => 'Name';

  @override
  String get savingsTarget => 'Target amount';

  @override
  String get savingsLinkedCategory => 'Linked category';

  @override
  String get savingsLinkedHint =>
      'Transactions in this category count as contributions.';

  @override
  String get savingsNoLink => 'None';

  @override
  String get savingsArchived => 'Archived';

  @override
  String get savingsArchive => 'Archive plan';

  @override
  String savingsDeleteConfirm(String name) {
    return 'Delete the plan \"$name\" and its contributions?';
  }

  @override
  String savingsRemaining(String amount) {
    return '$amount to go';
  }

  @override
  String get savingsReached => 'Goal reached!';

  @override
  String get savingsContributions => 'Contributions';

  @override
  String get savingsAddContribution => 'Add contribution';

  @override
  String get savingsNoContributions => 'No contributions yet';

  @override
  String savingsAuto(String category) {
    return 'Automatic · $category';
  }

  @override
  String get savingsContributionDeleteConfirm => 'Delete this contribution?';

  @override
  String get savingsNote => 'Note';

  @override
  String get scheduledEmptyTitle => 'No scheduled payments';

  @override
  String get scheduledEmptyBody =>
      'Recurring income and bills are recorded automatically on their date.';

  @override
  String get scheduledNew => 'New scheduled payment';

  @override
  String get scheduledEdit => 'Edit scheduled payment';

  @override
  String get scheduledName => 'Name';

  @override
  String get scheduledPeriod => 'Repeats';

  @override
  String get scheduledStart => 'Starts';

  @override
  String get scheduledEnd => 'Ends';

  @override
  String get scheduledNoEnd => 'No end date';

  @override
  String scheduledUntil(String date) {
    return 'Until $date';
  }

  @override
  String get scheduledOngoing => 'Ongoing';

  @override
  String scheduledNext(String date) {
    return 'Next: $date';
  }

  @override
  String get scheduledPaused => 'Paused';

  @override
  String scheduledMonthlyEstimate(String amount) {
    return 'About $amount per month in active expenses';
  }

  @override
  String scheduledDeleteConfirm(String name) {
    return 'Delete \"$name\"? Transactions already recorded stay.';
  }

  @override
  String get scheduledCategoryRequired => 'Choose a category';

  @override
  String get scheduledEndBeforeStart =>
      'The end date can\'t be before the start';

  @override
  String get periodDaily => 'Daily';

  @override
  String get periodWeekly => 'Weekly';

  @override
  String get periodBiWeekly => 'Every 2 weeks';

  @override
  String get periodMonthly => 'Monthly';

  @override
  String get periodQuarterly => 'Quarterly';

  @override
  String get periodYearly => 'Yearly';

  @override
  String get moreCharts => 'Charts';

  @override
  String get chartsTitle => 'Spending by category';

  @override
  String get chartsEmpty => 'No expenses with a category this year';

  @override
  String chartsTotalYear(String year) {
    return 'Total $year';
  }
}
