import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LanguageControl extends StatelessWidget {
  const LanguageControl({super.key});

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale.languageCode == 'bn';
    return TextButton(
      onPressed: () => context.setLocale(Locale(isBangla ? 'en' : 'bn')),
      child: Text(isBangla ? 'EN' : 'বাংলা'),
    );
  }
}
