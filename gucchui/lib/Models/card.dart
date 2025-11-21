import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'CARDNOT.dart';

const String _placeholderImageUrl =
    "assets/images/marting.jpg";

const String _placeholderttImageUrl =
    "assets/images/marting.jpg";

/// Represents the relationship data, managing the visibility of the input card
/// and the selected duration values.

/// A custom button widget to display and toggle the duration selection card.
class DurationToggleButton extends StatelessWidget {
  final VoidCallback onTap;
  final String durationText;

  const DurationToggleButton({
    required this.onTap,
    required this.durationText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: Colors.deepPurple,
          borderRadius: BorderRadius.circular(20.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              durationText,
              style: const TextStyle(color: Colors.white, fontSize: 14.0),
            ),
            const SizedBox(width: 8.0),
            ColorFiltered(
              colorFilter:
              const ColorFilter.mode(Colors.orange, BlendMode.srcIn),
              child: Image.asset(
                _placeholderImageUrl,
                width: 16.0,
                height: 16.0,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A selectable box for choosing a duration component (e.g., Days, Months, Years).
class SelectableDurationBox extends StatelessWidget {
  final int value;
  final String label;
  final bool isSelected;
  final ValueChanged<int> onTap;

  const SelectableDurationBox({
    required this.value,
    required this.label,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        width: 80.0,
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepPurple.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(
            color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.deepPurple : Colors.black87,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.0,
                color: isSelected ? Colors.deepPurple : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays a row of circular avatars, simulating a friend selection or bottom navigation.
class FriendAvatarsRow extends StatelessWidget {
  const FriendAvatarsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          _buildAvatar(label: 'Me', isSelected: true),
          _buildAvatar(),
          _buildAvatar(),
          _buildAvatar(),
        ],
      ),
    );
  }

  Widget _buildAvatar({String? label, bool isSelected = false}) {
    return Column(
      children: <Widget>[
        CircleAvatar(
          radius: 25,
          backgroundColor:
          isSelected ? Colors.deepPurple : Colors.grey.shade300,
          child: const CircleAvatar(
            radius: 23,
            backgroundColor: Colors.white,
            backgroundImage: AssetImage(_placeholderImageUrl),
          ),
        ),
        if (label != null) ...<Widget>[
          const SizedBox(height: 4.0),
          Text(
            label,
            style: const TextStyle(fontSize: 12.0),
          ),
        ],
      ],
    );
  }
}

/// A dialog widget to display the friendship share card.
class ShareFriendshipCard extends StatelessWidget {
  final int years;
  final int months;
  final int days;
  final String friendName1;
  final String friendName2;

  const ShareFriendshipCard({
    required this.years,
    required this.months,
    required this.days,
    this.friendName1 = 'Uday chetan',
    this.friendName2 = 'Akhil kumar',
    super.key,
  });

  String _getFriendshipDurationText() {
    if (years == 1) {
      return '1 year of laughs & memories';
    } else if (years > 1) {
      return '$years years of laughs & memories';
    } else if (months == 1) {
      return '1 month of laughs & memories';
    } else if (months > 1) {
      return '$months months of laughs & memories';
    } else if (days == 1) {
      return '1 day of laughs & memories';
    } else if (days > 1) {
      return '$days days of laughs & memories';
    }
    return 'A new friendship begins!';
  }

  String _getFriendAgeDisplay() {
    if (days == 1) {
      return '1 day';
    } else {
      return '$days days';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        // Added to prevent overflow on smaller screens
        child: Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                  top: 32.0, bottom: 24.0, left: 16.0, right: 16.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0xFF3B008D), // Dark purple
                    Color(0xFF000080), // Dark blue
                  ],
                ),
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const SizedBox(height: 30.0),
                  Text(
                    _getFriendshipDurationText(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22.0,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Transform.translate(
                        offset: const Offset(10, 0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: Image.asset(
                            _placeholderImageUrl,
                            width: 100,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(-10, 0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: Image.asset(
                            _placeholderImageUrl,
                            width: 100,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20.0),
                  Text(
                    'Venma Age ${_getFriendAgeDisplay()}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18.0,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 30.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 12.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.5), width: 1.0),
                    ),
                    child: Text(
                      '$friendName1 & $friendName2',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40.0),
                  IconButton(
                    icon: const Icon(Icons.share, color: Colors.white, size: 30.0),
                    onPressed: () {
                      // Handle share action
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The main application widget for the home page.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            // Handle menu tap
          },
        ),
        title: const Text(
          'Version 1',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: <Widget>[
          const CircleAvatar(
            radius: 18,
            backgroundImage: AssetImage(_placeholderImageUrl),
            backgroundColor: Colors.transparent,
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // Handle notifications tap
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Handle settings tap
            },
          ),
          Padding(
            padding:
            const EdgeInsets.only(right: 8.0, top: 16.0, bottom: 16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              decoration: BoxDecoration(
                color: Colors.purple.shade200,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: const Center(
                child: Text(
                  'v1',
                  style: TextStyle(color: Colors.white, fontSize: 10.0),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<RelationshipData>(
        builder: (BuildContext context, RelationshipData relationshipData,
            Widget? child) {
          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: <Widget>[
                    const Text(
                      'Akhil Frnd',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    DurationToggleButton(
                      durationText: relationshipData.displayDurationText,
                      onTap: () {
                        _showRelationshipCard(context);
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Welcome to the home page!',
                    style:
                    TextStyle(color: Colors.grey.shade600, fontSize: 16.0),
                  ),
                ),
              ),
              const FriendAvatarsRow(),
            ],
          );
        },
      ),
    );
  }

  /// Displays the relationship duration selection card as a modal bottom sheet.
  void _showRelationshipCard(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return Consumer<RelationshipData>(
          builder: (BuildContext context, RelationshipData relationshipData,
              Widget? child) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0),
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.0),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10.0,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            Colors.orange,
                            BlendMode.srcIn,
                          ),
                          child: Image.asset(
                            _placeholderImageUrl,
                            width: 60.0,
                            height: 60.0,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        const Text(
                          'How long have you been friends\nin real life?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 30.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            SelectableDurationBox(
                              value: 10,
                              label: 'Days',
                              isSelected: relationshipData.selectedDays == 10,
                              onTap: (int value) =>
                                  relationshipData.setSelectedDays(value),
                            ),
                            SelectableDurationBox(
                              value: 2,
                              label: 'Months',
                              isSelected: relationshipData.selectedMonths == 2,
                              onTap: (int value) =>
                                  relationshipData.setSelectedMonths(value),
                            ),
                            SelectableDurationBox(
                              value: 3,
                              label: 'Years',
                              isSelected: relationshipData.selectedYears == 3,
                              onTap: (int value) =>
                                  relationshipData.setSelectedYears(value),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20.0),
                        Text(
                          "This can't be changed later. Make sure to "
                              "ask your friend before choosing the date.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.0,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              final int selectedDays =
                                  relationshipData.selectedDays;
                              final int selectedMonths =
                                  relationshipData.selectedMonths;
                              final int selectedYears =
                                  relationshipData.selectedYears;

                              relationshipData.setRelationshipDuration(
                                selectedDays,
                                selectedMonths,
                                selectedYears,
                              );
                              Navigator.pop(context); // Close the bottom sheet

                              // Now show the Share UI
                              showDialog<void>(
                                context: context,
                                builder: (BuildContext dialogContext) {
                                  return ShareFriendshipCard(
                                    years: selectedYears,
                                    months: selectedMonths,
                                    days: selectedDays,
                                  );
                                },
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              padding:
                              const EdgeInsets.symmetric(vertical: 14.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                            ),
                            child: const Text(
                              'Set',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0),
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade300,
                        padding:
                        const EdgeInsets.symmetric(vertical: 14.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                      child: const Text(
                        'close',
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      Provider.of<RelationshipData>(context, listen: false).hideCard();
    });
  }
}



