// services/address_service.dart
import 'package:blinkit_clone/data/models/address_model.dart';
import 'package:hive/hive.dart';

class AddressService {
  static const String _boxName = 'user_addresses';
  static const String _currentAddressKey = 'current_address';
  late Box<Address> _addressBox;
  bool _isInitialized = false;

  Future<void> init() async {
    if (!_isInitialized) {
      _addressBox = await Hive.openBox<Address>(_boxName);
      _isInitialized = true;
    }
  }

  Future<void> addAddress(Address address) async {
    await init();
    await _addressBox.put(address.id, address);
  }

  Future<void> deleteAddress(String id) async {
    await init();
    await _addressBox.delete(id);
  }

  List<Address> getAllAddresses() {
    if (!_isInitialized) return [];
    return _addressBox.values.toList();
  }

  // Get current location address
  Address? getCurrentLocation() {
    if (!_isInitialized) return null;

    // First try to get from dedicated key
    final currentAddress = _addressBox.get(_currentAddressKey);
    if (currentAddress != null) return currentAddress;

    // Fallback: find address with isCurrentLocation flag
    try {
      return _addressBox.values.firstWhere(
            (address) => address.isCurrentLocation,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> updateAddress(Address address) async {
    await init();
    await _addressBox.put(address.id, address);
  }

  // Set current location address - store with dedicated key
  Future<void> setCurrentLocation(Address address) async {
    await init();

    // Remove current location flag from all addresses
    final allAddresses = _addressBox.values.toList();
    for (var addr in allAddresses) {
      if (addr.isCurrentLocation && addr.id != address.id) {
        final updatedAddr = addr.copyWith(isCurrentLocation: false);
        await updateAddress(updatedAddr);
      }
    }

    // Set the new address as current location with both flag and dedicated key
    final currentLocationAddress = address.copyWith(
      isCurrentLocation: true,
    );

    // Save to both its own ID and the dedicated current address key
    await updateAddress(currentLocationAddress);
    await _addressBox.put(_currentAddressKey, currentLocationAddress);
  }

  bool get isInitialized => _isInitialized;
}