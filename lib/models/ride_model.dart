import 'package:cloud_firestore/cloud_firestore.dart';

enum RideStatus {
  searching, // поиск водителя
  accepted, // водитель принял
  arrived, // водитель приехал
  inProgress, // поездка началась
  completed, // завершена
  cancelled, // отменена
}

enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded,
}

class LocationPoint {
  final double latitude;
  final double longitude;
  final String address;

  LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  factory LocationPoint.fromMap(Map<String, dynamic> map) {
    return LocationPoint(
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      address: map['address'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
    };
  }
}

class RideModel {
  final String id;
  final String passengerId;
  final String? driverId;
  final LocationPoint pickupLocation;
  final LocationPoint dropoffLocation;
  final RideStatus status;
  final PaymentStatus paymentStatus;
  
  // Финансы (в копейках)
  final int baseFare;
  final int distanceFare;
  final int timeFare;
  final int totalFare;
  final int commission; // комиссия агрегатора
  final int driverEarnings; // заработок водителя
  
  // Детали поездки
  final double distanceKm;
  final int estimatedDurationMin;
  final int? actualDurationMin;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  
  // Оценки
  final int? passengerRating;
  final int? driverRating;
  final String? passengerComment;
  final String? driverComment;
  
  // Безопасность
  final bool isEmergency; // SOS активирован
  final bool isAudioRecorded; // запись аудио включена
  final List<LocationPoint>? routePoints; // трек маршрута
  
  // Экология
  final int carbonFootprintSaved; // если эко-авто

  RideModel({
    required this.id,
    required this.passengerId,
    this.driverId,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.status,
    this.paymentStatus = PaymentStatus.pending,
    required this.baseFare,
    required this.distanceFare,
    required this.timeFare,
    required this.totalFare,
    required this.commission,
    required this.driverEarnings,
    required this.distanceKm,
    required this.estimatedDurationMin,
    this.actualDurationMin,
    required this.createdAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    this.passengerRating,
    this.driverRating,
    this.passengerComment,
    this.driverComment,
    this.isEmergency = false,
    this.isAudioRecorded = false,
    this.routePoints,
    this.carbonFootprintSaved = 0,
  });

  factory RideModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return RideModel(
      id: doc.id,
      passengerId: data['passenger_id'] ?? '',
      driverId: data['driver_id'],
      pickupLocation: LocationPoint.fromMap(data['pickup_location'] ?? {}),
      dropoffLocation: LocationPoint.fromMap(data['dropoff_location'] ?? {}),
      status: RideStatus.values.firstWhere(
        (e) => e.toString() == 'RideStatus.${data['status']}',
        orElse: () => RideStatus.searching,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.toString() == 'PaymentStatus.${data['payment_status']}',
        orElse: () => PaymentStatus.pending,
      ),
      baseFare: data['base_fare'] ?? 0,
      distanceFare: data['distance_fare'] ?? 0,
      timeFare: data['time_fare'] ?? 0,
      totalFare: data['total_fare'] ?? 0,
      commission: data['commission'] ?? 0,
      driverEarnings: data['driver_earnings'] ?? 0,
      distanceKm: (data['distance_km'] ?? 0.0).toDouble(),
      estimatedDurationMin: data['estimated_duration_min'] ?? 0,
      actualDurationMin: data['actual_duration_min'],
      createdAt: (data['created_at'] as Timestamp).toDate(),
      acceptedAt: data['accepted_at'] != null
          ? (data['accepted_at'] as Timestamp).toDate()
          : null,
      startedAt: data['started_at'] != null
          ? (data['started_at'] as Timestamp).toDate()
          : null,
      completedAt: data['completed_at'] != null
          ? (data['completed_at'] as Timestamp).toDate()
          : null,
      passengerRating: data['passenger_rating'],
      driverRating: data['driver_rating'],
      passengerComment: data['passenger_comment'],
      driverComment: data['driver_comment'],
      isEmergency: data['is_emergency'] ?? false,
      isAudioRecorded: data['is_audio_recorded'] ?? false,
      routePoints: data['route_points'] != null
          ? (data['route_points'] as List)
              .map((p) => LocationPoint.fromMap(p))
              .toList()
          : null,
      carbonFootprintSaved: data['carbon_footprint_saved'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'passenger_id': passengerId,
      'driver_id': driverId,
      'pickup_location': pickupLocation.toMap(),
      'dropoff_location': dropoffLocation.toMap(),
      'status': status.toString().split('.').last,
      'payment_status': paymentStatus.toString().split('.').last,
      'base_fare': baseFare,
      'distance_fare': distanceFare,
      'time_fare': timeFare,
      'total_fare': totalFare,
      'commission': commission,
      'driver_earnings': driverEarnings,
      'distance_km': distanceKm,
      'estimated_duration_min': estimatedDurationMin,
      'actual_duration_min': actualDurationMin,
      'created_at': Timestamp.fromDate(createdAt),
      'accepted_at': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
      'started_at': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'completed_at': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'passenger_rating': passengerRating,
      'driver_rating': driverRating,
      'passenger_comment': passengerComment,
      'driver_comment': driverComment,
      'is_emergency': isEmergency,
      'is_audio_recorded': isAudioRecorded,
      'route_points': routePoints?.map((p) => p.toMap()).toList(),
      'carbon_footprint_saved': carbonFootprintSaved,
    };
  }

  RideModel copyWith({
    String? driverId,
    RideStatus? status,
    PaymentStatus? paymentStatus,
    DateTime? acceptedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    int? actualDurationMin,
    int? passengerRating,
    int? driverRating,
    String? passengerComment,
    String? driverComment,
    bool? isEmergency,
    bool? isAudioRecorded,
    List<LocationPoint>? routePoints,
  }) {
    return RideModel(
      id: id,
      passengerId: passengerId,
      driverId: driverId ?? this.driverId,
      pickupLocation: pickupLocation,
      dropoffLocation: dropoffLocation,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      baseFare: baseFare,
      distanceFare: distanceFare,
      timeFare: timeFare,
      totalFare: totalFare,
      commission: commission,
      driverEarnings: driverEarnings,
      distanceKm: distanceKm,
      estimatedDurationMin: estimatedDurationMin,
      actualDurationMin: actualDurationMin ?? this.actualDurationMin,
      createdAt: createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      passengerRating: passengerRating ?? this.passengerRating,
      driverRating: driverRating ?? this.driverRating,
      passengerComment: passengerComment ?? this.passengerComment,
      driverComment: driverComment ?? this.driverComment,
      isEmergency: isEmergency ?? this.isEmergency,
      isAudioRecorded: isAudioRecorded ?? this.isAudioRecorded,
      routePoints: routePoints ?? this.routePoints,
      carbonFootprintSaved: carbonFootprintSaved,
    );
  }
}
