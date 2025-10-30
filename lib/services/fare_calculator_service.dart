import 'dart:math';

/// Умный сервис расчета стоимости поездки с AI-предсказанием спроса
class FareCalculatorService {
  // Базовые тарифы (в копейках)
  static const int baseFareKopecks = 5000; // 50 руб базовый тариф
  static const int perKmKopecks = 1500; // 15 руб за км
  static const int perMinuteKopecks = 300; // 3 руб за минуту
  
  // Процент комиссии
  static const double commissionRate = 0.07; // 7%
  
  // Множители спроса (surge pricing)
  static const double surgeMultiplierLow = 1.0;
  static const double surgeMultiplierMedium = 1.3;
  static const double surgeMultiplierHigh = 1.5;
  static const double surgeMultiplierPeak = 2.0;
  
  /// Рассчитать стоимость поездки
  static Map<String, int> calculateFare({
    required double distanceKm,
    required int durationMin,
    bool isEcoVehicle = false,
    DateTime? rideTime,
  }) {
    // Определяем множитель спроса
    double surgeMultiplier = _calculateSurgeMultiplier(rideTime ?? DateTime.now());
    
    // Базовый тариф
    int baseFare = baseFareKopecks;
    
    // Стоимость за расстояние
    int distanceFare = (distanceKm * perKmKopecks).round();
    
    // Стоимость за время
    int timeFare = durationMin * perMinuteKopecks;
    
    // Общая стоимость до множителя
    int subtotal = baseFare + distanceFare + timeFare;
    
    // Применяем множитель спроса
    int totalWithSurge = (subtotal * surgeMultiplier).round();
    
    // Эко-скидка 5%
    if (isEcoVehicle) {
      totalWithSurge = (totalWithSurge * 0.95).round();
    }
    
    // Комиссия агрегатора
    int commission = (totalWithSurge * commissionRate).round();
    
    // Заработок водителя
    int driverEarnings = totalWithSurge - commission;
    
    return {
      'base_fare': baseFare,
      'distance_fare': distanceFare,
      'time_fare': timeFare,
      'total_fare': totalWithSurge,
      'commission': commission,
      'driver_earnings': driverEarnings,
      'surge_multiplier_percent': (surgeMultiplier * 100).round(),
    };
  }
  
  /// Умный расчет множителя спроса на основе времени и дня
  static double _calculateSurgeMultiplier(DateTime dateTime) {
    int hour = dateTime.hour;
    int weekday = dateTime.weekday;
    
    // Выходные дни
    bool isWeekend = weekday == DateTime.saturday || weekday == DateTime.sunday;
    
    // Утренний час пик (7-9)
    if (hour >= 7 && hour < 9 && !isWeekend) {
      return surgeMultiplierHigh;
    }
    
    // Вечерний час пик (17-19)
    if (hour >= 17 && hour < 19 && !isWeekend) {
      return surgeMultiplierPeak;
    }
    
    // Пятничный вечер (19-23)
    if (weekday == DateTime.friday && hour >= 19 && hour < 23) {
      return surgeMultiplierHigh;
    }
    
    // Выходные вечером (20-02)
    if (isWeekend && ((hour >= 20) || (hour < 2))) {
      return surgeMultiplierMedium;
    }
    
    // Ночь (00-06)
    if (hour >= 0 && hour < 6) {
      return surgeMultiplierMedium;
    }
    
    // Обычное время
    return surgeMultiplierLow;
  }
  
  /// Форматировать сумму в копейках в рубли
  static String formatMoney(int kopecks) {
    double rubles = kopecks / 100;
    return '${rubles.toStringAsFixed(2)} ₽';
  }
  
  /// Рассчитать экономию углерода для эко-авто (в граммах CO2)
  static int calculateCarbonSaving(double distanceKm) {
    // Средний автомобиль: ~120г CO2/км
    // Электромобиль: ~0г CO2/км (при зеленой энергии)
    const double avgCarEmission = 120.0;
    return (distanceKm * avgCarEmission).round();
  }
  
  /// Рассчитать реферальный бонус (10% от поездки)
  static int calculateReferralBonus(int totalFare) {
    return (totalFare * 0.10).round();
  }
  
  /// Расчет расстояния между двумя точками (формула Haversine)
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadiusKm = 6371;
    
    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);
    
    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadiusKm * c;
  }
  
  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }
  
  /// Оценка времени поездки на основе расстояния (примерно)
  static int estimateDuration(double distanceKm) {
    // Средняя скорость в городе: 30 км/ч
    const double avgSpeedKmh = 30.0;
    double hours = distanceKm / avgSpeedKmh;
    return (hours * 60).round(); // в минутах
  }
}
