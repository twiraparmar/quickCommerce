// screens/add_address_page.dart
import 'package:flutter/material.dart';
import 'package:blinkit_clone/data/models/address_model.dart';

import 'package:uuid/uuid.dart';

import '../../../../data/hive_storage/address_storage.dart';

class AddAddressPage extends StatefulWidget {
  @override
  _AddAddressPageState createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _formKey = GlobalKey<FormState>();
  final AddressService _addressService = AddressService();
  final Uuid _uuid = Uuid();

  // Form controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();

  AddressType _selectedAddressType = AddressType.home;
  bool _isDefaultAddress = false;
  bool _isLoading = false;

  // Address type options
  final List<Map<String, dynamic>> _addressTypes = [
    {
      'type': AddressType.home,
      'icon': Icons.home,
      'label': 'Home',
      'color': Colors.blue,
    },
    {
      'type': AddressType.work,
      'icon': Icons.work,
      'label': 'Work',
      'color': Colors.green,
    },
    {
      'type': AddressType.other,
      'icon': Icons.location_on,
      'label': 'Other',
      'color': Colors.orange,
    },
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newAddress = Address(
        id: _uuid.v4(),
        title: _titleController.text,
        address: _addressController.text,

        isCurrentLocation: _isDefaultAddress, type: _selectedAddressType.toString(),
      );

      await _addressService.init();
      await _addressService.addAddress(newAddress);

      if (_isDefaultAddress) {
        await _addressService.setCurrentLocation(newAddress);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Address saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop(true); // Return success
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving address: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Address'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Address Type Selection
              Text(
                'Address Type',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 12),
              _buildAddressTypeSelector(),
              SizedBox(height: 24),

              // Title Field
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Address Title*',
                  hintText: 'e.g., Home, Office, etc.',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an address title';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Address Field
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Complete Address*',
                  hintText: 'House no., Building, Street, Area',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your address';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              //
              // // City Field
              // TextFormField(
              //   controller: _cityController,
              //   decoration: InputDecoration(
              //     labelText: 'City*',
              //     hintText: 'Enter your city',
              //     border: OutlineInputBorder(),
              //     prefixIcon: Icon(Icons.location_city),
              //   ),
              //   validator: (value) {
              //     if (value == null || value.isEmpty) {
              //       return 'Please enter your city';
              //     }
              //     return null;
              //   },
              // ),
              // SizedBox(height: 16),
              //
              // // State Field
              // TextFormField(
              //   controller: _stateController,
              //   decoration: InputDecoration(
              //     labelText: 'State*',
              //     hintText: 'Enter your state',
              //     border: OutlineInputBorder(),
              //     prefixIcon: Icon(Icons.map),
              //   ),
              //   validator: (value) {
              //     if (value == null || value.isEmpty) {
              //       return 'Please enter your state';
              //     }
              //     return null;
              //   },
              // ),
              // SizedBox(height: 16),
              //
              // // Pincode Field
              // TextFormField(
              //   controller: _pincodeController,
              //   decoration: InputDecoration(
              //     labelText: 'Pincode*',
              //     hintText: 'Enter pincode',
              //     border: OutlineInputBorder(),
              //     prefixIcon: Icon(Icons.local_post_office),
              //   ),
              //   keyboardType: TextInputType.number,
              //   validator: (value) {
              //     if (value == null || value.isEmpty) {
              //       return 'Please enter pincode';
              //     }
              //     if (value.length != 6) {
              //       return 'Pincode must be 6 digits';
              //     }
              //     return null;
              //   },
              // ),
              // SizedBox(height: 16),
              //
              // // Landmark Field (Optional)
              // TextFormField(
              //   controller: _landmarkController,
              //   decoration: InputDecoration(
              //     labelText: 'Landmark (Optional)',
              //     hintText: 'Nearby landmark',
              //     border: OutlineInputBorder(),
              //     prefixIcon: Icon(Icons.place),
              //   ),
              // ),
              // SizedBox(height: 24),

              // Set as Default Address
              Row(
                children: [
                  Checkbox(
                    value: _isDefaultAddress,
                    onChanged: (value) {
                      setState(() {
                        _isDefaultAddress = value ?? false;
                      });
                    },
                  ),
                  Text('Set as default address'),
                  SizedBox(width: 8),
                  Icon(Icons.star, color: Colors.amber, size: 16),
                ],
              ),
              SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveAddress,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Save Address',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddressTypeSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: _addressTypes.map((typeData) {
        final isSelected = _selectedAddressType == typeData['type'];
        final icon = typeData['icon'] as IconData;
        final label = typeData['label'] as String;
        final color = typeData['color'] as Color;

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedAddressType = typeData['type'] as AddressType;
            });
          },
          child: Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.1) : Colors.grey[100],
              border: Border.all(
                color: isSelected ? color : Colors.transparent,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: isSelected ? color : Colors.grey,
                  size: 28,
                ),
                SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? color : Colors.grey,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}