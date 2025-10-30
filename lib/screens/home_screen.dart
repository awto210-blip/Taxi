import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../utils/app_theme.dart';
import '../services/fare_calculator_service.dart';

class HomeScreen extends StatefulWidget {
  final bool isDriver;
  
  const HomeScreen({super.key, this.isDriver = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Position? _currentPosition;

  String _pickupAddress = 'Ваше местоположение';
  String _dropoffAddress = 'Куда едем?';
  
  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }
  
  Future<void> _getCurrentLocation() async {

    
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        
        setState(() {
          _currentPosition = position;
          _pickupAddress = 'Вавож, Удмуртия'; // Заглушка, позже добавим геокодирование
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка определения местоположения: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isDriver ? 'Водитель' : 'Пассажир'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_rounded),
            onPressed: () {
              _showProfileMenu(context);
            },
          ),
        ],
      ),
      body: widget.isDriver ? _buildDriverView() : _buildPassengerView(),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }
  
  Widget _buildPassengerView() {
    return Stack(
      children: [
        // Заглушка карты
        Container(
          color: AppColors.darkSurface,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.map_rounded,
                  size: 100,
                  color: AppColors.textSecondary.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Карта загружается...',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (_currentPosition != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Lat: ${_currentPosition!.latitude.toStringAsFixed(4)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    'Lon: ${_currentPosition!.longitude.toStringAsFixed(4)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
        
        // Панель заказа
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _buildOrderPanel(),
        ),
      ],
    );
  }
  
  Widget _buildDriverView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.successGreen.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 60,
                color: AppColors.successGreen,
              ),
            ),
            
            const SizedBox(height: 32),
            
            Text(
              'Вы онлайн!',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            Text(
              'Ожидание заказов...',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            
            const SizedBox(height: 48),
            
            // Статистика
            _buildDriverStats(),
            
            const SizedBox(height: 32),
            
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  // Переключить статус онлайн/оффлайн
                });
              },
              icon: const Icon(Icons.power_settings_new_rounded),
              label: const Text('Завершить смену'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorRed,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDriverStats() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatCard('Поездок', '12', Icons.local_taxi_rounded),
        _buildStatCard('Заработано', '2,450₽', Icons.attach_money_rounded),
        _buildStatCard('Рейтинг', '4.9', Icons.star_rounded),
      ],
    );
  }
  
  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryRed, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildOrderPanel() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Точка А
          _buildAddressField(
            icon: Icons.my_location_rounded,
            label: _pickupAddress,
            color: AppColors.successGreen,
            onTap: () {
              _showAddressSearch(context, isPickup: true);
            },
          ),
          
          const SizedBox(height: 16),
          
          // Точка Б
          _buildAddressField(
            icon: Icons.location_on_rounded,
            label: _dropoffAddress,
            color: AppColors.primaryRed,
            onTap: () {
              _showAddressSearch(context, isPickup: false);
            },
          ),
          
          const SizedBox(height: 24),
          
          // Кнопка заказа
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _dropoffAddress == 'Куда едем?' ? null : _orderRide,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              child: const Text(
                'Заказать такси',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAddressField({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.darkBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          ],
        ),
      ),
    );
  }
  
  void _showAddressSearch(BuildContext context, {required bool isPickup}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isPickup ? 'Откуда' : 'Куда',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Введите адрес',
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
                onSubmitted: (value) {
                  setState(() {
                    if (isPickup) {
                      _pickupAddress = value;
                    } else {
                      _dropoffAddress = value;
                    }
                  });
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 16),
              // Заглушка предложений адресов
              ListTile(
                leading: const Icon(Icons.location_on_rounded),
                title: const Text('Вавож, ул. Советская, 1'),
                onTap: () {
                  setState(() {
                    if (isPickup) {
                      _pickupAddress = 'Вавож, ул. Советская, 1';
                    } else {
                      _dropoffAddress = 'Вавож, ул. Советская, 1';
                    }
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _orderRide() {
    // Пример расчета стоимости
    double distance = 5.0; // км
    int duration = FareCalculatorService.estimateDuration(distance);
    Map<String, int> fare = FareCalculatorService.calculateFare(
      distanceKm: distance,
      durationMin: duration,
    );
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение заказа'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Откуда: $_pickupAddress'),
            const SizedBox(height: 8),
            Text('Куда: $_dropoffAddress'),
            const SizedBox(height: 16),
            Text('Расстояние: ${distance.toStringAsFixed(1)} км'),
            Text('Время в пути: ~$duration мин'),
            const SizedBox(height: 16),
            Text(
              'Стоимость: ${FareCalculatorService.formatMoney(fare['total_fare']!)}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryRed,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🚕 Ищем водителя...'),
                  backgroundColor: AppColors.successGreen,
                ),
              );
            },
            child: const Text('Заказать'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildBottomNavBar() {
    if (widget.isDriver) {
      return BottomNavigationBar(
        backgroundColor: AppColors.darkCard,
        selectedItemColor: AppColors.primaryRed,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Главная',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'История',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Баланс',
          ),
        ],
      );
    } else {
      return BottomNavigationBar(
        backgroundColor: AppColors.darkCard,
        selectedItemColor: AppColors.primaryRed,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Главная',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'История',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_rounded),
            label: 'Настройки',
          ),
        ],
      );
    }
  }
  
  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primaryRed,
              child: Icon(Icons.person_rounded, size: 40, color: AppColors.primaryWhite),
            ),
            const SizedBox(height: 16),
            const Text(
              'Пользователь',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '+7 (xxx) xxx-xx-xx',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.person_rounded),
              title: const Text('Профиль'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.card_giftcard_rounded),
              title: const Text('Реферальная программа'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.security_rounded),
              title: const Text('Безопасность'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Выйти'),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
