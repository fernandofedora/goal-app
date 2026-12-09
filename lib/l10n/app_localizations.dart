import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Personal finance, made simple.'**
  String get tagline;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get commonComingSoon;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account?'**
  String get authNoAccount;

  /// No description provided for @authCreateOne.
  ///
  /// In en, this message translates to:
  /// **'Create one'**
  String get authCreateOne;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authRegisterTitle;

  /// No description provided for @authName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get authName;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authSignInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInLink;

  /// No description provided for @authCheckEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email!'**
  String get authCheckEmailTitle;

  /// No description provided for @authCheckEmailBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a verification link to {email}. Verify your account so you can sign in.'**
  String authCheckEmailBody(String email);

  /// No description provided for @authBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToLogin;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetTitle;

  /// No description provided for @authResetBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link to choose a new password.'**
  String get authResetBody;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get authSendResetLink;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'If the email exists, you\'ll receive a recovery link shortly.'**
  String get authResetSent;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get authSessionExpired;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validationRequired;

  /// No description provided for @validationEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get validationEmail;

  /// No description provided for @validationPasswordLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get validationPasswordLength;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email before signing in.'**
  String get errorEmailNotVerified;

  /// No description provided for @errorAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled. Contact an administrator.'**
  String get errorAccountDisabled;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'That email is already registered'**
  String get errorEmailTaken;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to respond.'**
  String get errorTimeout;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Try again.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navTransactions;

  /// No description provided for @navAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get navAdd;

  /// No description provided for @navBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance this month'**
  String get homeBalanceLabel;

  /// No description provided for @homeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get homeIncome;

  /// No description provided for @homeExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get homeExpenses;

  /// No description provided for @transactionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get transactionsEmptyTitle;

  /// No description provided for @transactionsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + to record your first expense.'**
  String get transactionsEmptyBody;

  /// No description provided for @moreAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get moreAccountSection;

  /// No description provided for @moreFinanceSection.
  ///
  /// In en, this message translates to:
  /// **'Finances'**
  String get moreFinanceSection;

  /// No description provided for @morePreferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get morePreferencesSection;

  /// No description provided for @moreProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get moreProfile;

  /// No description provided for @moreSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings plans'**
  String get moreSavings;

  /// No description provided for @moreScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled payments'**
  String get moreScheduled;

  /// No description provided for @moreCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get moreCategories;

  /// No description provided for @moreAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get moreAccounts;

  /// No description provided for @moreCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get moreCards;

  /// No description provided for @moreLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get moreLanguage;

  /// No description provided for @moreTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get moreTheme;

  /// No description provided for @moreCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get moreCurrency;

  /// No description provided for @moreLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get moreLogout;

  /// No description provided for @moreLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out of Goals on this device?'**
  String get moreLogoutConfirm;

  /// No description provided for @moreVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String moreVersion(String version);

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get commonSeeAll;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get commonDeleteTitle;

  /// No description provided for @commonSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get commonSaved;

  /// No description provided for @commonDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get commonDeleted;

  /// No description provided for @validationAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0'**
  String get validationAmount;

  /// No description provided for @txExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get txExpense;

  /// No description provided for @txIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txIncome;

  /// No description provided for @txDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get txDescription;

  /// No description provided for @txDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What was it? (optional)'**
  String get txDescriptionHint;

  /// No description provided for @txCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get txCategory;

  /// No description provided for @txNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get txNoCategory;

  /// No description provided for @txPaidWith.
  ///
  /// In en, this message translates to:
  /// **'Paid with'**
  String get txPaidWith;

  /// No description provided for @txReceivedIn.
  ///
  /// In en, this message translates to:
  /// **'Received in'**
  String get txReceivedIn;

  /// No description provided for @txCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get txCash;

  /// No description provided for @txDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get txDate;

  /// No description provided for @txNew.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get txNew;

  /// No description provided for @txEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get txEdit;

  /// No description provided for @txDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get txDeleted;

  /// No description provided for @txSaved.
  ///
  /// In en, this message translates to:
  /// **'Transaction saved'**
  String get txSaved;

  /// No description provided for @txSelectSource.
  ///
  /// In en, this message translates to:
  /// **'Choose a card or account'**
  String get txSelectSource;

  /// No description provided for @txDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this transaction?'**
  String get txDeleteConfirm;

  /// No description provided for @txFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get txFilterAll;

  /// No description provided for @txFilterExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get txFilterExpenses;

  /// No description provided for @txFilterIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txFilterIncome;

  /// No description provided for @txEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this filter'**
  String get txEmptyFiltered;

  /// No description provided for @homeTopCategories.
  ///
  /// In en, this message translates to:
  /// **'Where your money went'**
  String get homeTopCategories;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Latest transactions'**
  String get homeRecent;

  /// No description provided for @homeNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get homeNoExpenses;

  /// No description provided for @homeMonthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get homeMonthlyBudget;

  /// No description provided for @budgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetLeft(String amount);

  /// No description provided for @budgetOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String budgetOver(String amount);

  /// No description provided for @budgetSpentOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {total}'**
  String budgetSpentOf(String spent, String total);

  /// No description provided for @budgetsMonthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get budgetsMonthlyTitle;

  /// No description provided for @budgetsSet.
  ///
  /// In en, this message translates to:
  /// **'Set budget'**
  String get budgetsSet;

  /// No description provided for @budgetsNoMonthly.
  ///
  /// In en, this message translates to:
  /// **'No budget for this month yet.'**
  String get budgetsNoMonthly;

  /// No description provided for @budgetsByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get budgetsByCategory;

  /// No description provided for @budgetsCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Give a category a monthly limit to track it here.'**
  String get budgetsCategoryEmpty;

  /// No description provided for @budgetsManageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get budgetsManageCategories;

  /// No description provided for @budgetsAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get budgetsAmount;

  /// No description provided for @budgetsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the budget for this month?'**
  String get budgetsDeleteConfirm;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get categoryName;

  /// No description provided for @categoryType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get categoryType;

  /// No description provided for @categoryColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categoryColor;

  /// No description provided for @categoryMonthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get categoryMonthlyLimit;

  /// No description provided for @categoryNew.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryNew;

  /// No description provided for @categoryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoryEdit;

  /// No description provided for @categoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get categoriesEmpty;

  /// No description provided for @categoryDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Its transactions will stay without a category.'**
  String categoryDeleteConfirm(String name);

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountName;

  /// No description provided for @accountInitialBalance.
  ///
  /// In en, this message translates to:
  /// **'Initial balance'**
  String get accountInitialBalance;

  /// No description provided for @accountExcluded.
  ///
  /// In en, this message translates to:
  /// **'Keep out of totals'**
  String get accountExcluded;

  /// No description provided for @accountExcludedHint.
  ///
  /// In en, this message translates to:
  /// **'Its transactions won\'t count on the dashboard.'**
  String get accountExcludedHint;

  /// No description provided for @accountNew.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get accountNew;

  /// No description provided for @accountEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get accountEdit;

  /// No description provided for @accountsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get accountsEmpty;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the account \"{name}\"?'**
  String accountDeleteConfirm(String name);

  /// No description provided for @accountExcludedBadge.
  ///
  /// In en, this message translates to:
  /// **'Not in totals'**
  String get accountExcludedBadge;

  /// No description provided for @cardName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get cardName;

  /// No description provided for @cardLast4.
  ///
  /// In en, this message translates to:
  /// **'Last 4 digits'**
  String get cardLast4;

  /// No description provided for @cardLast4Invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the last 4 digits'**
  String get cardLast4Invalid;

  /// No description provided for @cardNew.
  ///
  /// In en, this message translates to:
  /// **'New card'**
  String get cardNew;

  /// No description provided for @cardEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit card'**
  String get cardEdit;

  /// No description provided for @cardsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cards yet'**
  String get cardsEmpty;

  /// No description provided for @cardDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the card \"{name}\"?'**
  String cardDeleteConfirm(String name);

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get profileCurrentPassword;

  /// No description provided for @profileCurrentPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Needed only to change your email'**
  String get profileCurrentPasswordHint;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileSaved;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePassword;

  /// No description provided for @profileNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get profileNewPassword;

  /// No description provided for @profilePasswordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters, with upper and lower case letters and a number'**
  String get profilePasswordRule;

  /// No description provided for @profilePasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get profilePasswordChanged;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing saved data'**
  String get offlineBanner;

  /// No description provided for @savingsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No savings plans yet'**
  String get savingsEmptyTitle;

  /// No description provided for @savingsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create a goal and track how close you are.'**
  String get savingsEmptyBody;

  /// No description provided for @savingsNew.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get savingsNew;

  /// No description provided for @savingsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get savingsEdit;

  /// No description provided for @savingsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get savingsName;

  /// No description provided for @savingsTarget.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get savingsTarget;

  /// No description provided for @savingsLinkedCategory.
  ///
  /// In en, this message translates to:
  /// **'Linked category'**
  String get savingsLinkedCategory;

  /// No description provided for @savingsLinkedHint.
  ///
  /// In en, this message translates to:
  /// **'Transactions in this category count as contributions.'**
  String get savingsLinkedHint;

  /// No description provided for @savingsNoLink.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get savingsNoLink;

  /// No description provided for @savingsArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get savingsArchived;

  /// No description provided for @savingsArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive plan'**
  String get savingsArchive;

  /// No description provided for @savingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the plan \"{name}\" and its contributions?'**
  String savingsDeleteConfirm(String name);

  /// No description provided for @savingsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String savingsRemaining(String amount);

  /// No description provided for @savingsReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached!'**
  String get savingsReached;

  /// No description provided for @savingsContributions.
  ///
  /// In en, this message translates to:
  /// **'Contributions'**
  String get savingsContributions;

  /// No description provided for @savingsAddContribution.
  ///
  /// In en, this message translates to:
  /// **'Add contribution'**
  String get savingsAddContribution;

  /// No description provided for @savingsNoContributions.
  ///
  /// In en, this message translates to:
  /// **'No contributions yet'**
  String get savingsNoContributions;

  /// No description provided for @savingsAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic · {category}'**
  String savingsAuto(String category);

  /// No description provided for @savingsContributionDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this contribution?'**
  String get savingsContributionDeleteConfirm;

  /// No description provided for @savingsNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get savingsNote;

  /// No description provided for @scheduledEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No scheduled payments'**
  String get scheduledEmptyTitle;

  /// No description provided for @scheduledEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Recurring income and bills are recorded automatically on their date.'**
  String get scheduledEmptyBody;

  /// No description provided for @scheduledNew.
  ///
  /// In en, this message translates to:
  /// **'New scheduled payment'**
  String get scheduledNew;

  /// No description provided for @scheduledEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit scheduled payment'**
  String get scheduledEdit;

  /// No description provided for @scheduledName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get scheduledName;

  /// No description provided for @scheduledPeriod.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get scheduledPeriod;

  /// No description provided for @scheduledStart.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get scheduledStart;

  /// No description provided for @scheduledEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get scheduledEnd;

  /// No description provided for @scheduledNoEnd.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get scheduledNoEnd;

  /// No description provided for @scheduledUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String scheduledUntil(String date);

  /// No description provided for @scheduledOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get scheduledOngoing;

  /// No description provided for @scheduledNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String scheduledNext(String date);

  /// No description provided for @scheduledPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get scheduledPaused;

  /// No description provided for @scheduledMonthlyEstimate.
  ///
  /// In en, this message translates to:
  /// **'About {amount} per month in active expenses'**
  String scheduledMonthlyEstimate(String amount);

  /// No description provided for @scheduledDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Transactions already recorded stay.'**
  String scheduledDeleteConfirm(String name);

  /// No description provided for @scheduledCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get scheduledCategoryRequired;

  /// No description provided for @scheduledEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end date can\'t be before the start'**
  String get scheduledEndBeforeStart;

  /// No description provided for @periodDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get periodDaily;

  /// No description provided for @periodWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get periodWeekly;

  /// No description provided for @periodBiWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every 2 weeks'**
  String get periodBiWeekly;

  /// No description provided for @periodMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get periodMonthly;

  /// No description provided for @periodQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get periodQuarterly;

  /// No description provided for @periodYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get periodYearly;

  /// No description provided for @moreCharts.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get moreCharts;

  /// No description provided for @chartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get chartsTitle;

  /// No description provided for @chartsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses with a category this year'**
  String get chartsEmpty;

  /// No description provided for @chartsTotalYear.
  ///
  /// In en, this message translates to:
  /// **'Total {year}'**
  String chartsTotalYear(String year);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
