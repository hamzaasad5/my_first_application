
import 'package:flutter/material.dart';
import 'package:my_first_application/utils/app_colors.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onMenuPressed; // Now nullable
  final List<Widget>? actions;
  final bool hideMenuButton;
  final bool? isTitleWidget;
  final int? screenIndex;
  final Color? appBarColor;
  final Color? appBarTintColor;
  final Color? appBarTextColor;
  final Color? menuIconColor;

  const CustomAppBar({
    Key? key,
    required this.title,
    this.onMenuPressed, // removed "required"
    this.actions,
    this.hideMenuButton = false,
    this.isTitleWidget,
    this.screenIndex,
    this.appBarColor,
    this.appBarTintColor,
    this.appBarTextColor,
    this.menuIconColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0.0,
      shape: const LinearBorder(),
      backgroundColor: appBarColor ?? AppColors.white,
      surfaceTintColor: appBarTintColor ?? AppColors.white,
      centerTitle: true,
      title: (isTitleWidget != null && isTitleWidget!)
          ? Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(5, (index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2.5),
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: index == screenIndex
                  ? AppColors.appYellow
                  : AppColors.bordersGrey,
            ),
          );
        }),
      )
          : Text(
        title,
        style: TextStyle(
          color: appBarTextColor ?? AppColors.appBlack,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      leading: !hideMenuButton
          ? IconButton(
        onPressed: onMenuPressed ?? () {}, // safe default
        icon: const Icon(Icons.menu),
        color: menuIconColor ?? AppColors.appBlack,
        iconSize: 30,
      )
          : const SizedBox(),
      leadingWidth: 41.0,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}


