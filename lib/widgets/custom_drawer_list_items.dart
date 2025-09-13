import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomDrawerListItem extends StatelessWidget {
  final VoidCallback onListItemTap;
  final String listItemName;
  final IconData? iconButton;

  const CustomDrawerListItem({
    super.key,
    required this.onListItemTap,
    required this.listItemName,
    this.iconButton,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2, // Adds shadow to the card
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10), // Rounded corners
      ),
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10), // Space around each card
      child: ListTile(
        leading: Icon(iconButton),
        title: Text(
          listItemName,
          textAlign: TextAlign.start, // Align the text to the start
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 0),
        onTap: onListItemTap,
      ),
    );
  }
}
