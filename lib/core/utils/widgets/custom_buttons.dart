import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_color_constants.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const CustomButton({
  key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: ()=>onPressed(),
      child: Container(
        height: 50,width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(colors: [
            AppColors.primaryColororange,
            AppColors.primaryColorLiteorange
          ])
        ),
        child: Center(
          child: Text(text,style: GoogleFonts.poppins(color: Colors.white,fontSize: 16,fontWeight: FontWeight.w600),),
        ),
      ),
    );
  }
}