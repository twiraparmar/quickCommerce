// providers/address_provider.dart
import 'package:flutter/foundation.dart';

import '../hive_storage/address_storage.dart';
import '../models/address_model.dart';

class AddressProvider with ChangeNotifier {
  Address? _selectedAddress;
  final AddressService _addressService = AddressService();

  Address? get selectedAddress => _selectedAddress;

  Future<void> loadSavedAddress() async {
    if (!_addressService.isInitialized) {
      await _addressService.init();
    }

    final currentLocation = _addressService.getCurrentLocation();
    if (currentLocation != null) {
      _selectedAddress = currentLocation;
      notifyListeners();
    }
  }

  Future<void> setSelectedAddress(Address address) async {
    _selectedAddress = address;
    await _addressService.setCurrentLocation(address);
    notifyListeners();
  }

  Future<void> clearSelectedAddress() async {
    _selectedAddress = null;
    // Remove current address from storage
    if (_addressService.isInitialized) {
      await _addressService.setCurrentLocation(Address(
        title: '',
        address: '',
        type: '',
        isCurrentLocation: false,
      ));
    }
    notifyListeners();
  }
}