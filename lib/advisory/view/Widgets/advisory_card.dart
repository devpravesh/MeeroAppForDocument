import 'package:flutter/material.dart';

class AdvisoryCard extends StatelessWidget {
  final String salutation;
  final String firstName;
  final String lastName;
  final String farmBlockName;
  final String location;
  final int advisoryCount;
  final VoidCallback? onTap;

  const AdvisoryCard(
      {required this.salutation,
      required this.firstName,
      required this.lastName,
      required this.farmBlockName,
      required this.location,
      required this.advisoryCount,
      this.onTap,
      super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          color: Colors.grey[50],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          elevation: 1,
          child: ListTile(
            contentPadding: const EdgeInsets.all(8.0),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$salutation $firstName $lastName',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('($advisoryCount)')
              ],
            ),
            subtitle: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  farmBlockName,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  location,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
