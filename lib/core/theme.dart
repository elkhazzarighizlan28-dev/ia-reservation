import 'package:material_ui/material_ui.dart';

class Couleurs {
  static const fond = Color(0xFFEEF1EF);
  static const encre = Color(0xFF14211F);
  static const petrole = Color(0xFF0F4C46);
  static const signal = Color(0xFFF2A900);
}

final _forme = RoundedRectangleBorder(borderRadius: BorderRadius.circular(4));

OutlineInputBorder _bord(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: c, width: w),
    );

final appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme.light(
    primary: Couleurs.petrole,
    secondary: Couleurs.signal,
    surface: Couleurs.fond,
    onSurface: Couleurs.encre,
  ),
  scaffoldBackgroundColor: Couleurs.fond,
  appBarTheme: const AppBarTheme(
    backgroundColor: Couleurs.fond,
    foregroundColor: Couleurs.encre,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    enabledBorder: _bord(const Color(0xFFB8C2BF)),
    focusedBorder: _bord(Couleurs.petrole, 2),
    errorBorder: _bord(const Color(0xFFB3261E)),
    focusedErrorBorder: _bord(const Color(0xFFB3261E), 2),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      shape: _forme,
      minimumSize: const Size(0, 52),
    ),
  ),
);

/// Les créneaux de la journée (8h-18h), l'heure actuelle en ambre.
class BandeCreneaux extends StatelessWidget {
  const BandeCreneaux({super.key, this.base = Couleurs.petrole});
  final Color base;

  @override
  Widget build(BuildContext context) {
    final heure = DateTime.now().hour;
    return Row(
      children: [
        for (var h = 8; h < 18; h++)
          Expanded(
            child: Container(
              height: 10,
              margin: const EdgeInsets.only(right: 3),
              color: h == heure ? Couleurs.signal : base,
            ),
          ),
      ],
    );
  }
}
