import 'package:material_ui/material_ui.dart';

/// Bidirectional registry mapping backend string icon keys & hex colors
/// to Flutter [IconData] and [Color] values.
abstract final class IconColorMapper {
  static const Map<String, IconData> _iconMap = {
    // Seeded system categories
    'restaurant': Icons.restaurant_outlined,
    'shopping_bag': Icons.shopping_bag_outlined,
    'sports_esports': Icons.sports_esports_outlined,
    'wifi': Icons.wifi_outlined,
    'directions_transit': Icons.directions_transit_outlined,
    'receipt_long': Icons.receipt_long_outlined,
    'category': Icons.category_outlined,

    // Custom category options
    'local_cafe': Icons.local_cafe_outlined,
    'pets': Icons.pets_outlined,
    'fitness_center': Icons.fitness_center_outlined,
    'medical_services': Icons.medical_services_outlined,
    'school': Icons.school_outlined,
    'card_giftcard': Icons.card_giftcard_outlined,
    'movie': Icons.movie_outlined,
    'home': Icons.home_outlined,
    'checkroom': Icons.checkroom_outlined,
    'flight': Icons.flight_outlined,
    'music_note': Icons.music_note_outlined,
    'build': Icons.build_outlined,

    // Seeded & custom payment method icons
    'payments': Icons.payments_outlined,
    'qr_code_scanner': Icons.qr_code_scanner_rounded,
    'credit_card': Icons.credit_card_outlined,
    'credit_score': Icons.credit_score_outlined,
    'more_horiz': Icons.more_horiz_rounded,
    'smartphone': Icons.smartphone_outlined,
    'account_balance': Icons.account_balance_outlined,
    'contactless': Icons.contactless_outlined,
    'shopping_cart': Icons.shopping_cart_outlined,
    'wallet': Icons.account_balance_wallet_outlined,
  };

  static IconData iconFromKey(
    String? key, {
    IconData fallback = Icons.category_outlined,
  }) {
    if (key == null || key.trim().isEmpty) return fallback;
    return _iconMap[key.trim().toLowerCase()] ?? fallback;
  }

  static String keyFromIcon(
    IconData icon, {
    String fallback = 'category',
  }) {
    for (final entry in _iconMap.entries) {
      if (entry.value.codePoint == icon.codePoint) {
        return entry.key;
      }
    }
    return fallback;
  }

  static Color colorFromHex(
    String? hex, {
    Color fallback = const Color(0xFF6B7280),
  }) {
    if (hex == null) return fallback;
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length != 6) return fallback;
    final parsed = int.tryParse('FF$cleaned', radix: 16);
    if (parsed == null) return fallback;
    return Color(parsed);
  }

  static String hexFromColor(Color color) {
    final rgb = color.toARGB32() & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
