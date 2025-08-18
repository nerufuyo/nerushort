import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/config/environment_config.dart';
import 'presentation/pages/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Environment Configuration
  await EnvironmentConfig.initialize();
  
  // Initialize EasyLocalization
  await EasyLocalization.ensureInitialized();
  
  // Initialize Supabase with environment variables
  await Supabase.initialize(
    url: EnvironmentConfig.supabaseUrl,
    anonKey: EnvironmentConfig.supabaseAnonKey,
  );
  
  // Validate configuration in debug mode
  if (EnvironmentConfig.debugMode) {
    debugPrint('NeruShort Configuration: ${EnvironmentConfig.getConfigSummary()}');
    
    if (!EnvironmentConfig.validateConfiguration()) {
      debugPrint('WARNING: Some required environment variables are missing!');
    }
  }
  
  runApp(
    ProviderScope(
      child: EasyLocalization(
        supportedLocales: const [
          Locale('en'),
          Locale('id'),
        ],
        path: 'assets/localization',
        fallbackLocale: const Locale('en'),
        child: const NeruShortApp(),
      ),
    ),
  );
}

class NeruShortApp extends ConsumerWidget {
  const NeruShortApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: EnvironmentConfig.appName,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(AppConstants.primaryColor),
        ),
        useMaterial3: true,
      ),
      home: const LoginPage(),
      debugShowCheckedModeBanner: !EnvironmentConfig.isProduction,
    );
  }
}
