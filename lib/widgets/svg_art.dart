import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// All illustrations of the approved design (copied from Recipe_Book_Design.html).
/// They are SVG strings, so the app needs no image files.
enum Art { chef, pot, potTile, eggTile, snackTile, riceTile, dessertTile, pantryJar }

/// Picks the right recipe picture from the category name.
Art artForCategory(String category) {
  switch (category) {
    case 'Breakfast':
      return Art.eggTile;
    case 'Snack':
      return Art.snackTile;
    case 'Rice':
      return Art.riceTile;
    case 'Dessert':
      return Art.dessertTile;
    default:
      return Art.potTile; // Main Course and anything else
  }
}

/// Shows one illustration at the given size.
class AppArt extends StatelessWidget {
  final Art art;
  final double size;
  const AppArt(this.art, {super.key, this.size = 48});

  @override
  Widget build(BuildContext context) =>
      SvgPicture.string(_svgs[art]!, width: size, height: size);
}

const _chef = r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
<circle cx="50" cy="50" r="48" fill="#FDE8DF"/>
      <circle cx="33" cy="44" r="14" fill="#FFFFFF"/>
      <circle cx="67" cy="44" r="14" fill="#FFFFFF"/>
      <circle cx="50" cy="36" r="16" fill="#FFFFFF"/>
      <rect x="33" y="45" width="34" height="22" rx="4" fill="#FFFFFF"/>
      <circle cx="43" cy="55" r="2.6" fill="#261814"/>
      <circle cx="57" cy="55" r="2.6" fill="#261814"/>
      <circle cx="38" cy="59" r="3.4" fill="#F9D5CE"/>
      <circle cx="62" cy="59" r="3.4" fill="#F9D5CE"/>
      <path d="M44 60 Q50 66 56 60" stroke="#261814" stroke-width="2.6" stroke-linecap="round" fill="none"/>
      <rect x="31" y="65" width="38" height="10" rx="5" fill="#F2EAE1"/>
</svg>''';

const _pot = r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 80">
<path d="M32 23 Q30 18 32 14" stroke="#FFFFFF" stroke-width="2.2" stroke-linecap="round" fill="none" opacity="0.85"/>
      <path d="M40 21 Q38 16 40 12" stroke="#FFFFFF" stroke-width="2.2" stroke-linecap="round" fill="none" opacity="0.85"/>
      <path d="M48 23 Q46 18 48 14" stroke="#FFFFFF" stroke-width="2.2" stroke-linecap="round" fill="none" opacity="0.85"/>
      <rect x="13" y="38" width="10" height="5" rx="2.5" fill="#2B211E"/>
      <rect x="57" y="38" width="10" height="5" rx="2.5" fill="#2B211E"/>
      <path d="M20 38 H60 V48 C60 58 51 64 40 64 C29 64 20 58 20 48 Z" fill="#3D312E"/>
      <ellipse cx="40" cy="38" rx="19" ry="5.5" fill="#E2542D"/>
      <circle cx="33" cy="37.5" r="2.6" fill="#FDBA74"/>
      <circle cx="42" cy="38.5" r="2.8" fill="#FDE047"/>
      <circle cx="48" cy="37" r="2.2" fill="#86EFAC"/>
      <circle cx="37" cy="36" r="1.8" fill="#FCA5A5"/>
</svg>''';

const _potTile = r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 80">
<rect width="80" height="80" rx="18" fill="#FDE8DF"/>
      <path d="M32 22 Q30 17 32 13" stroke="#E8B9A8" stroke-width="2.2" stroke-linecap="round" fill="none"/>
      <path d="M40 20 Q38 15 40 11" stroke="#E8B9A8" stroke-width="2.2" stroke-linecap="round" fill="none"/>
      <path d="M48 22 Q46 17 48 13" stroke="#E8B9A8" stroke-width="2.2" stroke-linecap="round" fill="none"/>
      <rect x="12" y="38" width="10" height="5" rx="2.5" fill="#2B211E"/>
      <rect x="58" y="38" width="10" height="5" rx="2.5" fill="#2B211E"/>
      <path d="M19 38 H61 V48 C61 59 52 65 40 65 C28 65 19 59 19 48 Z" fill="#3D312E"/>
      <ellipse cx="40" cy="38" rx="20" ry="5.5" fill="#E2542D"/>
      <circle cx="33" cy="37.5" r="2.6" fill="#FDBA74"/>
      <circle cx="42" cy="38.5" r="2.8" fill="#FDE047"/>
      <circle cx="48" cy="37" r="2.2" fill="#86EFAC"/>
</svg>''';

const _eggTile = r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 80">
<rect width="80" height="80" rx="18" fill="#FEF3C7"/>
      <circle cx="40" cy="41" r="26" fill="#E2E8F0"/>
      <circle cx="40" cy="41" r="21" fill="#F8FAFC" stroke="#CBD5E1" stroke-width="1.5"/>
      <path d="M31 32 C35 27 46 28 49 34 C53 40 49 49 42 50 C34 51 27 46 28 39 C28 36 29 34 31 32 Z" fill="#FFFFFF" stroke="#E2E8F0" stroke-width="1"/>
      <circle cx="40" cy="39" r="6.5" fill="#F59E0B"/>
      <circle cx="38" cy="37" r="2" fill="#FDE68A"/>
      <circle cx="52" cy="50" r="3.5" fill="#EF4444"/>
      <ellipse cx="26" cy="47" rx="3" ry="1.8" transform="rotate(-25 26 47)" fill="#4ADE80"/>
      <ellipse cx="30" cy="51" rx="2.5" ry="1.5" transform="rotate(20 30 51)" fill="#22C55E"/>
</svg>''';

const _snackTile = r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 80">
<rect width="80" height="80" rx="18" fill="#E4EED8"/>
      <path d="M21 38 C21 25 59 25 59 38 Z" fill="#E5A95C"/>
      <ellipse cx="34" cy="31" rx="1.6" ry="0.9" fill="#FEF3C7"/>
      <ellipse cx="42" cy="29" rx="1.6" ry="0.9" fill="#FEF3C7"/>
      <ellipse cx="48" cy="32" rx="1.6" ry="0.9" fill="#FEF3C7"/>
      <path d="M19 40 Q24 37 29 40 T39 40 T49 40 T61 40" stroke="#65A30D" stroke-width="3.5" stroke-linecap="round" fill="none"/>
      <rect x="22" y="42" width="36" height="3.5" rx="1.7" fill="#EF4444"/>
      <rect x="20" y="46" width="40" height="6" rx="3" fill="#78350F"/>
      <polygon points="28,46 42,46 35,53" fill="#FACC15"/>
      <path d="M22 52 H58 V55 C58 58 55 60 51 60 H29 C25 60 22 58 22 55 Z" fill="#D99B4E"/>
</svg>''';

const _riceTile = r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 80">
<rect width="80" height="80" rx="18" fill="#FCECD8"/>
      <path d="M33 23 Q31 19 33 15" stroke="#E5C5A3" stroke-width="2" stroke-linecap="round" fill="none"/>
      <path d="M40 21 Q38 17 40 13" stroke="#E5C5A3" stroke-width="2" stroke-linecap="round" fill="none"/>
      <path d="M47 23 Q45 19 47 15" stroke="#E5C5A3" stroke-width="2" stroke-linecap="round" fill="none"/>
      <path d="M23 41 C23 28 57 28 57 41 Z" fill="#FFFFFF"/>
      <circle cx="35" cy="34" r="1" fill="#E2E8F0"/>
      <circle cx="44" cy="33" r="1" fill="#E2E8F0"/>
      <circle cx="40" cy="37" r="1" fill="#E2E8F0"/>
      <path d="M20 41 H60 C59 54 51 61 40 61 C29 61 21 54 20 41 Z" fill="#D95D39"/>
      <circle cx="29" cy="48" r="1.4" fill="#FDE68A"/>
      <circle cx="36" cy="48" r="1.4" fill="#FDE68A"/>
      <circle cx="44" cy="48" r="1.4" fill="#FDE68A"/>
      <circle cx="51" cy="48" r="1.4" fill="#FDE68A"/>
      <rect x="32" y="61" width="16" height="3.5" rx="1.5" fill="#B84727"/>
</svg>''';

const _dessertTile = r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 80">
<rect width="80" height="80" rx="18" fill="#FCE4EC"/>
      <path d="M40 24 Q42 18 46 16" stroke="#78350F" stroke-width="1.8" fill="none" stroke-linecap="round"/>
      <circle cx="40" cy="25" r="4.2" fill="#E11D48"/>
      <circle cx="38.8" cy="23.8" r="1.2" fill="#FDA4AF"/>
      <path d="M25 38 C25 28 55 28 55 38 Z" fill="#FFFDF9"/>
      <circle cx="33" cy="33" r="1.5" fill="#4ADE80"/>
      <circle cx="47" cy="34" r="1.5" fill="#4ADE80"/>
      <circle cx="40" cy="35" r="1.3" fill="#FBBF24"/>
      <path d="M22 38 H58 C57 49 50 54 40 54 C30 54 23 49 22 38 Z" fill="#F472B6"/>
      <rect x="37.5" y="53" width="5" height="8" fill="#F472B6"/>
      <ellipse cx="40" cy="62" rx="12" ry="3" fill="#EC4899"/>
</svg>''';

const _pantryJar = r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 110 110">
<circle cx="55" cy="55" r="52" fill="#FDE8DF"/>
      <rect x="30" y="34" width="38" height="46" rx="11" fill="#FFFFFF" stroke="#E5D5CC" stroke-width="2.5"/>
      <rect x="34" y="25" width="30" height="9" rx="4" fill="#E2542D"/>
      <rect x="37" y="48" width="24" height="16" rx="6" fill="#FEF3C7"/>
      <circle cx="49" cy="56" r="4" fill="#E2542D"/>
      <path d="M77 52 L72 41 M77 52 L77 39 M77 52 L82 41" stroke="#4D7C0F" stroke-width="3" stroke-linecap="round"/>
      <path d="M70 52 H84 L77 80 Z" fill="#F97316"/>
      <line x1="73" y1="58" x2="78" y2="58" stroke="#C2410C" stroke-width="1.5" stroke-linecap="round"/>
      <line x1="75" y1="65" x2="80" y2="65" stroke="#C2410C" stroke-width="1.5" stroke-linecap="round"/>
</svg>''';

final Map<Art, String> _svgs = {
  Art.chef: _chef,
  Art.pot: _pot,
  Art.potTile: _potTile,
  Art.eggTile: _eggTile,
  Art.snackTile: _snackTile,
  Art.riceTile: _riceTile,
  Art.dessertTile: _dessertTile,
  Art.pantryJar: _pantryJar,
};
