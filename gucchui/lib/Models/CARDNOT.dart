
import 'package:flutter/material.dart';
import 'package:flutter_new_app/Screens/spalash%20screen.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';



class RelationshipData extends ChangeNotifier {
  bool _isCardVisible;
  int _selectedDays;
  int _selectedMonths;
  int _selectedYears;

  bool get isCardVisible => _isCardVisible;
  int get selectedDays => _selectedDays;
  int get selectedMonths => _selectedMonths;
  int get selectedYears => _selectedYears;

  RelationshipData()
      : _isCardVisible = false, // Start hidden as per user request
        _selectedDays = 10, // Initial values from the image
        _selectedMonths = 2,
        _selectedYears = 3;

  /// Toggles the visibility state of the duration selection card.
  void toggleCardVisibility() {
    _isCardVisible = !_isCardVisible;
    notifyListeners();
  }

  /// Hides the duration selection card if it's currently visible.
  void hideCard() {
    if (_isCardVisible) {
      _isCardVisible = false;
      notifyListeners();
    }
  }

  /// Updates the selected number of days.
  void setSelectedDays(int days) {
    _selectedDays = days;
    notifyListeners();
  }

  /// Updates the selected number of months.
  void setSelectedMonths(int months) {
    _selectedMonths = months;
    notifyListeners();
  }

  /// Updates the selected number of years.
  void setSelectedYears(int years) {
    _selectedYears = years;
    notifyListeners();
  }

  /// Sets all relationship duration components and hides the card.
  void setRelationshipDuration(int days, int months, int years) {
    _selectedDays = days;
    _selectedMonths = months;
    _selectedYears = years;
    _isCardVisible = false; // Hide after setting
    notifyListeners();
  }

  /// Returns a formatted string for the duration toggle button (e.g., "3y 2m 10d").
  String get displayDurationText {
    final List<String> parts = <String>[];
    if (_selectedYears > 0) {
      parts.add('${_selectedYears}y');
    }
    if (_selectedMonths > 0) {
      parts.add('${_selectedMonths}m');
    }
    if (_selectedDays > 0) {
      parts.add('${_selectedDays}d');
    }
    return parts.isEmpty ? '0d' : parts.join(' ');
  }
}