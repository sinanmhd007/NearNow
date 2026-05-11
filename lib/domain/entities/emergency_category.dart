import 'package:flutter/material.dart';

/// Emergency service categories mapped to OpenStreetMap `amenity` tags.
enum EmergencyCategory {
  petrol(icon: Icons.local_gas_station_rounded, label: 'Petrol Pump', amenity: 'fuel'),
  hospital(icon: Icons.local_hospital_rounded, label: 'Hospital', amenity: 'hospital'),
  pharmacy(icon: Icons.local_pharmacy_rounded, label: 'Pharmacy', amenity: 'pharmacy'),
  bloodBank(icon: Icons.bloodtype_rounded, label: 'Blood Bank', amenity: 'blood_bank'),
  atm(icon: Icons.atm_rounded, label: 'ATM', amenity: 'atm'),
  police(icon: Icons.local_police_rounded, label: 'Police Station', amenity: 'police');

  const EmergencyCategory({
    required this.icon,
    required this.label,
    required this.amenity,
  });

  final IconData icon;
  final String label;

  /// OSM `amenity=*` value used in Overpass queries.
  final String amenity;

  String get storageKey => name;
}
