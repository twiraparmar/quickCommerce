import 'package:blinkit_clone/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/hive_storage/address_storage.dart';
import '../../../../data/models/address_model.dart';
import '../../../../data/providers/address_provider.dart';
import '../../../../data/providers/theme_provider.dart';


class DeliveryLocationBottomSheet extends StatefulWidget {
  const DeliveryLocationBottomSheet({super.key});

  @override
  State<DeliveryLocationBottomSheet> createState() =>
      _DeliveryLocationBottomSheetState();
}

class _DeliveryLocationBottomSheetState
    extends State<DeliveryLocationBottomSheet> {
  final AddressService _addressService = AddressService();
  List<Address> _savedAddresses = [];
  Address? _currentLocation;
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedAddressType = 'all'; // 'all', 'home', 'work', 'other'

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAddresses() async {
    setState(() => _isLoading = true);

    if (!_addressService.isInitialized) {
      await _addressService.init();
    }

    _savedAddresses = _addressService.getAllAddresses();
    _currentLocation = _addressService.getCurrentLocation();

    setState(() => _isLoading = false);
  }

  Future<void> _useCurrentLocation() async {
    final currentLocation = Address(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Current Location',
      address: 'Dahin Nagar, Surat',
      type: 'current',
      isCurrentLocation: true,
      distance: 0.0,
    );

    final addressProvider = Provider.of<AddressProvider>(context, listen: false);
    await _addressService.setCurrentLocation(currentLocation);
    addressProvider.setSelectedAddress(currentLocation);

    Navigator.of(context).pop();
  }

  void _openAddAddressDialog({String? presetType}) {
    showDialog(
      context: context,
      builder: (context) => AddAddressDialog(
        presetType: presetType,
        onAddressAdded: _loadAddresses,
      ),
    );
  }

  Future<void> _deleteAddress(String id) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete Address"),
        content: Text("Are you sure you want to delete this address?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await _addressService.deleteAddress(id);
      _loadAddresses();
    }
  }

  List<Address> get _filteredAddresses {
    if (_savedAddresses.isEmpty) return [];

    var filtered = _savedAddresses;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((address) =>
      address.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          address.address.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          address.type.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // Filter by address type
    if (_selectedAddressType != 'all') {
      filtered = filtered.where((address) =>
      address.type == _selectedAddressType).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Container(
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode ? Colors.grey[900] : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag Handle
          Center(
            child: Container(
              height: 5,
              width: 40,
              decoration: BoxDecoration(
                color:  themeProvider.isDarkMode ? Colors.grey[600] : Colors.grey[400],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            "Select delivery location",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color:  themeProvider.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),

          // Search Bar
          Container(
            decoration: BoxDecoration(
              color:  themeProvider.isDarkMode ? Colors.grey[800] : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search for area, street name...",
                hintStyle: TextStyle(
                  color:  themeProvider.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
                prefixIcon: Icon(Icons.search,
                    color:  themeProvider.isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              style: TextStyle(color:  themeProvider.isDarkMode ? Colors.white : Colors.black),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          const SizedBox(height: 16),

          // Address Type Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _AddressTypeChip(
                  label: 'All',
                  isSelected: _selectedAddressType == 'all',
                  onSelected: () => setState(() => _selectedAddressType = 'all'),
                ),
                const SizedBox(width: 8),
                _AddressTypeChip(
                  label: 'Home',
                  icon: Icons.home,
                  isSelected: _selectedAddressType == 'home',
                  onSelected: () => setState(() => _selectedAddressType = 'home'),
                ),
                const SizedBox(width: 8),
                _AddressTypeChip(
                  label: 'Work',
                  icon: Icons.work,
                  isSelected: _selectedAddressType == 'work',
                  onSelected: () => setState(() => _selectedAddressType = 'work'),
                ),
                const SizedBox(width: 8),
                _AddressTypeChip(
                  label: 'Other',
                  icon: Icons.location_on,
                  isSelected: _selectedAddressType == 'other',
                  onSelected: () => setState(() => _selectedAddressType = 'other'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Quick Add Buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickAddButton(
                icon: Icons.my_location,
                label: 'Current Location',
                onTap: _useCurrentLocation,
                isDark:  themeProvider.isDarkMode,
              ),
              _QuickAddButton(
                icon: Icons.home,
                label: 'Add Home',
                onTap: () => _openAddAddressDialog(presetType: 'home'),
                isDark:  themeProvider.isDarkMode,
              ),
              _QuickAddButton(
                icon: Icons.work,
                label: 'Add Work',
                onTap: () => _openAddAddressDialog(presetType: 'work'),
                isDark:  themeProvider.isDarkMode,
              ),
              _QuickAddButton(
                icon: Icons.add_location,
                label: 'Add Other',
                onTap: () => _openAddAddressDialog(presetType: 'other'),
                isDark:  themeProvider.isDarkMode,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Saved Addresses Section
          if (_isLoading)
            Center(child: CircularProgressIndicator())
          else if (_filteredAddresses.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Your saved addresses",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color:  themeProvider.isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                ..._filteredAddresses.map((address) => _AddressCard(
                  address: address,
                  isDark:  themeProvider.isDarkMode,
                  onDelete: () => _deleteAddress(address.id),
                )),
              ],
            )
          else
            Column(
              children: [
                Icon(
                  Icons.location_off,
                  size: 64,
                  color:  themeProvider.isDarkMode ? Colors.grey[600] : Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  _searchQuery.isNotEmpty
                      ? "No addresses found for '$_searchQuery'"
                      : "No saved addresses yet",
                  style: TextStyle(
                    color:  themeProvider.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                if (_searchQuery.isEmpty)
                  TextButton(
                    onPressed: () => _openAddAddressDialog(),
                    child: Text("Add your first address"),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

// Address Type Chip Widget
class _AddressTypeChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onSelected;

  const _AddressTypeChip({
    required this.label,
    this.icon,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeProvider = Provider.of<ThemeProvider>(context);
    return FilterChip(
      label: Text(label),
      avatar: icon != null ? Icon(icon, size: 16) : null,
      selected: isSelected,
      onSelected: (_) => onSelected(),
      backgroundColor: themeProvider.isDarkMode ? Colors.grey[800] : Colors.grey[100],
     // selectedColor: themeProvider.isDarkMode//theme.primaryColor.withValues(alpha:0.2),
      checkmarkColor: theme.primaryColor,
      labelStyle: TextStyle(
        color: isSelected
            ? theme.primaryColor
            : isDark ? Colors.white : Colors.black,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? theme.primaryColor : Colors.transparent,
        ),
      ),
    );
  }
}

// Quick Add Button Widget
class _QuickAddButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  const _QuickAddButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            //color: isDark ? Colors.grey[700] : Colors.grey[300],
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Colors.green),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
             //   color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Address Card Widget
class _AddressCard extends StatelessWidget {
  final Address address;
  final bool isDark;
  final VoidCallback onDelete;

  const _AddressCard({
    required this.address,
    required this.isDark,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final addressProvider = Provider.of<AddressProvider>(context, listen: false);


    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isDark ? Colors.grey[800] : Colors.white,
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: address.iconColor.withValues(alpha:0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(address.icon, color: address.iconColor, size: 20),
        ),
        title: Text(
          address.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              address.address,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            if (address.distance > 0) ...[
              const SizedBox(height: 4),
              Text(
                '${address.distance} km away',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green,
                ),
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton(
          icon: Icon(Icons.more_vert,
              color: isDark ? Colors.grey[400] : Colors.grey[600]),
          itemBuilder: (context) => [
            PopupMenuItem(
              child: ListTile(
                leading: Icon(Icons.share, size: 20),
                title: Text("Share"),
                onTap: () {
                  Navigator.pop(context);
                  // Share functionality
                },
              ),
            ),
            PopupMenuItem(
              child: ListTile(
                leading: Icon(Icons.delete, size: 20, color: Colors.red),
                title: Text("Delete", style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  onDelete();
                },
              ),
            ),
          ],
        ),
        onTap: () async {
          await addressProvider.setSelectedAddress(address);
          await AddressService().setCurrentLocation(address);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

// Professional Add Address Dialog
class AddAddressDialog extends StatefulWidget {
  final String? presetType;
  final VoidCallback? onAddressAdded;

  const AddAddressDialog({this.presetType, this.onAddressAdded});

  @override
  State<AddAddressDialog> createState() => _AddAddressDialogState();
}

class _AddAddressDialogState extends State<AddAddressDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _addressController = TextEditingController();
  String _selectedType = 'home';

  @override
  void initState() {
    super.initState();
    if (widget.presetType != null) {
      _selectedType = widget.presetType!;
      _titleController.text = widget.presetType == 'home' ? 'Home' :
      widget.presetType == 'work' ? 'Work' : 'Other';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveAddress() async {
    if (_formKey.currentState!.validate()) {
      print("✅ Form validation passed");

      final newAddress = Address(
        title: _titleController.text,
        address: _addressController.text,
        type: _selectedType,
      );
      print("📌 New Address Created: "
          "Title=${newAddress.title}, "
          "Address=${newAddress.address}, "
          "Type=${newAddress.type}");

      final addressService = AddressService();
      if (!addressService.isInitialized) {
        print("⚙️ Initializing AddressService...");
        await addressService.init();
        print("✅ AddressService initialized");
      }

      print("💾 Saving address...");
      await addressService.addAddress(newAddress);
      print("✅ Address saved successfully");

      if (widget.onAddressAdded != null) {
        print("🔔 Triggering onAddressAdded callback...");
        widget.onAddressAdded!();
      }

      print("⬅️ Closing Add Address screen");
      Navigator.of(context).pop();
    } else {
      print("❌ Form validation failed");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Add New Address",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 20),

              // Address Type Selection
              Text(
                "Address Type",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _TypeOption(
                    label: 'Home',
                    icon: Icons.home,
                    isSelected: _selectedType == 'home',
                    onSelected: () => setState(() => _selectedType = 'home'),
                  ),
                  _TypeOption(
                    label: 'Work',
                    icon: Icons.work,
                    isSelected: _selectedType == 'work',
                    onSelected: () => setState(() => _selectedType = 'work'),
                  ),
                  _TypeOption(
                    label: 'Other',
                    icon: Icons.location_on,
                    isSelected: _selectedType == 'other',
                    onSelected: () => setState(() => _selectedType = 'other'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Title Field
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: "Title (e.g., Home, Work, Grandma's House)",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: isDark,
                  fillColor: isDark ? Colors.grey[800] : null,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Address Field
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: "Full Address",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: isDark,
                  fillColor: isDark ? Colors.grey[800] : null,
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text("Cancel"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveAddress,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryLight,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text("Save Address",style: TextStyle(color: Colors.white),),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Type Option Widget for Dialog
class _TypeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onSelected;

  const _TypeOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ChoiceChip(
      label: Text(label),
      avatar: Icon(icon, size: 16),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      backgroundColor: isDark ? Colors.grey[800] : Colors.grey[100],
      selectedColor: theme.primaryColor.withValues(alpha:0.2),
      labelStyle: TextStyle(
        color: isSelected ? theme.primaryColor :
        isDark ? Colors.white : Colors.black,
      ),
    );
  }
}