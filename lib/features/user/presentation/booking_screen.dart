import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_notification_store.dart';
import 'package:service/features/user/data/user_profile_store.dart';
import 'package:service/features/user/presentation/booking_admin_chat_screen.dart';
import 'package:service/features/user/presentation/booking_success_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    this.initialDevice,
    this.initialIssue,
    this.initialDescription,
  });

  final String? initialDevice;
  final String? initialIssue;
  final String? initialDescription;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String _device = 'Apple';
  String _deviceSeries = 'iPhone';
  String _issue = 'Screen Damage';
  String _serviceMode = 'Pickup';
  String _slot = 'Tomorrow, 10 AM';
  String _severity = 'Standard';
  String? _selectedAddressId;
  final ImagePicker _imagePicker = ImagePicker();
  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
  late final TextEditingController _seriesController;
  late final TextEditingController _issueController;
  late final TextEditingController _mobileModelController;
  late final TextEditingController _descriptionController;
  List<String> _selectedImagePaths = [];
  bool _isSubmitting = false;

  static const Map<String, Map<String, List<String>>> _deviceCatalog = {
    'Apple': {
      'iPhone': ['iPhone 11', 'iPhone 12', 'iPhone 13', 'iPhone 14', 'iPhone 15', 'iPhone 16', 'iPhone SE'],
      'iPhone Pro': ['iPhone 12 Pro', 'iPhone 13 Pro', 'iPhone 14 Pro', 'iPhone 15 Pro', 'iPhone 16 Pro'],
      'iPhone Pro Max': ['iPhone 12 Pro Max', 'iPhone 13 Pro Max', 'iPhone 14 Pro Max', 'iPhone 15 Pro Max'],
    },
    'Samsung': {
      'Galaxy S': ['Galaxy S21', 'Galaxy S22', 'Galaxy S23', 'Galaxy S24'],
      'Galaxy A': ['Galaxy A24', 'Galaxy A34', 'Galaxy A54', 'Galaxy A55'],
      'Galaxy Z': ['Galaxy Z Flip 5', 'Galaxy Z Fold 5', 'Galaxy Z Flip 6', 'Galaxy Z Fold 6'],
    },
    'OnePlus': {
      'Number': ['OnePlus 10', 'OnePlus 11', 'OnePlus 12', 'OnePlus 13'],
      'Nord': ['Nord CE 3', 'Nord CE 4', 'Nord 3', 'Nord 4'],
    },
    'Xiaomi': {
      'Redmi': ['Redmi 12', 'Redmi 13', 'Redmi Note 12', 'Redmi Note 13'],
      'Mi': ['Xiaomi 12', 'Xiaomi 13', 'Xiaomi 14'],
      'Poco': ['Poco X5', 'Poco X6', 'Poco F5', 'Poco F6'],
    },
    'Oppo': {
      'Reno': ['Reno 10', 'Reno 11', 'Reno 12'],
      'A Series': ['Oppo A58', 'Oppo A78', 'Oppo A79'],
    },
    'Vivo': {
      'V Series': ['V27', 'V29', 'V30', 'V40'],
      'Y Series': ['Y28', 'Y36', 'Y58', 'Y200'],
    },
    'Motorola': {
      'G Series': ['Moto G54', 'Moto G64', 'Moto G84', 'Moto G85'],
      'Edge': ['Edge 40', 'Edge 50 Fusion', 'Edge 50 Pro'],
    },
    'Google': {
      'Pixel': ['Pixel 7', 'Pixel 8', 'Pixel 8 Pro', 'Pixel 9'],
    },
    'Nothing': {
      'Phone': ['Nothing Phone (1)', 'Nothing Phone (2)', 'Nothing Phone (2a)'],
    },
    'Realme': {
      'Number': ['Realme 11', 'Realme 12', 'Realme 13'],
      'Narzo': ['Narzo 60', 'Narzo 70', 'Narzo N65'],
    },
  };
  static const List<String> _severityLevels = ['Standard', 'Priority', 'Critical'];
  static const Map<String, List<String>> _deviceIssueSuggestions = {
    'iphone': ['Screen Damage', 'Battery Drain', 'Face ID / Fingerprint', 'Charging Port'],
    'samsung': ['Display Lines', 'Battery Drain', 'Camera Issue', 'Water Damage'],
    'oneplus': ['Battery Drain', 'Software Crash', 'Charging Port', 'Touch Issue'],
    'xiaomi': ['Software Crash', 'Speaker Problem', 'Battery Drain', 'Camera Issue'],
  };
  static const List<String> _allIssueCategories = [
    'Screen Damage',
    'Touch Issue',
    'Display Lines',
    'Black Screen',
    'Back Glass Damage',
    'Battery Drain',
    'Battery Swelling',
    'Charging Port',
    'Fast Charging Failure',
    'Power Button',
    'Volume Button',
    'Camera Issue',
    'Front Camera Blur',
    'Flash Not Working',
    'Speaker Problem',
    'Mic Problem',
    'Earpiece Issue',
    'Vibration Motor',
    'Network Issue',
    'Wi-Fi Problem',
    'Bluetooth Problem',
    'SIM Not Detected',
    'Software Crash',
    'Boot Loop',
    'App Freeze',
    'Update Failure',
    'Storage Issue',
    'Overheating',
    'Water Damage',
    'Face ID / Fingerprint',
    'Motherboard Issue',
    'Signal Drop',
    'Sensor Problem',
    'Speaker Distortion',
    'No Power',
    'Other',
  ];

  Future<void> _pickCustomSlot() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF76F4FF),
              surface: Color(0xFF17122F),
            ),
          ),
          child: child!,
        );
      },
    );
    if (!mounted || pickedDate == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF76F4FF),
              surface: Color(0xFF17122F),
            ),
          ),
          child: child!,
        );
      },
    );
    if (!mounted || pickedTime == null) return;

    setState(() {
      _slot = '${_monthName(pickedDate.month)} ${pickedDate.day}, ${_formatTime(pickedTime)}';
    });
  }

  @override
  void initState() {
    super.initState();
    _device = _inferBrand(widget.initialDevice);
    _deviceSeries = _inferSeries(_device, widget.initialDevice);
    _issue = widget.initialIssue ?? 'Screen Damage';
    _nameController = TextEditingController(text: UserProfileStore.instance.name);
    _brandController = TextEditingController(text: _device);
    _seriesController = TextEditingController(text: _deviceSeries);
    _issueController = TextEditingController(text: _issue);
    _mobileModelController = TextEditingController(text: widget.initialDevice ?? '');
    _descriptionController = TextEditingController(
      text: widget.initialDescription ?? 'My screen is cracked and touch response is inconsistent.',
    );
    _selectedAddressId = UserProfileStore.instance.defaultAddress?.id;
    _applySmartDefaults();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _seriesController.dispose();
    _issueController.dispose();
    _mobileModelController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _confirmBooking() async {
    if (_isSubmitting) {
      return;
    }

    final selectedAddress = _selectedAddress;
    final defaultAddress = selectedAddress?.address ?? 'Service address not set';
    final brand = _brandController.text.trim().isEmpty ? 'Unknown Brand' : _brandController.text.trim();
    final series = _seriesController.text.trim();
    final issue = _issueController.text.trim().isEmpty ? 'General Issue' : _issueController.text.trim();
    final deviceName = series.isEmpty ? brand : '$brand $series';
    final bookingAddress = _serviceMode == 'Walk-in' ? 'Service Center Walk-in' : defaultAddress;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final booking = await UserBookingStore.instance.createBooking(
        device: deviceName,
        mobileModel: _mobileModelController.text.trim(),
        issue: issue,
        serviceMode: _serviceMode,
        slot: _slot,
        description: _descriptionController.text.trim(),
        address: bookingAddress,
      );

      if (!mounted) {
        return;
      }

      await UserNotificationStore.instance.addNotification(
        title: 'Estimate Pending',
        message: '${booking.id} was submitted and is waiting for admin review.',
        category: 'Booking',
        targetType: 'booking',
        targetId: booking.id,
      );
      if (!mounted) {
        return;
      }

      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => BookingSuccessScreen(booking: booking),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking failed: $error'),
          backgroundColor: const Color(0xFFB3261E),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  List<String> get _issueSuggestions {
    final normalized = '${_brandController.text} ${_seriesController.text} ${_mobileModelController.text}'.toLowerCase();
    for (final entry in _deviceIssueSuggestions.entries) {
      if (normalized.contains(entry.key)) {
        return [
          ...entry.value,
          ..._allIssueCategories.where((issue) => !entry.value.contains(issue)),
        ];
      }
    }

    return _allIssueCategories;
  }

  UserAddress? get _selectedAddress {
    if (_selectedAddressId == null) {
      return UserProfileStore.instance.defaultAddress;
    }
    try {
      return UserProfileStore.instance.addresses.firstWhere((item) => item.id == _selectedAddressId);
    } catch (_) {
      return UserProfileStore.instance.defaultAddress;
    }
  }

  String get _estimatedDuration {
    return switch (_severity) {
      'Critical' => 'Same day fast-lane repair',
      'Priority' => '6 to 8 hours estimated turnaround',
      _ => '12 to 24 hours estimated turnaround',
    };
  }

  String get _recommendedMode {
    if (_severity == 'Critical') {
      return 'Recommended: Pickup for fastest technician dispatch.';
    }
    if (_device.toLowerCase().contains('iphone')) {
      return 'Recommended: Pickup so premium parts can be pre-assigned before collection.';
    }
    return 'Recommended: Choose the mode that fits your schedule best.';
  }

  void _applySmartDefaults() {
    final suggestions = _issueSuggestions;
    if (!suggestions.contains(_issue)) {
      _issue = suggestions.first;
      _issueController.text = _issue;
    }
    if ('${_brandController.text} ${_seriesController.text}'.toLowerCase().contains('apple') &&
        _severity == 'Standard') {
      _severity = 'Priority';
    }
  }

  void _selectDevice(String value, {bool fromSavedDevice = false}) {
    final brand = _inferBrand(value);
    final series = _inferSeries(brand, value);
    setState(() {
      _device = brand;
      _deviceSeries = series;
      _brandController.text = brand;
      _seriesController.text = series;
      _mobileModelController.text = value;
      _applySmartDefaults();
      if (fromSavedDevice) {
        _descriptionController.text =
            'Service request for saved device $value with ${_issueController.text.trim()} issue.';
      }
    });
  }

  Future<void> _pickImagesFromGallery() async {
    final images = await _imagePicker.pickMultiImage(imageQuality: 80);
    if (!mounted || images.isEmpty) return;
    setState(() {
      _selectedImagePaths = [
        ..._selectedImagePaths,
        ...images.map((item) => item.path),
      ];
    });
  }

  Future<void> _openAddressManager() async {
    final labelController = TextEditingController();
    final addressController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF17122F),
              title: const Text(
                'Manage Addresses',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
              content: SizedBox(
                width: 360,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...UserProfileStore.instance.addresses.map(
                        (address) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white.withValues(alpha: 0.04),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        address.label,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        address.address,
                                        style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.3),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    await UserProfileStore.instance.removeAddress(address.id);
                                    if (_selectedAddressId == address.id) {
                                      _selectedAddressId = UserProfileStore.instance.defaultAddress?.id;
                                    }
                                    setDialogState(() {});
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF9DBA)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: labelController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Address Label',
                          labelStyle: TextStyle(color: Colors.white70),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: addressController,
                        maxLines: 3,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Address',
                          labelStyle: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Close'),
                ),
                FilledButton(
                  onPressed: () async {
                    await UserProfileStore.instance.addOrUpdateAddress(
                      label: labelController.text.trim().isEmpty ? 'New Address' : labelController.text.trim(),
                      address: addressController.text.trim(),
                      isDefault: UserProfileStore.instance.addresses.isEmpty,
                    );
                    _selectedAddressId = UserProfileStore.instance.defaultAddress?.id;
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                    if (mounted) {
                      setState(() {});
                    }
                  },
                  child: const Text('Add Address'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _BookingBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Book Service',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose your device, issue, and preferred pickup slot.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.76), fontSize: 14),
                  ),
                  const SizedBox(height: 22),
                  if (UserProfileStore.instance.savedDevices.isNotEmpty) ...[
                    _BookingSection(
                      title: 'Saved Devices',
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: UserProfileStore.instance.savedDevices.map((device) {
                          final isSelected = device == _device;
                          return InkWell(
                            onTap: () {
                              _selectDevice(device, fromSavedDevice: true);
                            },
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                color: isSelected
                                    ? const Color(0xFFFF85C0).withValues(alpha: 0.16)
                                    : Colors.white.withValues(alpha: 0.06),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFFF85C0)
                                      : const Color(0xFF4AA1FF).withValues(alpha: 0.25),
                                ),
                              ),
                              child: Text(
                                device,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _BookingSection(
                    title: 'Customer Details',
                    child: Column(
                      children: [
                        _BookingInputField(
                          label: 'Customer Name',
                          controller: _nameController,
                          hint: 'Enter customer name',
                        ),
                        const SizedBox(height: 12),
                        _BookingInputField(
                          label: 'Mobile Model',
                          controller: _mobileModelController,
                          hint: 'Example: iPhone 14 Pro Max / SM-S918B',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BookingSection(
                    title: 'Device Type',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BookingInputField(
                          label: 'Brand',
                          controller: _brandController,
                          hint: 'Type device brand',
                          onChanged: (value) {
                            setState(() {
                              _device = value.trim().isEmpty ? 'Apple' : value.trim();
                            });
                          },
                        ),
                        const SizedBox(height: 14),
                        _BookingInputField(
                          label: 'Series',
                          controller: _seriesController,
                          hint: 'Type device series',
                          onChanged: (value) {
                            setState(() {
                              _deviceSeries = value.trim().isEmpty ? 'iPhone' : value.trim();
                            });
                          },
                        ),
                        const SizedBox(height: 14),
                        _BookingInputField(
                          label: 'Exact Model',
                          controller: _mobileModelController,
                          hint: 'Type exact model',
                          onChanged: (_) => setState(() {}),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BookingSection(
                    title: 'Issue Category',
                    child: _BookingInputField(
                      label: 'Issue',
                      controller: _issueController,
                      hint: 'Type issue category',
                      onChanged: (value) {
                        setState(() {
                          _issue = value.trim().isEmpty ? 'General Issue' : value.trim();
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BookingSection(
                    title: 'Repair Priority',
                    child: _ChoiceWrap(
                      labels: _severityLevels,
                      selected: _severity,
                      onSelected: (value) => setState(() => _severity = value),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BookingSection(
                    title: 'Service Mode',
                    child: _ChoiceWrap(
                      labels: const ['Pickup', 'Walk-in', 'Delivery Return'],
                      selected: _serviceMode,
                      onSelected: (value) => setState(() => _serviceMode = value),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BookingSection(
                    title: 'Preferred Time',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ChoiceWrap(
                          labels: const ['Today, 4 PM', 'Tomorrow, 10 AM', 'Tomorrow, 2 PM'],
                          selected: _slot,
                          onSelected: (value) => setState(() => _slot = value),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _pickCustomSlot,
                          icon: const Icon(Icons.calendar_month_rounded),
                          label: const Text('Pick Custom Slot'),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Selected slot: $_slot',
                          style: const TextStyle(color: Color(0xFFD5DAFF)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BookingSection(
                    title: 'Problem Description',
                    child: TextField(
                      controller: _descriptionController,
                      maxLines: 4,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Describe the issue with your device...',
                        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.04),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BookingSection(
                    title: 'Device Photos',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: Colors.white.withValues(alpha: 0.04),
                            border: Border.all(color: const Color(0xFFB14EFF).withValues(alpha: 0.22)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: const Color(0xFFFF8CF3).withValues(alpha: 0.14),
                                ),
                                child: const Icon(Icons.photo_camera_back_rounded, color: Color(0xFFFF8CF3)),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Add front, back, or damaged-area photos from the gallery so the admin can review before pickup.',
                                  style: TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _pickImagesFromGallery,
                          icon: const Icon(Icons.add_photo_alternate_rounded),
                          label: const Text('Choose From Gallery'),
                        ),
                        if (_selectedImagePaths.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: _selectedImagePaths.map((path) {
                              return Container(
                                width: 110,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: Colors.white.withValues(alpha: 0.06),
                                ),
                                child: Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(
                                        File(path),
                                        height: 64,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          height: 64,
                                          color: Colors.white10,
                                          alignment: Alignment.center,
                                          child: const Icon(Icons.broken_image_outlined, color: Colors.white54),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _fileName(path),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Color(0xFFD5DAFF), fontSize: 12),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BookingSection(
                    title: 'Pickup Address',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: UserProfileStore.instance.addresses.map((address) {
                            final isSelected = address.id == _selectedAddressId;
                            return ChoiceChip(
                              label: Text(address.label),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() {
                                  _selectedAddressId = address.id;
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _selectedAddress?.address ?? 'No address selected',
                          style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _openAddressManager,
                                icon: const Icon(Icons.add_location_alt_rounded),
                                label: const Text('Add / Delete Address'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BookingSection(
                    title: 'Message Admin',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Chat with admin before confirming if you need help with parts, pickup timing, or issue clarification.',
                          style: TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => BookingAdminChatScreen(
                                  device: _device,
                                  issue: _issue,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.chat_bubble_rounded),
                          label: const Text('Open Booking Chat'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BookingSection(
                    title: 'Smart Service Guide',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InsightRow(
                          icon: Icons.tips_and_updates_rounded,
                          title: 'Recommended Mode',
                          value: _recommendedMode,
                        ),
                        const SizedBox(height: 12),
                        _InsightRow(
                          icon: Icons.schedule_send_rounded,
                          title: 'Estimated Turnaround',
                          value: _estimatedDuration,
                        ),
                        const SizedBox(height: 12),
                        _InsightRow(
                          icon: Icons.device_hub_rounded,
                          title: 'Suggested Repair',
                          value:
                              '${_brandController.text.trim().isEmpty ? 'This device' : _brandController.text.trim()} devices commonly report ${_issueSuggestions.take(2).join(' and ')} issues.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Estimate',
                          style: TextStyle(color: Color(0xFFD5DAFF), fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Admin Review Required',
                          style: TextStyle(
                            color: Color(0xFF76F4FF),
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'The admin will review your issue, photos, and selected service mode before sending the final estimate.',
                          style: TextStyle(color: Color(0xFFD5DAFF), height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(colors: [Color(0xFF2697FF), Color(0xFFB92DFF)]),
                      ),
                      child: FilledButton(
                        onPressed: _isSubmitting ? null : _confirmBooking,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                        ),
                        child: Text(
                          _isSubmitting ? 'Submitting...' : 'Confirm Booking',
                          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _monthName(int month) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return months[month - 1];
}

String _formatTime(TimeOfDay time) {
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final suffix = time.period == DayPeriod.am ? 'AM' : 'PM';
  if (time.minute == 0) {
    return '$hour $suffix';
  }
  return '$hour:$minute $suffix';
}

String _fileName(String path) {
  final normalized = path.replaceAll('\\', '/');
  return normalized.split('/').last;
}

String _inferBrand(String? value) {
  final normalized = (value ?? '').toLowerCase();
  for (final brand in _BookingScreenState._deviceCatalog.keys) {
    if (brand == 'Apple' && normalized.contains('iphone')) {
      return brand;
    }
    if (normalized.contains(brand.toLowerCase())) {
      return brand;
    }
  }
  return 'Apple';
}

String _inferSeries(String brand, String? value) {
  final normalized = (value ?? '').toLowerCase();
  final seriesMap = _BookingScreenState._deviceCatalog[brand]!;
  for (final series in seriesMap.keys) {
    if (normalized.contains(series.toLowerCase())) {
      return series;
    }
    for (final model in seriesMap[series]!) {
      if (normalized.contains(model.toLowerCase())) {
        return series;
      }
    }
  }
  return seriesMap.keys.first;
}

class _BookingInputField extends StatelessWidget {
  const _BookingInputField({
    required this.label,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.04),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: const Color(0xFF76F4FF).withValues(alpha: 0.14),
          ),
          child: Icon(icon, color: const Color(0xFF76F4FF), size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BookingSection extends StatelessWidget {
  const _BookingSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: const Color(0xFF6B5DFF).withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ChoiceWrap extends StatelessWidget {
  const _ChoiceWrap({
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: labels.map((label) {
        final isSelected = label == selected;
        return InkWell(
          onTap: () => onSelected(label),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: isSelected
                  ? const Color(0xFF76F4FF).withValues(alpha: 0.18)
                  : Colors.white.withValues(alpha: 0.06),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF76F4FF)
                    : const Color(0xFF4AA1FF).withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _BookingBackground extends StatelessWidget {
  const _BookingBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.85, -0.95),
          radius: 1.45,
          colors: [Color(0xFF1C0E3D), Color(0xFF09061A)],
        ),
      ),
    );
  }
}
