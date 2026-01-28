import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @cpos1.
  ///
  /// In en, this message translates to:
  /// **'Change Your Password'**
  String get cpos1;

  /// No description provided for @cpos2.
  ///
  /// In en, this message translates to:
  /// **'Enter the OTP and your new password'**
  String get cpos2;

  /// No description provided for @cpos3.
  ///
  /// In en, this message translates to:
  /// **'Create New Password'**
  String get cpos3;

  /// No description provided for @cpos4.
  ///
  /// In en, this message translates to:
  /// **'OTP Code'**
  String get cpos4;

  /// No description provided for @cpos5.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit OTP'**
  String get cpos5;

  /// No description provided for @cpos6.
  ///
  /// In en, this message translates to:
  /// **'Please enter the OTP code'**
  String get cpos6;

  /// No description provided for @cpos7.
  ///
  /// In en, this message translates to:
  /// **'OTP code must be 6 digits'**
  String get cpos7;

  /// No description provided for @cpos8.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get cpos8;

  /// No description provided for @cpos9.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get cpos9;

  /// No description provided for @cpos10.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new password'**
  String get cpos10;

  /// No description provided for @cpos11.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get cpos11;

  /// No description provided for @cpos12.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get cpos12;

  /// No description provided for @cpos13.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get cpos13;

  /// No description provided for @cpos14.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get cpos14;

  /// No description provided for @cpos15.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get cpos15;

  /// No description provided for @cpos16.
  ///
  /// In en, this message translates to:
  /// **'RESET PASSWORD'**
  String get cpos16;

  /// No description provided for @cpos17.
  ///
  /// In en, this message translates to:
  /// **'Password has been reset successfully'**
  String get cpos17;

  /// No description provided for @cpos18.
  ///
  /// In en, this message translates to:
  /// **'OTP has expired'**
  String get cpos18;

  /// No description provided for @cpos19.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP'**
  String get cpos19;

  /// No description provided for @cpos20.
  ///
  /// In en, this message translates to:
  /// **'Password reset successful'**
  String get cpos20;

  /// No description provided for @cpos21.
  ///
  /// In en, this message translates to:
  /// **'Validation error occurred'**
  String get cpos21;

  /// No description provided for @cpos22.
  ///
  /// In en, this message translates to:
  /// **'Password reset failed'**
  String get cpos22;

  /// No description provided for @cpos23.
  ///
  /// In en, this message translates to:
  /// **'Value error, Password must be at least 6 characters long'**
  String get cpos23;

  /// No description provided for @cpos24.
  ///
  /// In en, this message translates to:
  /// **'Value error, Password must contain at least one letter'**
  String get cpos24;

  /// No description provided for @cpos25.
  ///
  /// In en, this message translates to:
  /// **'Value error, Password must contain at least one number'**
  String get cpos25;

  /// No description provided for @cps1.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get cps1;

  /// No description provided for @cps2.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we\'ll send you instructions to change your password.'**
  String get cps2;

  /// No description provided for @cps3.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get cps3;

  /// No description provided for @cps4.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email'**
  String get cps4;

  /// No description provided for @cps5.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get cps5;

  /// No description provided for @cps6.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get cps6;

  /// No description provided for @cps7.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get cps7;

  /// No description provided for @cps8.
  ///
  /// In en, this message translates to:
  /// **'Password reset instructions sent to your email'**
  String get cps8;

  /// No description provided for @cps9.
  ///
  /// In en, this message translates to:
  /// **'Password reset failed'**
  String get cps9;

  /// No description provided for @cps10.
  ///
  /// In en, this message translates to:
  /// **'Network error, please try again'**
  String get cps10;

  /// No description provided for @cps11.
  ///
  /// In en, this message translates to:
  /// **'An OTP has been sent to your email'**
  String get cps11;

  /// No description provided for @gs1.
  ///
  /// In en, this message translates to:
  /// **'Prediction: '**
  String get gs1;

  /// No description provided for @gs2.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get gs2;

  /// No description provided for @gs3.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get gs3;

  /// No description provided for @gs4.
  ///
  /// In en, this message translates to:
  /// **'Loading your images...'**
  String get gs4;

  /// No description provided for @gs5.
  ///
  /// In en, this message translates to:
  /// **'Error loading images'**
  String get gs5;

  /// No description provided for @gs6.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get gs6;

  /// No description provided for @gs7.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get gs7;

  /// No description provided for @gs8.
  ///
  /// In en, this message translates to:
  /// **'No images uploaded yet'**
  String get gs8;

  /// No description provided for @gs9.
  ///
  /// In en, this message translates to:
  /// **'Upload your first medical image to see results here'**
  String get gs9;

  /// No description provided for @gs10.
  ///
  /// In en, this message translates to:
  /// **'Prediction'**
  String get gs10;

  /// No description provided for @gs11.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get gs11;

  /// No description provided for @historyS1.
  ///
  /// In en, this message translates to:
  /// **'Analysis Result'**
  String get historyS1;

  /// No description provided for @historyS2.
  ///
  /// In en, this message translates to:
  /// **'Date: '**
  String get historyS2;

  /// No description provided for @historyS3.
  ///
  /// In en, this message translates to:
  /// **'Medical History'**
  String get historyS3;

  /// No description provided for @historyS4.
  ///
  /// In en, this message translates to:
  /// **'Refresh History'**
  String get historyS4;

  /// No description provided for @historyS5.
  ///
  /// In en, this message translates to:
  /// **'Loading your medical history...'**
  String get historyS5;

  /// No description provided for @historyS6.
  ///
  /// In en, this message translates to:
  /// **'Error loading history'**
  String get historyS6;

  /// No description provided for @historyS7.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get historyS7;

  /// No description provided for @historyS8.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get historyS8;

  /// No description provided for @historyS9.
  ///
  /// In en, this message translates to:
  /// **'No medical history yet'**
  String get historyS9;

  /// No description provided for @historyS10.
  ///
  /// In en, this message translates to:
  /// **'Upload your first image to start building your medical history'**
  String get historyS10;

  /// No description provided for @historyS11.
  ///
  /// In en, this message translates to:
  /// **'Patient Information'**
  String get historyS11;

  /// No description provided for @historyS12.
  ///
  /// In en, this message translates to:
  /// **'Email: '**
  String get historyS12;

  /// No description provided for @historyS13.
  ///
  /// In en, this message translates to:
  /// **'Age: '**
  String get historyS13;

  /// No description provided for @historyS14.
  ///
  /// In en, this message translates to:
  /// **' years'**
  String get historyS14;

  /// No description provided for @homeS1.
  ///
  /// In en, this message translates to:
  /// **'Select Image Source'**
  String get homeS1;

  /// No description provided for @homeS2.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get homeS2;

  /// No description provided for @homeS3.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get homeS3;

  /// No description provided for @homeS4.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get homeS4;

  /// No description provided for @homeS5.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get homeS5;

  /// No description provided for @homeS6.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get homeS6;

  /// No description provided for @homeS7.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get homeS7;

  /// No description provided for @homeS8.
  ///
  /// In en, this message translates to:
  /// **'Tongue Cancer Detection'**
  String get homeS8;

  /// No description provided for @homeS9.
  ///
  /// In en, this message translates to:
  /// **'Upload an image for AI-powered analysis of your Tongue health condition'**
  String get homeS9;

  /// No description provided for @homeS10.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get homeS10;

  /// No description provided for @homeS11.
  ///
  /// In en, this message translates to:
  /// **'Upload Image'**
  String get homeS11;

  /// No description provided for @homeS12.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get homeS12;

  /// No description provided for @homeS13.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get homeS13;

  /// No description provided for @homeS14.
  ///
  /// In en, this message translates to:
  /// **'See past results'**
  String get homeS14;

  /// No description provided for @homeS15.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeS15;

  /// No description provided for @homeS16.
  ///
  /// In en, this message translates to:
  /// **'view all notifications'**
  String get homeS16;

  /// No description provided for @homeS17.
  ///
  /// In en, this message translates to:
  /// **'Health Tip'**
  String get homeS17;

  /// No description provided for @homeS18.
  ///
  /// In en, this message translates to:
  /// **'Get new tip'**
  String get homeS18;

  /// No description provided for @homeS19.
  ///
  /// In en, this message translates to:
  /// **'Important Discriminator'**
  String get homeS19;

  /// No description provided for @homeS20.
  ///
  /// In en, this message translates to:
  /// **'This app provides AI-assisted analysis for educational purposes. Always consult with healthcare professionals for proper medical diagnosis and treatment.'**
  String get homeS20;

  /// No description provided for @homeS21.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get homeS21;

  /// No description provided for @homeSC1.
  ///
  /// In en, this message translates to:
  /// **'Select Image Source'**
  String get homeSC1;

  /// No description provided for @homeSC2.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get homeSC2;

  /// No description provided for @homeSC3.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get homeSC3;

  /// No description provided for @homeSC4.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get homeSC4;

  /// No description provided for @homeSC5.
  ///
  /// In en, this message translates to:
  /// **'Welcome back,'**
  String get homeSC5;

  /// No description provided for @homeSC6.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get homeSC6;

  /// No description provided for @homeSC7.
  ///
  /// In en, this message translates to:
  /// **'Scan Your Tongue Health'**
  String get homeSC7;

  /// No description provided for @homeSC8.
  ///
  /// In en, this message translates to:
  /// **'Take a photo to get instant analysis of your Tongue health condition'**
  String get homeSC8;

  /// No description provided for @homeSC9.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get homeSC9;

  /// No description provided for @homeSC10.
  ///
  /// In en, this message translates to:
  /// **'Start Scan'**
  String get homeSC10;

  /// No description provided for @homeSC11.
  ///
  /// In en, this message translates to:
  /// **'Your Health Overview'**
  String get homeSC11;

  /// No description provided for @homeSC12.
  ///
  /// In en, this message translates to:
  /// **'Total Scans'**
  String get homeSC12;

  /// No description provided for @homeSC13.
  ///
  /// In en, this message translates to:
  /// **'Health Score'**
  String get homeSC13;

  /// No description provided for @homeSC14.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get homeSC14;

  /// No description provided for @homeSC15.
  ///
  /// In en, this message translates to:
  /// **'Daily Tip'**
  String get homeSC15;

  /// No description provided for @homeSC16.
  ///
  /// In en, this message translates to:
  /// **'Brush your teeth for at least 2 minutes, twice a day. Use fluoride toothpaste and don\'t forget to clean your tongue!'**
  String get homeSC16;

  /// No description provided for @ls1.
  ///
  /// In en, this message translates to:
  /// **'Tongue GUARD'**
  String get ls1;

  /// No description provided for @ls2.
  ///
  /// In en, this message translates to:
  /// **'Tongue Cancer Detection'**
  String get ls2;

  /// No description provided for @ls3.
  ///
  /// In en, this message translates to:
  /// **'Hello, Sign in!'**
  String get ls3;

  /// No description provided for @ls4.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get ls4;

  /// No description provided for @ls5.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get ls5;

  /// No description provided for @ls6.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get ls6;

  /// No description provided for @ls7.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get ls7;

  /// No description provided for @ls8.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get ls8;

  /// No description provided for @ls9.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get ls9;

  /// No description provided for @ls10.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get ls10;

  /// No description provided for @ls11.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get ls11;

  /// No description provided for @ls12.
  ///
  /// In en, this message translates to:
  /// **'SIGN IN'**
  String get ls12;

  /// No description provided for @ls13.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have account?'**
  String get ls13;

  /// No description provided for @ls14.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get ls14;

  /// No description provided for @ls15.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get ls15;

  /// No description provided for @ls16.
  ///
  /// In en, this message translates to:
  /// **'Email not registered'**
  String get ls16;

  /// No description provided for @ls17.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get ls17;

  /// No description provided for @ls18.
  ///
  /// In en, this message translates to:
  /// **'Email not verified'**
  String get ls18;

  /// No description provided for @ls19.
  ///
  /// In en, this message translates to:
  /// **'Email not registered'**
  String get ls19;

  /// No description provided for @ls20.
  ///
  /// In en, this message translates to:
  /// **'Wrong Email or Password'**
  String get ls20;

  /// No description provided for @ls21.
  ///
  /// In en, this message translates to:
  /// **'Sign in successful'**
  String get ls21;

  /// No description provided for @mns1.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get mns1;

  /// No description provided for @mns2.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get mns2;

  /// No description provided for @mns3.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get mns3;

  /// No description provided for @ns1.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notifications'**
  String get ns1;

  /// No description provided for @ns2.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get ns2;

  /// No description provided for @ns3.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get ns3;

  /// No description provided for @otpvs1.
  ///
  /// In en, this message translates to:
  /// **'Email verified successfully!'**
  String get otpvs1;

  /// No description provided for @otpvs2.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP'**
  String get otpvs2;

  /// No description provided for @otpvs3.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get otpvs3;

  /// No description provided for @otpvs4.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Email'**
  String get otpvs4;

  /// No description provided for @otpvs5.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a verification code to'**
  String get otpvs5;

  /// No description provided for @otpvs6.
  ///
  /// In en, this message translates to:
  /// **'Enter Verification Code'**
  String get otpvs6;

  /// No description provided for @otpvs7.
  ///
  /// In en, this message translates to:
  /// **'OTP Code'**
  String get otpvs7;

  /// No description provided for @otpvs8.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit code'**
  String get otpvs8;

  /// No description provided for @otpvs9.
  ///
  /// In en, this message translates to:
  /// **'Please enter the OTP code'**
  String get otpvs9;

  /// No description provided for @otpvs10.
  ///
  /// In en, this message translates to:
  /// **'OTP code must be 6 digits'**
  String get otpvs10;

  /// No description provided for @otpvs11.
  ///
  /// In en, this message translates to:
  /// **'VERIFY'**
  String get otpvs11;

  /// No description provided for @otpvs12.
  ///
  /// In en, this message translates to:
  /// **'Resending...'**
  String get otpvs12;

  /// No description provided for @otpvs13.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get otpvs13;

  /// No description provided for @otpvs14.
  ///
  /// In en, this message translates to:
  /// **'OTP verification failed'**
  String get otpvs14;

  /// No description provided for @ps1.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get ps1;

  /// No description provided for @ps2.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account? This action cannot be undone.'**
  String get ps2;

  /// No description provided for @ps3.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get ps3;

  /// No description provided for @ps4.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get ps4;

  /// No description provided for @ps5.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get ps5;

  /// No description provided for @ps6.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get ps6;

  /// No description provided for @ps7.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get ps7;

  /// No description provided for @ps8.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ps8;

  /// No description provided for @ps9.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get ps9;

  /// No description provided for @ps10.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get ps10;

  /// No description provided for @ps11.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get ps11;

  /// No description provided for @ps12.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get ps12;

  /// No description provided for @ps13.
  ///
  /// In en, this message translates to:
  /// **'Account deleted successfully'**
  String get ps13;

  /// No description provided for @ps14.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete account'**
  String get ps14;

  /// No description provided for @rpotps1.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully!'**
  String get rpotps1;

  /// No description provided for @rpotps2.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get rpotps2;

  /// No description provided for @rpotps3.
  ///
  /// In en, this message translates to:
  /// **'Reset Your Password'**
  String get rpotps3;

  /// No description provided for @rpotps4.
  ///
  /// In en, this message translates to:
  /// **'Enter the OTP and your new password'**
  String get rpotps4;

  /// No description provided for @rpotps5.
  ///
  /// In en, this message translates to:
  /// **'Create New Password'**
  String get rpotps5;

  /// No description provided for @rpotps6.
  ///
  /// In en, this message translates to:
  /// **'OTP Code'**
  String get rpotps6;

  /// No description provided for @rpotps7.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit OTP'**
  String get rpotps7;

  /// No description provided for @rpotps8.
  ///
  /// In en, this message translates to:
  /// **'Please enter the OTP code'**
  String get rpotps8;

  /// No description provided for @rpotps9.
  ///
  /// In en, this message translates to:
  /// **'OTP code must be 6 digits'**
  String get rpotps9;

  /// No description provided for @rpotps10.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get rpotps10;

  /// No description provided for @rpotps11.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get rpotps11;

  /// No description provided for @rpotps12.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new password'**
  String get rpotps12;

  /// No description provided for @rpotps13.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get rpotps13;

  /// No description provided for @rpotps14.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get rpotps14;

  /// No description provided for @rpotps15.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get rpotps15;

  /// No description provided for @rpotps16.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get rpotps16;

  /// No description provided for @rpotps17.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get rpotps17;

  /// No description provided for @rpotps18.
  ///
  /// In en, this message translates to:
  /// **'RESET PASSWORD'**
  String get rpotps18;

  /// No description provided for @rpotps19.
  ///
  /// In en, this message translates to:
  /// **'Password has been reset successfully'**
  String get rpotps19;

  /// No description provided for @rpotps20.
  ///
  /// In en, this message translates to:
  /// **'OTP has expired'**
  String get rpotps20;

  /// No description provided for @rpotps21.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP'**
  String get rpotps21;

  /// No description provided for @rpotps22.
  ///
  /// In en, this message translates to:
  /// **'Password reset successful'**
  String get rpotps22;

  /// No description provided for @rpotps23.
  ///
  /// In en, this message translates to:
  /// **'Validation error occurred'**
  String get rpotps23;

  /// No description provided for @rpotps24.
  ///
  /// In en, this message translates to:
  /// **'Password reset failed'**
  String get rpotps24;

  /// No description provided for @rpotps25.
  ///
  /// In en, this message translates to:
  /// **'Value error, Password must be at least 6 characters long'**
  String get rpotps25;

  /// No description provided for @rpotps26.
  ///
  /// In en, this message translates to:
  /// **'Value error, Password must contain at least one letter'**
  String get rpotps26;

  /// No description provided for @rpotps27.
  ///
  /// In en, this message translates to:
  /// **'Value error, Password must contain at least one number'**
  String get rpotps27;

  /// No description provided for @rps1.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get rps1;

  /// No description provided for @rps2.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we\'ll send you instructions to reset your password.'**
  String get rps2;

  /// No description provided for @rps3.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get rps3;

  /// No description provided for @rps4.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email'**
  String get rps4;

  /// No description provided for @rps5.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get rps5;

  /// No description provided for @rps6.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get rps6;

  /// No description provided for @rps7.
  ///
  /// In en, this message translates to:
  /// **'SEND RESET LINK'**
  String get rps7;

  /// No description provided for @rps8.
  ///
  /// In en, this message translates to:
  /// **'Password reset instructions sent to your email'**
  String get rps8;

  /// No description provided for @rps9.
  ///
  /// In en, this message translates to:
  /// **'Password reset failed'**
  String get rps9;

  /// No description provided for @rps10.
  ///
  /// In en, this message translates to:
  /// **'Network error, please try again'**
  String get rps10;

  /// No description provided for @rps11.
  ///
  /// In en, this message translates to:
  /// **'An OTP has been sent to your email'**
  String get rps11;

  /// No description provided for @signups1.
  ///
  /// In en, this message translates to:
  /// **'SENTRY HEALTH'**
  String get signups1;

  /// No description provided for @signups2.
  ///
  /// In en, this message translates to:
  /// **'Create Your Account'**
  String get signups2;

  /// No description provided for @signups3.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get signups3;

  /// No description provided for @signups4.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get signups4;

  /// No description provided for @signups5.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get signups5;

  /// No description provided for @signups6.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get signups6;

  /// No description provided for @signups7.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get signups7;

  /// No description provided for @signups8.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get signups8;

  /// No description provided for @signups9.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get signups9;

  /// No description provided for @signups10.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get signups10;

  /// No description provided for @signups11.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get signups11;

  /// No description provided for @signups12.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get signups12;

  /// No description provided for @signups13.
  ///
  /// In en, this message translates to:
  /// **'Please enter your age'**
  String get signups13;

  /// No description provided for @signups14.
  ///
  /// In en, this message translates to:
  /// **'Age must be at least 6'**
  String get signups14;

  /// No description provided for @signups15.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get signups15;

  /// No description provided for @signups16.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get signups16;

  /// No description provided for @signups17.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get signups17;

  /// No description provided for @signups18.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get signups18;

  /// No description provided for @signups19.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get signups19;

  /// No description provided for @signups20.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get signups20;

  /// No description provided for @signups21.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get signups21;

  /// No description provided for @signups22.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get signups22;

  /// No description provided for @signups23.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get signups23;

  /// No description provided for @signups24.
  ///
  /// In en, this message translates to:
  /// **'SIGN UP'**
  String get signups24;

  /// No description provided for @signups25.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get signups25;

  /// No description provided for @signups26.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signups26;

  /// No description provided for @signups27.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully'**
  String get signups27;

  /// No description provided for @signups28.
  ///
  /// In en, this message translates to:
  /// **'Sign up failed'**
  String get signups28;

  /// No description provided for @signups29.
  ///
  /// In en, this message translates to:
  /// **'Email already registered and verified'**
  String get signups29;

  /// No description provided for @signups30.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get signups30;

  /// No description provided for @signups31.
  ///
  /// In en, this message translates to:
  /// **'Enter your first name'**
  String get signups31;

  /// No description provided for @signups32.
  ///
  /// In en, this message translates to:
  /// **'First name is required'**
  String get signups32;

  /// No description provided for @signups33.
  ///
  /// In en, this message translates to:
  /// **'First name must be at least 2 characters'**
  String get signups33;

  /// No description provided for @signups34.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get signups34;

  /// No description provided for @signups35.
  ///
  /// In en, this message translates to:
  /// **'Enter your last name'**
  String get signups35;

  /// No description provided for @signups36.
  ///
  /// In en, this message translates to:
  /// **'Last name is required'**
  String get signups36;

  /// No description provided for @signups37.
  ///
  /// In en, this message translates to:
  /// **'Last name must be at least 2 characters'**
  String get signups37;

  /// No description provided for @signups38.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get signups38;

  /// No description provided for @signups39.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get signups39;

  /// No description provided for @signups40.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the Terms & Conditions before signing up.'**
  String get signups40;

  /// No description provided for @tcs1.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get tcs1;

  /// No description provided for @tcs2.
  ///
  /// In en, this message translates to:
  /// **'1. Acceptance of Terms\nBy downloading or using this app, you agree to comply with these Terms & Conditions. If you do not agree, you must not use the app.\n\n2. Purpose of the App\nThis app provides AI-powered analysis of tongue images to detect potential signs of cancer. It is designed for educational and informational purposes only and is not a substitute for professional medical advice, diagnosis, or treatment.\n\n3. Medical Disclaimer\nThe app does not replace consultation with a licensed healthcare professional. Results provided by the AI are for informational purposes only and may be inaccurate or incomplete. You should always consult a doctor or qualified medical professional regarding any health concerns.\n\n4. User Responsibilities\nUsers must provide clear, accurate images for analysis. Users are responsible for their own decisions based on the app’s information. Do not rely solely on the app for medical diagnosis or treatment.\n\n5. Data and Privacy\nThe app may collect and process images and related data for analysis. All data will be handled in accordance with the app’s Privacy Policy. Users must not upload images of others without their consent.\n\n6. Limitations of Liability\nThe developers, AI providers, and affiliates are not liable for any harm, loss, or injury resulting from the use of the app. The app is provided “as is” without warranties of any kind.\n\n7. Intellectual Property\nAll content, AI models, and technology in the app are the property of the developers and are protected by intellectual property laws. Users may not copy, distribute, or use any part of the app for commercial purposes without permission.\n\n8. Updates and Modifications\nThe app may update or change its features, AI models, and Terms & Conditions at any time. Users are encouraged to review the Terms regularly.\n\n9. Governing Law\nThese Terms & Conditions are governed by the laws of the country in which the app is operated.'**
  String get tcs2;

  /// No description provided for @splashs1.
  ///
  /// In en, this message translates to:
  /// **'Tongue GUARD'**
  String get splashs1;

  /// No description provided for @splashs2.
  ///
  /// In en, this message translates to:
  /// **'Tongue Cancer Detection'**
  String get splashs2;

  /// No description provided for @predictionNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get predictionNormal;

  /// No description provided for @predictionSuspicious.
  ///
  /// In en, this message translates to:
  /// **'Suspicious'**
  String get predictionSuspicious;

  /// No description provided for @predictionNotTongue.
  ///
  /// In en, this message translates to:
  /// **'Not a tongue'**
  String get predictionNotTongue;

  /// No description provided for @daysAgoFormat.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String daysAgoFormat(Object count);

  /// No description provided for @hoursAgoFormat.
  ///
  /// In en, this message translates to:
  /// **'{count} hours ago'**
  String hoursAgoFormat(Object count);

  /// No description provided for @minutesAgoFormat.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes ago'**
  String minutesAgoFormat(Object count);

  /// No description provided for @dayAgo.
  ///
  /// In en, this message translates to:
  /// **'1 day ago'**
  String get dayAgo;

  /// No description provided for @hourAgo.
  ///
  /// In en, this message translates to:
  /// **'1 hour ago'**
  String get hourAgo;

  /// No description provided for @minuteAgo.
  ///
  /// In en, this message translates to:
  /// **'1 minute ago'**
  String get minuteAgo;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploaded;

  /// No description provided for @pred1.
  ///
  /// In en, this message translates to:
  /// **'This doesn\'t appear to be a tongue image. Please upload a clear photo of your tongue'**
  String get pred1;

  /// No description provided for @pred2.
  ///
  /// In en, this message translates to:
  /// **'Suspicious findings detected. Please consult a healthcare professional'**
  String get pred2;

  /// No description provided for @pred3.
  ///
  /// In en, this message translates to:
  /// **'No suspicious findings detected. Continue regular checkups'**
  String get pred3;

  /// No description provided for @pred4.
  ///
  /// In en, this message translates to:
  /// **'Image uploaded. Analysis is being processed'**
  String get pred4;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
