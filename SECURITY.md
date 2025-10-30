# 🔒 Документация по Безопасности УДТакси

## Обзор Безопасности

УДТакси использует многоуровневую систему безопасности для защиты данных пользователей, финансовых транзакций и обеспечения безопасности поездок.

## 1. Аутентификация и Авторизация

### 1.1 Firebase Authentication
- ✅ Авторизация по номеру телефона + SMS-код
- ✅ Автоматическое обнаружение повторных попыток входа
- ✅ Rate limiting для защиты от брут-форса
- ✅ Session management с автоматическим продлением токенов

### 1.2 Биометрическая Аутентификация
- ✅ Face ID / Touch ID / Fingerprint
- ✅ Локальное хранение биометрических данных (не передаются на сервер)
- ✅ Fallback на PIN-код при недоступности биометрии

### 1.3 Двухфакторная Аутентификация (2FA)
- ✅ Опциональная 2FA через SMS
- ✅ Генерация одноразовых кодов
- ✅ Временное окно действия кода: 5 минут

```dart
// Пример реализации биометрической аутентификации
import 'package:local_auth/local_auth.dart';

class BiometricAuth {
  final LocalAuthentication _localAuth = LocalAuthentication();
  
  Future<bool> authenticate() async {
    try {
      bool canCheckBiometrics = await _localAuth.canCheckBiometrics;
      if (!canCheckBiometrics) return false;
      
      return await _localAuth.authenticate(
        localizedReason: 'Войдите в УДТакси',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}
```

## 2. Защита Данных

### 2.1 Шифрование в Покое (Encryption at Rest)
- ✅ **Flutter Secure Storage** для хранения токенов и ключей
- ✅ **Hive** с AES-256 шифрованием для локальных данных
- ✅ Keychain (iOS) и Keystore (Android) для критичных данных

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  final _storage = const FlutterSecureStorage();
  
  Future<void> saveToken(String token) async {
    await _storage.write(
      key: 'auth_token',
      value: token,
      aOptions: const AndroidOptions(
        encryptedSharedPreferences: true,
      ),
    );
  }
}
```

### 2.2 Шифрование в Передаче (Encryption in Transit)
- ✅ HTTPS/TLS 1.3 для всех API запросов
- ✅ Certificate Pinning для защиты от MITM атак
- ✅ End-to-End шифрование для чувствительных данных

```dart
import 'package:http/http.dart' as http;
import 'dart:io';

class SecureHttpClient {
  late SecurityContext securityContext;
  
  SecureHttpClient() {
    securityContext = SecurityContext(withTrustedRoots: false);
    securityContext.setTrustedCertificatesBytes(
      // Ваш сертификат сервера
      certificateBytes,
    );
  }
  
  Future<http.Response> secureGet(String url) async {
    final client = HttpClient(context: securityContext);
    // ... запрос
  }
}
```

### 2.3 Защита Персональных Данных (GDPR/PDPA)
- ✅ Минимизация сбора данных
- ✅ Анонимизация аналитики
- ✅ Право на удаление всех данных
- ✅ Экспорт данных по запросу

## 3. Безопасность Поездок

### 3.1 SOS Функционал

```dart
class EmergencyService {
  Future<void> activateSOS(BuildContext context) async {
    // 1. Получить текущие координаты
    Position position = await Geolocator.getCurrentPosition();
    
    // 2. Отправить координаты на сервер экстренных служб
    await _sendEmergencyAlert(position);
    
    // 3. Отправить SMS близким контактам
    await _notifyEmergencyContacts(position);
    
    // 4. Начать запись аудио (если разрешено)
    await _startAudioRecording();
    
    // 5. Отметить поездку как экстренную
    await _markRideAsEmergency();
  }
  
  Future<void> _sendEmergencyAlert(Position position) async {
    // Отправка на emergency API endpoint
    await http.post(
      Uri.parse('https://api.udtaxi.ru/emergency'),
      body: {
        'ride_id': currentRideId,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }
}
```

### 3.2 Мониторинг Маршрута
- ✅ Real-time отслеживание местоположения
- ✅ Автоматическое оповещение при отклонении от маршрута (>500м)
- ✅ Уведомление близких о начале/завершении поездки

### 3.3 Запись Аудио Поездки
- ✅ Опциональная запись с согласия обеих сторон
- ✅ Автоматическое удаление через 7 дней
- ✅ Хранение на защищенных серверах
- ✅ Доступ только по запросу правоохранительных органов

## 4. Финансовая Безопасность

### 4.1 Обработка Платежей
- ✅ **PCI DSS** соответствие (через ЮKassa)
- ✅ Токенизация карт (никогда не храним полные данные карт)
- ✅ 3D Secure для подтверждения платежей
- ✅ Мониторинг подозрительных транзакций

### 4.2 Защита от Мошенничества
- ✅ Лимиты на вывод средств
- ✅ Верификация водителей через госуслуги
- ✅ Система рейтингов и отзывов
- ✅ Блокировка подозрительных аккаунтов

```dart
class FraudDetection {
  Future<bool> validateTransaction(Transaction transaction) async {
    // 1. Проверка лимитов
    if (transaction.amount > _dailyLimit) {
      return await _requestManualReview(transaction);
    }
    
    // 2. Проверка истории транзакций
    if (await _detectUnusualPattern(transaction)) {
      return await _requireAdditionalVerification(transaction);
    }
    
    // 3. Проверка IP и геолокации
    if (await _detectSuspiciousLocation(transaction)) {
      return await _blockTransaction(transaction);
    }
    
    return true;
  }
}
```

## 5. Защита от Атак

### 5.1 Rate Limiting
```dart
class RateLimiter {
  final Map<String, List<DateTime>> _requestHistory = {};
  final int maxRequestsPerMinute = 60;
  
  bool isAllowed(String userId) {
    final now = DateTime.now();
    final userHistory = _requestHistory[userId] ?? [];
    
    // Удаляем старые запросы (> 1 минуты)
    userHistory.removeWhere(
      (time) => now.difference(time).inMinutes >= 1
    );
    
    if (userHistory.length >= maxRequestsPerMinute) {
      return false;
    }
    
    userHistory.add(now);
    _requestHistory[userId] = userHistory;
    return true;
  }
}
```

### 5.2 Input Validation
```dart
class InputValidator {
  static String? validatePhoneNumber(String? phone) {
    if (phone == null || phone.isEmpty) {
      return 'Введите номер телефона';
    }
    
    // Защита от SQL инъекций и XSS
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    
    if (!RegExp(r'^\+?[1-9]\d{10,14}$').hasMatch(cleanPhone)) {
      return 'Неверный формат номера';
    }
    
    return null;
  }
  
  static String sanitizeInput(String input) {
    // Удаление потенциально опасных символов
    return input
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .replaceAll('/', '&#x2F;');
  }
}
```

### 5.3 CSRF Protection
```dart
class CSRFProtection {
  String generateToken() {
    final random = Random.secure();
    final values = List<int>.generate(32, (i) => random.nextInt(256));
    return base64Url.encode(values);
  }
  
  bool validateToken(String token, String storedToken) {
    return token == storedToken;
  }
}
```

## 6. Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Пользователи могут читать только свои данные
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Поездки доступны пассажиру и водителю
    match /rides/{rideId} {
      allow read: if request.auth != null && (
        resource.data.passenger_id == request.auth.uid ||
        resource.data.driver_id == request.auth.uid
      );
      
      allow create: if request.auth != null;
      
      allow update: if request.auth != null && (
        resource.data.passenger_id == request.auth.uid ||
        resource.data.driver_id == request.auth.uid
      );
    }
    
    // Админка доступна только админам
    match /admin/{document=**} {
      allow read, write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

## 7. Код-ревью и Аудит

### 7.1 Автоматические Проверки
- ✅ GitHub Dependabot для обновлений безопасности
- ✅ SAST (Static Application Security Testing)
- ✅ DAST (Dynamic Application Security Testing)
- ✅ Dependency scanning

### 7.2 Регулярные Аудиты
- ✅ Ежемесячный код-ревью критичных компонентов
- ✅ Ежеквартальный пентест
- ✅ Ежегодный внешний аудит безопасности

## 8. Incident Response (Реагирование на Инциденты)

### 8.1 План Действий при Утечке Данных
1. Немедленное оповещение команды безопасности
2. Изоляция скомпрометированных систем
3. Анализ масштаба утечки
4. Уведомление пользователей (в течение 72 часов)
5. Исправление уязвимости
6. Постмортем и улучшение процессов

### 8.2 Контакты Безопасности
- **Email:** security@udtaxi.ru
- **Bug Bounty:** hackerone.com/udtaxi (планируется)
- **Срок ответа:** 24 часа

## 9. Compliance (Соответствие Стандартам)

- ✅ **GDPR** - Общий регламент по защите данных (ЕС)
- ✅ **152-ФЗ** - О персональных данных (РФ)
- ✅ **PCI DSS** - Стандарт безопасности данных платежных карт
- ✅ **ISO 27001** - Управление информационной безопасностью (планируется)

## 10. Рекомендации для Пользователей

### Для Пассажиров:
- 📱 Включите биометрическую аутентификацию
- 🔐 Используйте сильный PIN-код
- 👥 Добавьте экстренные контакты
- 🚨 Знайте, где находится SOS-кнопка
- 📍 Делитесь местоположением с близкими во время поездки

### Для Водителей:
- ✅ Пройдите полную верификацию
- 📝 Регулярно обновляйте документы
- 🎥 Установите видеорегистратор
- 📞 Держите телефон заряженным
- 🚫 Не передавайте аккаунт третьим лицам

## Заключение

Безопасность - наш приоритет №1. Мы постоянно совершенствуем наши системы защиты и приветствуем обратную связь от сообщества.

**Нашли уязвимость?** Пожалуйста, сообщите нам: security@udtaxi.ru

---

*Последнее обновление: 2024*
*Версия документа: 1.0*
