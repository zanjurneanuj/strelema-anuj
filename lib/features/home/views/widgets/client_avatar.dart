import 'package:flutter/material.dart';

import '../../models/client_model.dart';

class ClientAvatar extends StatelessWidget {
  const ClientAvatar({
    super.key,
    required this.client,
    required this.backgroundColor,
    required this.textColor,
    this.radius = 22,
    this.fontSize = 14,
  });

  final ClientModel client;
  final Color backgroundColor;
  final Color textColor;
  final double radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final initials = Center(
      child: Text(
        client.initials,
        style: TextStyle(
          color: textColor,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    final size = radius * 2;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: client.photo == null
          ? initials
          : Image.asset(
              client.photo!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              errorBuilder: (_, _, _) => initials,
            ),
    );
  }
}
