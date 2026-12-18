import 'package:flutter/material.dart';
import 'package:keeptrack/src/constants/app_sizes.dart';
import 'package:keeptrack/src/features/circuit/domain/circuit.dart';
import 'package:keeptrack/theme/theme.dart';

class MyAppBar extends StatelessWidget {
  const MyAppBar({super.key, this.circuit, this.title});

  final Circuit? circuit;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.headerStart, AppColors.headerEnd],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(Sizes.p20),
        ),
        border: Border.all(color: AppColors.headerBorder, width: 1),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Sizes.p12,
            vertical: Sizes.p8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (circuit != null)
                IconButton(
                  color: AppColors.textColor,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back),
                )
              else
                Builder(
                  builder: (context) => IconButton(
                    color: AppColors.textColor,
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: const Icon(Icons.menu, size: Sizes.p28),
                  ),
                ),
              if (title != null)
                Text(
                  title!,
                  style: const TextStyle(
                    color: AppColors.textColor,
                    fontSize: Sizes.p16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                ),
              Image.asset(
                "assets/images/keeptrack_icon.png",
                height: Sizes.p32,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
