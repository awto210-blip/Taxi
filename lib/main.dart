import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/splash_screen.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Настройка системных UI
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  
  // Блокировка ориентации (только портретный режим)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Инициализация Hive для локального хранения
  await Hive.initFlutter();
  
  // Firebase будет инициализирован позже (требуется конфигурация)
  // await Firebase.initializeApp();
  
  runApp(const UDTaxiApp());
}

class UDTaxiApp extends StatelessWidget {
  const UDTaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Провайдеры будут добавлены позже
      ],
      child: MaterialApp(
        title: 'УДТакси - Свои всегда ближе!',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark, // По умолчанию темная тема
        home: const SplashScreen(),
      ),
    );
  }
}
