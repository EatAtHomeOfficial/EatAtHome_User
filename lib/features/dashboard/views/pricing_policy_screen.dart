
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/utils/constants/app_color_constants.dart';

class PricingPolicy extends StatelessWidget {
  const PricingPolicy({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Pricing & Checkout Policy",style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.primary),),centerTitle: true,),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pricing & Checkout Policy',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              buildSectionTitle('1. Pricing'),
              buildSubsectionTitle('1. Menu Prices'),
              buildParagraph(
                'Prices listed on EatAtHome are set by the Kitchen and can change anytime. Prices include taxes unless stated otherwise. Extra charges like delivery fees or service fees will be shown during checkout.',
              ),
              buildSubsectionTitle('2. Promotions and Discounts'),
              buildParagraph(
                'EatAtHome and Kitchens may offer discounts and special deals. Terms and conditions will apply. Apply discounts and promo codes at checkout. They can’t be used after placing an order.',
              ),
              buildSubsectionTitle('3. Dynamic Pricing'),
              buildParagraph(
                'Prices might change based on time, demand, or item availability. These changes will be shown on the app.',
              ),
              SizedBox(height: 16),
              buildSectionTitle('2. Checkout Process'),
              buildSubsectionTitle('1. Order Review'),
              buildParagraph(
                'Before paying, you can review your order, including item details, quantities, prices, and any extra charges. Make sure your order details are correct. EatAtHome isn’t responsible for user errors.',
              ),
              buildSubsectionTitle('2. Payment Methods'),
              buildParagraph(
                'We accept credit/debit cards, digital wallets, and other online payment options. Available methods will be shown at checkout. Provide accurate payment details. We use secure payment systems to protect your information.',
              ),
              buildSubsectionTitle('3. Order Confirmation'),
              buildParagraph(
                'After payment, you’ll get an order confirmation in the app and via email. It will include order details, delivery time, and Kitchen contact info. Once confirmed, orders can’t usually be changed or canceled.',
              ),
              SizedBox(height: 16),
              buildSectionTitle('3. Delivery and Service Fees'),
              buildSubsectionTitle('1. Delivery Fees'),
              buildParagraph(
                'Delivery fees depend on the Kitchen’s location and distance to your address. The fee will be shown at checkout. Some orders might get free delivery based on offers or order size.',
              ),
              buildSubsectionTitle('2. Service Charges'),
              buildParagraph(
                'There may be a service charge for operational costs, shown at checkout.',
              ),
            ],
          ),
        ),
      ),
   
    );
  }
    Widget buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget buildSubsectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget buildParagraph(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text(
        text,
        style: TextStyle(fontSize: 16),
      ),
    );
  }
}