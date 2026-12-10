import 'package:flutter/material.dart';

class Specialty {
  final String name;
  final String label;
  final IconData icon;
  final Color color;
  final String? asset;
  const Specialty(this.name, this.label, this.icon, this.color, {this.asset});
}

const List<Specialty> specialties = [
  Specialty(
    "Dentist",
    "Dentistry",
    Icons.sentiment_satisfied_alt_outlined,
    Color(0xFFDF9A9F),
    asset: "assets/icons/tooth.png",
  ),
  Specialty(
    "Cardiologist",
    "Cardiology",
    Icons.favorite_border,
    Color(0xFF8CC4A0),
    asset: "assets/icons/heart.png",
  ),
  Specialty(
    "Pulmonologist",
    "Pulmonology",
    Icons.air,
    Color(0xFFF2A672),
    asset: "assets/icons/lungs.png",
  ),
  Specialty(
    "General",
    "General",
    Icons.medical_services_outlined,
    Color(0xFFA99BCF),
    asset: "assets/icons/general.png",
  ),
  Specialty(
    "Neurologist",
    "Neurology",
    Icons.psychology_outlined,
    Color(0xFF4FA39A),
    asset: "assets/icons/brain.png",
  ),
  Specialty(
    "Gastroenterologist",
    "Gastroenterology",
    Icons.restaurant_outlined,
    Color(0xFF2F1F5E),
    asset: "assets/icons/stomach.png",
  ),
  Specialty(
    "Ophthalmologist",
    "Ophthalmology",
    Icons.visibility_outlined,
    Color(0xFFDDB3B5),
    asset: "assets/icons/eye.png",
  ),
  Specialty(
    "Dermatologist",
    "Dermatology",
    Icons.face_retouching_natural,
    Color(0xFF8ACFE0),
    asset: "assets/icons/skin.png",
  ),
];
