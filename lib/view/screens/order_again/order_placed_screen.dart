import 'package:blinkit_clone/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:lottie/lottie.dart';
import 'package:blinkit_clone/data/models/product_model.dart';
import 'package:provider/provider.dart';

import '../../../data/providers/theme_provider.dart';

class OrderPlacedScreen extends StatefulWidget {
  final List<Product> orderItems;
  final double totalAmount;
  final String orderId;
  final String deliveryAddress;
  final String paymentMethod;

  const OrderPlacedScreen({
    super.key,
    required this.orderItems,
    required this.totalAmount,
    required this.orderId,
    this.deliveryAddress = "A-123, XYZ Apartments, Sector 12, Dwarka, New Delhi - 110078",
    this.paymentMethod = "UPI",
  });

  @override
  State<OrderPlacedScreen> createState() => _OrderPlacedScreenState();
}

class _OrderPlacedScreenState extends State<OrderPlacedScreen> {
  late String estimatedDeliveryTime;

  @override
  void initState() {
    super.initState();
    // Set delivery time to 10 minutes from now
    final now = DateTime.now();
    final deliveryTime = now.add(const Duration(minutes: 10));
    estimatedDeliveryTime = "${deliveryTime.hour}:${deliveryTime.minute.toString().padLeft(2, '0')} ${deliveryTime.hour < 12 ? 'AM' : 'PM'}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      // //  backgroundColor: Colors.white,
      //   elevation: 0,
      //   leading: IconButton(
      //     icon: const Icon(Icons.arrow_back, color: Colors.black),
      //     onPressed: () => Navigator.pop(context),
      //   ),
      //   title: const Text(
      //     'Order Details',
      //     style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      //   ),
      //   centerTitle: true,
      // ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Order placed confirmation section
            _buildOrderPlacedSection(),

            // Order summary section
            _buildOrderSummarySection(),

            // Delivery address section
            _buildDeliveryAddressSection(),

            // Payment method section
            _buildPaymentMethodSection(),

            // Support section
            _buildSupportSection(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildOrderPlacedSection() {
    return Container(
  //    color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Lottie.asset(
            'assets/lottie/755YsUsL2K.json',
            height: 120,
            width: 120,
          ),
          const SizedBox(height: 15),
          const Text(
            'Order Placed Successfully!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Your order ID: ${widget.orderId}',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildOrderSummarySection() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
   //   color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ORDER SUMMARY',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          // Display all ordered items
          ...widget.orderItems.map((item) => _buildOrderItem(
              item.name,
               '${item.quantity}',
              '₹${(double.parse(item.price) * item.quantity).toStringAsFixed(0)}'
          )).toList(),

          const Divider(height: 30),
          _buildPriceRow('Item Total', '₹${widget.totalAmount.toStringAsFixed(0)}'),
          _buildPriceRow('Delivery Fee', 'FREE', isFree: true),
          _buildPriceRow('Taxes and Charges', '₹0'),
          const Divider(height: 30),
          _buildPriceRow(
            'Grand Total',
            '₹${widget.totalAmount.toStringAsFixed(0)}',
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(String name, String quantity, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              name,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              quantity,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              price,
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isFree = false, bool isTotal = false}) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isFree ? Colors.green :themeProvider.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryAddressSection() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
   //   color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DELIVERY ADDRESS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, color: AppColors.primaryDark, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.deliveryAddress,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
   //   color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PAYMENT METHOD',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.payment, color: AppColors.primaryDark, size: 20),
              const SizedBox(width: 10),
              Text(
                widget.paymentMethod,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSupportSection() {
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 16),
    //  color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'NEED HELP?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.support_agent, color: AppColors.primaryDark, size: 20),
              const SizedBox(width: 10),
              const Text(
                'Customer Support',
                style: TextStyle(fontSize: 14),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'CONTACT',
                  style: TextStyle(color: AppColors.primaryDark),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      height: 70,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
       // // color: Colors.white,
       //  boxShadow: [
       //    BoxShadow(
       //      color: Colors.grey.withOpacity(0.5),
       //      spreadRadius: 1,
       //      blurRadius: 3,
       //      offset: const Offset(0, -2),
       //    ),
       //  ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                side: const BorderSide(color: AppColors.primaryYellow),
              ),
              child: const Text(
                'ORDER DETAILS',
                style: TextStyle(color: AppColors.primaryYellow),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                // Clear cart after successful order
                Hive.box<Product>('cart').clear();
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryLight,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text(
                'CONTINUE SHOPPING',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}