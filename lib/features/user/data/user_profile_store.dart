import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserAddress {
  const UserAddress({
    required this.id,
    required this.label,
    required this.address,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String address;
  final bool isDefault;

  UserAddress copyWith({
    String? id,
    String? label,
    String? address,
    bool? isDefault,
  }) {
    return UserAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      address: address ?? this.address,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'address': address,
      'isDefault': isDefault,
    };
  }

  factory UserAddress.fromJson(Map<String, dynamic> json) {
    return UserAddress(
      id: json['id'] as String,
      label: json['label'] as String,
      address: json['address'] as String,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}

class UserProfileStore extends ChangeNotifier {
  UserProfileStore._();

  static final UserProfileStore instance = UserProfileStore._();

  static const _storageKey = 'user_profile_store';

  int? _userId = 1;
  String _name = 'Alex Johnson';
  String _email = 'user@gmail.com';
  String _phone = '+91 98765 43210';
  String _emergencyContact = '+91 90000 11111';
  bool _pushNotifications = true;
  bool _emailUpdates = true;
  bool _darkTheme = true;
  bool _biometricLock = false;
  final List<String> _savedDevices = [
    'iPhone 14 Pro',
    'OnePlus 11',
  ];
  final List<UserAddress> _addresses = [
    const UserAddress(
      id: 'ADDR-1',
      label: 'Home',
      address: '22 Lake View Road, Chennai',
      isDefault: true,
    ),
    const UserAddress(
      id: 'ADDR-2',
      label: 'Office',
      address: '14 Anna Salai, Chennai',
    ),
  ];

  int? get userId => _userId;
  String get name => _name;
  String get email => _email;
  String get phone => _phone;
  String get emergencyContact => _emergencyContact;
  bool get pushNotifications => _pushNotifications;
  bool get emailUpdates => _emailUpdates;
  bool get darkTheme => _darkTheme;
  bool get biometricLock => _biometricLock;
  List<String> get savedDevices => List.unmodifiable(_savedDevices);
  List<UserAddress> get addresses => List.unmodifiable(_addresses);

  UserAddress? get defaultAddress {
    try {
      return _addresses.firstWhere((item) => item.isDefault);
    } catch (_) {
      return _addresses.isEmpty ? null : _addresses.first;
    }
  }

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null) return;

    final json = jsonDecode(raw) as Map<String, dynamic>;
    final rawUserId = json['userId'];
    _userId = rawUserId is int
        ? rawUserId
        : int.tryParse('${rawUserId ?? ''}') ?? _userId;
    _name = json['name'] as String? ?? _name;
    _email = json['email'] as String? ?? _email;
    _phone = json['phone'] as String? ?? _phone;
    _emergencyContact =
        json['emergencyContact'] as String? ?? _emergencyContact;
    _pushNotifications =
        json['pushNotifications'] as bool? ?? _pushNotifications;
    _emailUpdates = json['emailUpdates'] as bool? ?? _emailUpdates;
    _darkTheme = json['darkTheme'] as bool? ?? _darkTheme;
    _biometricLock = json['biometricLock'] as bool? ?? _biometricLock;

    final savedAddresses = json['addresses'] as List<dynamic>?;
    final savedDevices = json['savedDevices'] as List<dynamic>?;

    if (savedAddresses != null) {
      _addresses
        ..clear()
        ..addAll(
          savedAddresses.map(
            (item) => UserAddress.fromJson(item as Map<String, dynamic>),
          ),
        );
    }

    if (savedDevices != null) {
      _savedDevices
        ..clear()
        ..addAll(savedDevices.cast<String>());
    }

    notifyListeners();
  }

  Future<void> setLoggedInUser({
    required int? userId,
    required String name,
    required String email,
    required String phone,
  }) async {
    _userId = userId;
    _name = name;
    _email = email;
    _phone = phone;
    notifyListeners();
    await _save();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String emergencyContact,
  }) async {
    _name = name;
    _email = email;
    _phone = phone;
    _emergencyContact = emergencyContact;
    notifyListeners();
    await _save();
  }

  Future<void> addSavedDevice(String deviceName) async {
    final value = deviceName.trim();
    if (value.isEmpty) return;
    _savedDevices.add(value);
    notifyListeners();
    await _save();
  }

  Future<void> removeSavedDevice(String deviceName) async {
    _savedDevices.remove(deviceName);
    notifyListeners();
    await _save();
  }

  Future<void> addOrUpdateAddress({
    String? id,
    required String label,
    required String address,
    bool isDefault = false,
  }) async {
    final addressId = id ?? 'ADDR-${DateTime.now().millisecondsSinceEpoch}';
    final index = _addresses.indexWhere((item) => item.id == addressId);

    if (isDefault) {
      for (var i = 0; i < _addresses.length; i++) {
        _addresses[i] = _addresses[i].copyWith(isDefault: false);
      }
    }

    final entry = UserAddress(
      id: addressId,
      label: label,
      address: address,
      isDefault: isDefault,
    );

    if (index == -1) {
      _addresses.add(entry);
    } else {
      _addresses[index] = entry;
    }

    if (!_addresses.any((item) => item.isDefault) && _addresses.isNotEmpty) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }

    notifyListeners();
    await _save();
  }

  Future<void> removeAddress(String id) async {
    _addresses.removeWhere((item) => item.id == id);
    if (!_addresses.any((item) => item.isDefault) && _addresses.isNotEmpty) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
    notifyListeners();
    await _save();
  }

  Future<void> setDefaultAddress(String id) async {
    for (var i = 0; i < _addresses.length; i++) {
      _addresses[i] =
          _addresses[i].copyWith(isDefault: _addresses[i].id == id);
    }
    notifyListeners();
    await _save();
  }

  Future<void> updateSettings({
    bool? pushNotifications,
    bool? emailUpdates,
    bool? darkTheme,
    bool? biometricLock,
  }) async {
    _pushNotifications = pushNotifications ?? _pushNotifications;
    _emailUpdates = emailUpdates ?? _emailUpdates;
    _darkTheme = darkTheme ?? _darkTheme;
    _biometricLock = biometricLock ?? _biometricLock;
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode({
        'name': _name,
        'userId': _userId,
        'email': _email,
        'phone': _phone,
        'emergencyContact': _emergencyContact,
        'pushNotifications': _pushNotifications,
        'emailUpdates': _emailUpdates,
        'darkTheme': _darkTheme,
        'biometricLock': _biometricLock,
        'savedDevices': _savedDevices,
        'addresses': _addresses.map((item) => item.toJson()).toList(),
      }),
    );
  }
}
