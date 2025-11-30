import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'const/app_theme.dart';
import 'providers/chat_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/audio_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const KrishnAIApp());
}

class KrishnAIApp extends StatelessWidget {
  const KrishnAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider()..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => ChatProvider()..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => AudioProvider()..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..init(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Krishna AI',
            debugShowCheckedModeBanner: false,

            // Apply custom theme based on provider
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,

            // Set system UI overlay style
            builder: (context, child) {
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: themeProvider.isDarkMode
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark,
                child: child ?? const SizedBox.shrink(),
              );
            },

            // Start with splash screen
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
