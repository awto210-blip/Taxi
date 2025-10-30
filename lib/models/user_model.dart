import 'package:cloud_firestore/cloud_firestore.dart';


enum UserRole { passenger, driver, admin }

enum VerificationStatus { pending, verified, rejected }

class UserModel {
  final String id;
  final String phoneNumber;
  final String? name;
  final String? email;
  final UserRole role;
  final String? photoUrl;
  final VerificationStatus verificationStatus;
  final double rating;
  final int totalRides;
  final int totalEarnings; // в копейках для водителей
  final DateTime createdAt;
  final DateTime? lastActiveAt;
  
  // Безопасность
  final bool isBiometricEnabled;
  final bool isTwoFactorEnabled;
  
  // Реферальная система
  final String? referralCode;
  final String? referredBy;
  final int referralEarnings;
  
  // Экология
  final int carbonFootprintSaved; // грамм CO2
  final bool isEcoDriver; // электромобиль

  UserModel({
    required this.id,
    required this.phoneNumber,
    this.name,
    this.email,
    required this.role,
    this.photoUrl,
    this.verificationStatus = VerificationStatus.pending,
    this.rating = 5.0,
    this.totalRides = 0,
    this.totalEarnings = 0,
    required this.createdAt,
    this.lastActiveAt,
    this.isBiometricEnabled = false,
    this.isTwoFactorEnabled = false,
    this.referralCode,
    this.referredBy,
    this.referralEarnings = 0,
    this.carbonFootprintSaved = 0,
    this.isEcoDriver = false,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      phoneNumber: data['phone_number'] ?? '',
      name: data['name'],
      email: data['email'],
      role: UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.${data['role']}',
        orElse: () => UserRole.passenger,
      ),
      photoUrl: data['photo_url'],
      verificationStatus: VerificationStatus.values.firstWhere(
        (e) => e.toString() == 'VerificationStatus.${data['verification_status']}',
        orElse: () => VerificationStatus.pending,
      ),
      rating: (data['rating'] ?? 5.0).toDouble(),
      totalRides: data['total_rides'] ?? 0,
      totalEarnings: data['total_earnings'] ?? 0,
      createdAt: (data['created_at'] as Timestamp).toDate(),
      lastActiveAt: data['last_active_at'] != null
          ? (data['last_active_at'] as Timestamp).toDate()
          : null,
      isBiometricEnabled: data['is_biometric_enabled'] ?? false,
      isTwoFactorEnabled: data['is_two_factor_enabled'] ?? false,
      referralCode: data['referral_code'],
      referredBy: data['referred_by'],
      referralEarnings: data['referral_earnings'] ?? 0,
      carbonFootprintSaved: data['carbon_footprint_saved'] ?? 0,
      isEcoDriver: data['is_eco_driver'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'phone_number': phoneNumber,
      'name': name,
      'email': email,
      'role': role.toString().split('.').last,
      'photo_url': photoUrl,
      'verification_status': verificationStatus.toString().split('.').last,
      'rating': rating,
      'total_rides': totalRides,
      'total_earnings': totalEarnings,
      'created_at': Timestamp.fromDate(createdAt),
      'last_active_at': lastActiveAt != null ? Timestamp.fromDate(lastActiveAt!) : null,
      'is_biometric_enabled': isBiometricEnabled,
      'is_two_factor_enabled': isTwoFactorEnabled,
      'referral_code': referralCode,
      'referred_by': referredBy,
      'referral_earnings': referralEarnings,
      'carbon_footprint_saved': carbonFootprintSaved,
      'is_eco_driver': isEcoDriver,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? photoUrl,
    VerificationStatus? verificationStatus,
    double? rating,
    int? totalRides,
    int? totalEarnings,
    DateTime? lastActiveAt,
    bool? isBiometricEnabled,
    bool? isTwoFactorEnabled,
    int? referralEarnings,
    int? carbonFootprintSaved,
    bool? isEcoDriver,
  }) {
    return UserModel(
      id: id,
      phoneNumber: phoneNumber,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role,
      photoUrl: photoUrl ?? this.photoUrl,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      rating: rating ?? this.rating,
      totalRides: totalRides ?? this.totalRides,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      createdAt: createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      isTwoFactorEnabled: isTwoFactorEnabled ?? this.isTwoFactorEnabled,
      referralCode: referralCode,
      referredBy: referredBy,
      referralEarnings: referralEarnings ?? this.referralEarnings,
      carbonFootprintSaved: carbonFootprintSaved ?? this.carbonFootprintSaved,
      isEcoDriver: isEcoDriver ?? this.isEcoDriver,
    );
  }
}
