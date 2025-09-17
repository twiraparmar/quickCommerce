import 'package:flutter/material.dart';
import '../../../../core/utils/responsive.dart';

import '../widgets/sections_home.dart';

class SpecialOffersPage extends StatelessWidget {
  const SpecialOffersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Special Offers'),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(Responsive.widthPercentage(context, 2.5)),
        children: const [
          OfferCard(
            discount: '20% OFF',
            description: 'On all snacks - Valid until December 31, 2024',
            color: Colors.orange,
            //icon: Icons.local_pizza,
          ),
          SizedBox(height: 16),
          OfferCard(
            discount: 'Buy 1 Get 1',
            description: 'On beverages - Limited time offer',
            color: Colors.blue,
         //   icon: Icons.local_drink,
          ),
          SizedBox(height: 16),
          OfferCard(
            discount: '30% OFF',
            description: 'On dairy products - Weekend special',
            color: Colors.green,
         //   icon: Icons.breakfast_dining,
          ),
          SizedBox(height: 16),
          OfferCard(
            discount: 'Free Delivery',
            description: 'On orders above ₹199 - No code needed',
            color: Colors.purple,
        //    icon: Icons.delivery_dining,
          ),
          SizedBox(height: 16),
          OfferCard(
            discount: '15% OFF',
            description: 'On first order - Use code WELCOME15',
            color: Colors.red,
           // icon: Icons.card_giftcard,
          ),
        ],
      ),
    );
  }
}