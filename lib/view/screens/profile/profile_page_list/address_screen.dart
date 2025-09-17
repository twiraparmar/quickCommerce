// screens/address_list_page.dart
import 'package:flutter/material.dart';
import 'package:blinkit_clone/data/models/address_model.dart';

import 'package:provider/provider.dart';
import 'package:blinkit_clone/data/providers/address_provider.dart';

import '../../../../data/hive_storage/address_storage.dart';
import 'add_address_page.dart';

class AddressListPage extends StatefulWidget {
  @override
  _AddressListPageState createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  final AddressService _addressService = AddressService();
  List<Address> _addresses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    try {
      await _addressService.init();
      setState(() {
        _addresses = _addressService.getAllAddresses();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading addresses: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _setAsDefault(Address address) async {
    try {
      await _addressService.setCurrentLocation(address);

      // Update the provider if it exists
      final addressProvider = Provider.of<AddressProvider>(context, listen: false);
      addressProvider.setSelectedAddress(address);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${address.title} set as default address')),
      );

      _loadAddresses(); // Reload to update UI
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error setting default address: $e')),
      );
    }
  }

  Future<void> _deleteAddress(Address address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Address'),
        content: Text('Are you sure you want to delete ${address.title}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _addressService.deleteAddress(address.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Address deleted successfully')),
        );
        _loadAddresses(); // Reload the list
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting address: $e')),
        );
      }
    }
  }

  void _editAddress(Address address) {
    // Navigate to edit address page
    // You'll need to create an EditAddressPage
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAddressPage(address: address),
      ),
    ).then((_) => _loadAddresses());
  }

  void _addNewAddress() {
    // Navigate to add address page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddAddressPage(),
      ),
    ).then((_) => _loadAddresses());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Addresses'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: _addNewAddress,
            tooltip: 'Add new address',
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _addresses.isEmpty
          ? _buildEmptyState()
          : _buildAddressList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_on_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No addresses saved',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Add your first address to get started',
            style: TextStyle(color: Colors.grey),
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: _addNewAddress,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: Text('Add Address'),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressList() {
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _addresses.length,
      itemBuilder: (context, index) {
        final address = _addresses[index];
        final isDefault = address.isCurrentLocation;

        return Card(
          margin: EdgeInsets.only(bottom: 12),
          elevation: 2,
          child: ListTile(
            contentPadding: EdgeInsets.all(16),
            leading: Icon(
              address.type == AddressType.home
                  ? Icons.home
                  : address.type == AddressType.work
                  ? Icons.work
                  : Icons.location_on,
              color: isDefault ? Colors.green : Colors.grey,
              size: 28,
            ),
            title: Row(
              children: [
                Text(
                  address.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (isDefault) ...[
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'DEFAULT',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  address.address,
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 4),
                // Text(
                //   '${address.city}, ${address.state} - ${address.pincode}',
                //   style: TextStyle(fontSize: 12, color: Colors.grey),
                // ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              icon: Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'edit') {
                  _editAddress(address);
                } else if (value == 'delete') {
                  _deleteAddress(address);
                } else if (value == 'set_default') {
                  _setAsDefault(address);
                }
              },
              itemBuilder: (context) => [
                if (!isDefault)
                  PopupMenuItem(
                    value: 'set_default',
                    child: Row(
                      children: [
                        Icon(Icons.star, size: 20),
                        SizedBox(width: 8),
                        Text('Set as Default'),
                      ],
                    ),
                  ),
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
            onTap: () {
              // Allow tapping to set as default
              if (!isDefault) {
                _setAsDefault(address);
              }
            },
          ),
        );
      },
    );
  }
}

// Placeholder pages for editing and adding addresses
class EditAddressPage extends StatelessWidget {
  final Address address;

  const EditAddressPage({Key? key, required this.address}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Edit Address')),
      body: Center(child: Text('Edit Address Page - Implement your form here')),
    );
  }
}

