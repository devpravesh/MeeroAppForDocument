import 'package:flutter/material.dart';

import '../../../../lib copy/Utils/colors.dart';

class FarmerCard extends StatelessWidget {
  final String salutation;
  final String firstName;
  final String lastName;
  final String mobile;
  final String city;
  final String imgURL;
  final dynamic tktCount;
  final VoidCallback? onTap;

  const FarmerCard({
    required this.salutation,
    required this.firstName,
    required this.lastName,
    required this.mobile,
    required this.city,
    required this.imgURL,
    required this.tktCount,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: Colors.grey[50],
        margin: const EdgeInsets.all(10.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        elevation: 5.0,
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 40.0,
                backgroundImage: NetworkImage(imgURL),
                backgroundColor: Colors.grey[200],
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$salutation $firstName $lastName',
                      style: const TextStyle(
                        color: knewTextColor,
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5.0),
                    Row(
                      children: [
                        const Icon(Icons.phone, color: kPrimaryColor),
                        const SizedBox(width: 5.0),
                        Text(
                          mobile,
                          style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5.0),
                    Row(
                      children: [
                        const Icon(Icons.location_city, color: kSecondaryColor),
                        const SizedBox(width: 5.0),
                        Text(
                          city,
                          style: TextStyle(
                            overflow: TextOverflow.ellipsis,
                            fontSize: 16.0,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(
                          width: 5,
                        ),
                        const Icon(Icons.receipt_long, color: kSecondaryColor),
                        Text(
                          tktCount.toString(),
                          style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: const BoxDecoration(
                  color: knewBackgroundColor,
                  shape: BoxShape.circle,
                ),
                child:
                    const Icon(Icons.arrow_forward_ios, color: MLColors.blue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
