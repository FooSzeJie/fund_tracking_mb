import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

enum ReceiptScanSource { camera, gallery }

/// Structured result extracted on-device from a receipt photo or e-wallet screenshot.
class ReceiptScanResult {
  const ReceiptScanResult({
    this.amount,
    this.candidateAmounts = const [],
    this.currency,
    this.merchantTitle,
    this.date,
    this.suggestedCategoryName,
    this.suggestedPaymentMethodName,
    this.rawText = '',
  });

  final double? amount;
  final List<double> candidateAmounts;
  final String? currency;
  final String? merchantTitle;
  final DateTime? date;
  final String? suggestedCategoryName;
  final String? suggestedPaymentMethodName;
  final String rawText;

  bool get hasAnyField =>
      amount != null ||
      (merchantTitle != null && merchantTitle!.isNotEmpty) ||
      date != null ||
      currency != null;
}

/// Abstract scanner contract so widget tests can inject deterministic results
/// and future engines (e.g. Cloud AI Vision) can plug in without UI changes.
abstract class ReceiptScannerService {
  /// Returns `null` if the user cancels picking/taking a photo.
  Future<ReceiptScanResult?> scanReceipt({
    required ReceiptScanSource source,
    List<String> allowedCurrencies = const [],
  });
}

/// 100% on-device OCR scanner powered by `image_picker` + Google ML Kit.
/// Uses `TextRecognitionScript.chinese`, which recognizes BOTH Chinese
/// (Simplified/Traditional) and Latin/English/Malay/digits in a single pass.
class MlKitReceiptScannerService implements ReceiptScannerService {
  MlKitReceiptScannerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<ReceiptScanResult?> scanReceipt({
    required ReceiptScanSource source,
    List<String> allowedCurrencies = const [],
  }) async {
    final picked = await _picker.pickImage(
      source: source == ReceiptScanSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      imageQuality: 92,
      maxWidth: 2048,
    );
    if (picked == null) return null;

    final recognizer = TextRecognizer(script: TextRecognitionScript.chinese);
    try {
      final inputImage = InputImage.fromFilePath(picked.path);
      final recognized = await recognizer.processImage(inputImage);
      return ReceiptParser.parse(
        recognized.text,
        allowedCurrencies: allowedCurrencies,
      );
    } finally {
      await recognizer.close();
    }
  }
}

final receiptScannerProvider = Provider<ReceiptScannerService>((ref) {
  return MlKitReceiptScannerService();
});

/// Pure-Dart heuristic parser for printed receipts & e-wallet screenshots
/// (Malaysia RM/MYR, SG S$/SGD, China ¥/CNY, Japan ¥/JPY, Thailand ฿/THB, USD, etc.).
abstract final class ReceiptParser {
  static final RegExp _decimalAmountRegex = RegExp(
    r'(?:RM|MYR|SGD|USD|THB|EUR|GBP|JPY|CNY|RMB|HKD|TWD|AUD|KRW|IDR|S\$|US\$|HK\$|NT\$|A\$|CN¥|Rp\.?|\$|€|£|¥|￥|฿|₩|元)?\s*-?\s*(\d{1,3}(?:,\d{3})*\.\d{2}|\d+\.\d{2})(?!\d)',
    caseSensitive: false,
  );

  static final RegExp _integerAmountRegex = RegExp(
    r'(?:JPY|KRW|IDR|VND|¥|￥|₩|Rp\.?)\s*-?\s*(\d{1,3}(?:,\d{3})+|\d{2,7})(?!\d)',
    caseSensitive: false,
  );

  static final RegExp _isoDateRegex = RegExp(
    r'\b(20[2-3]\d)[/\-\.](\d{1,2})[/\-\.](\d{1,2})\b',
  );

  static final RegExp _chineseDateRegex = RegExp(
    r'(20[2-3]\d)\s*年\s*(\d{1,2})\s*月\s*(\d{1,2})\s*日?',
  );

  static final RegExp _dmyDateRegex = RegExp(
    r'\b(\d{1,2})[/\-\.](\d{1,2})[/\-\.](20[2-3]\d|\d{2})\b',
  );

  static final RegExp _namedMonthDateRegex = RegExp(
    r'\b(\d{1,2})\s+(jan|feb|mar|apr|may|jun|jul|aug|sep|sept|oct|nov|dec)[a-z]*[\s,]+(20[2-3]\d)\b',
    caseSensitive: false,
  );

  static final RegExp _monthFirstDateRegex = RegExp(
    r'\b(jan|feb|mar|apr|may|jun|jul|aug|sep|sept|oct|nov|dec)[a-z]*\s+(\d{1,2})[\s,]+(20[2-3]\d)\b',
    caseSensitive: false,
  );

  static const Map<String, int> _monthMap = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'sept': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  static const List<String> _strongTotalKeywords = [
    'grand total',
    'net total',
    'total payable',
    'amount due',
    'total due',
    'total amount',
    'amount paid',
    'you paid',
    'total paid',
    'payment amount',
    'paid amount',
    'jumlah besar',
    '实付',
    '实付款',
    '应付',
    '应付款',
    '总计',
    '合计',
    '实收',
    '支付金额',
    '消费金额',
    '实付金额',
  ];

  static const List<String> _generalTotalKeywords = [
    'total',
    'jumlah',
    'bayaran',
    'payable',
    'paid',
    'amount',
    '总价',
    '总额',
  ];

  static const List<String> _subtotalKeywords = [
    'subtotal',
    'sub-total',
    'sub total',
    '小计',
  ];

  static const List<String> _negativeKeywords = [
    'change',
    'baki',
    '找零',
    'rounding',
    'round adj',
    'sst',
    'gst',
    'vat',
    'tax',
    'service charge',
    'svc chg',
    'discount',
    'rebate',
    'voucher',
    'promo',
    '优惠',
    '折扣',
    '立减',
    'cash tendered',
    'tendered',
    'cash received',
  ];

  static const List<String> _balanceKeywords = [
    'balance',
    'wallet balance',
    'available balance',
    'remaining balance',
    'points',
    'reward',
    '余额',
    '积分',
  ];

  static const List<String> _ignoredTitlePatterns = [
    'tax invoice',
    'official receipt',
    'sales receipt',
    'receipt',
    'invoice',
    'welcome',
    'thank you',
    'payment successful',
    'transaction successful',
    'paid successfully',
    'transfer successful',
    'payment details',
    'transaction details',
    'e-receipt',
    'duplicate copy',
    'customer copy',
    'merchant copy',
    'gst reg',
    'sst reg',
    'reg no',
    'co. reg',
    'tel:',
    'phone:',
    'date:',
    'time:',
    'order #',
    'order no',
    'ref no',
    'trans id',
    '收据',
    '电子小票',
    '消费小票',
    '结账单',
    '账单详情',
    '支付成功',
    '交易成功',
    '欢迎光临',
    '谢谢惠顾',
  ];

  static ReceiptScanResult parse(
    String rawText, {
    List<String> allowedCurrencies = const [],
  }) {
    final lines = rawText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.isEmpty) {
      return ReceiptScanResult(rawText: rawText);
    }

    final currency = _detectCurrency(rawText, allowedCurrencies);
    final candidates = _extractCandidateAmounts(lines, currency);
    final bestAmount = candidates.isNotEmpty ? candidates.first : null;
    final date = _extractDate(lines);
    final merchantTitle = _extractMerchantTitle(lines);
    final suggestedCategory = _suggestCategory(rawText);
    final suggestedPayment = _suggestPaymentMethod(rawText);

    return ReceiptScanResult(
      amount: bestAmount,
      candidateAmounts: candidates,
      currency: currency,
      merchantTitle: merchantTitle,
      date: date,
      suggestedCategoryName: suggestedCategory,
      suggestedPaymentMethodName: suggestedPayment,
      rawText: rawText,
    );
  }

  static String? _detectCurrency(
    String text,
    List<String> allowedCurrencies,
  ) {
    final normalizedAllowed =
        allowedCurrencies.map((c) => c.trim().toUpperCase()).toSet();

    bool isAllowed(String code) =>
        normalizedAllowed.isEmpty || normalizedAllowed.contains(code);

    final hasChineseChars = RegExp(r'[\u4E00-\u9FFF]').hasMatch(text);
    final hasJapaneseChars = RegExp(r'[\u3040-\u30FF]|円').hasMatch(text);

    final rules = <(String, RegExp)>[
      ('MYR', RegExp(r'(?:\bRM\b|RM\s?\d|\bMYR\b)', caseSensitive: false)),
      ('SGD', RegExp(r'(?:S\$|SG\$|\bSGD\b)', caseSensitive: false)),
      ('THB', RegExp(r'(?:฿|\bTHB\b)', caseSensitive: false)),
      ('EUR', RegExp(r'(?:€|\bEUR\b)', caseSensitive: false)),
      ('GBP', RegExp(r'(?:£|\bGBP\b)', caseSensitive: false)),
      ('CNY', RegExp(r'(?:CN¥|\bCNY\b|\bRMB\b|人民币|元\s*$)', caseSensitive: false)),
      if (hasChineseChars && !hasJapaneseChars)
        ('CNY', RegExp(r'[¥￥]\s?\d')),
      ('JPY', RegExp(r'(?:\bJPY\b|円|¥|￥)', caseSensitive: false)),
      ('HKD', RegExp(r'(?:HK\$|\bHKD\b)', caseSensitive: false)),
      ('TWD', RegExp(r'(?:NT\$|\bTWD\b)', caseSensitive: false)),
      ('AUD', RegExp(r'(?:A\$|\bAUD\b)', caseSensitive: false)),
      ('KRW', RegExp(r'(?:₩|\bKRW\b)', caseSensitive: false)),
      ('IDR', RegExp(r'(?:\bRp\.?\s?\d|\bIDR\b)', caseSensitive: false)),
      ('USD', RegExp(r'(?:\bUSD\b|US\$|\$\s?\d)', caseSensitive: false)),
    ];

    for (final (code, pattern) in rules) {
      if (isAllowed(code) && pattern.hasMatch(text)) {
        return code;
      }
    }
    return null;
  }

  static String? _suggestCategory(String rawText) {
    final lower = rawText.toLowerCase();
    const rules = <(String, List<String>)>[
      (
        'Food & Beverage',
        [
          'kopi',
          'cafe',
          'coffee',
          'tea',
          'boba',
          'starbucks',
          'zus',
          'tealive',
          'chagee',
          'mcdonald',
          'kfc',
          'familymart',
          'restaurant',
          'restoran',
          'bistro',
          'bakery',
          'nasi',
          'ramen',
          'sushi',
          'dim sum',
          'hotpot',
          'hai di lao',
          'haidilao',
          'foodpanda',
          'grabfood',
          '餐',
          '茶',
          '咖啡',
          '饭',
          '面',
          '火锅',
          '奶茶',
          '烧烤',
          '面包',
          '海底捞',
          '美团',
        ],
      ),
      (
        'Transport',
        [
          'grab',
          'uber',
          'taxi',
          'mrt',
          'lrt',
          'ktm',
          'rapidkl',
          'petronas',
          'shell',
          'petron',
          'caltex',
          'bhp',
          'toll',
          'parking',
          'parkir',
          'airasia',
          'malaysia airlines',
          'flight',
          '滴滴',
          '打车',
          '地铁',
          '高铁',
          '铁路',
          '停车',
          '加油',
        ],
      ),
      (
        'Network Fee',
        [
          'unifi',
          'maxis',
          'celcom',
          'digi',
          'umobile',
          'u mobile',
          'yes 5g',
          'redone',
          'time fibre',
          'hotlink',
          '话费',
          '宽带',
          '流量',
          '中国移动',
          '中国联通',
          '中国电信',
        ],
      ),
      (
        'Bills',
        [
          'tnb',
          'tenaga nasional',
          'syabas',
          'air selangor',
          'indah water',
          'water bill',
          'electric',
          'utility',
          'rent',
          '水费',
          '电费',
          '燃气',
          '物业',
          '房租',
        ],
      ),
      (
        'Game',
        [
          'steam',
          'playstation',
          'nintendo',
          'xbox',
          'garena',
          'riot games',
          'codashop',
          '游戏',
          '点券',
        ],
      ),
      (
        'Item',
        [
          'shopee',
          'lazada',
          'uniqlo',
          'mr diy',
          'mr.diy',
          'daiso',
          'ikea',
          'watsons',
          'guardian',
          'aeon',
          'lotus',
          'jaya grocer',
          'village grocer',
          '99 speedmart',
          '7-eleven',
          '超市',
          '百货',
          '便利店',
          '淘宝',
          '京东',
          '拼多多',
        ],
      ),
    ];

    for (final (categoryName, keywords) in rules) {
      for (final keyword in keywords) {
        if (lower.contains(keyword)) return categoryName;
      }
    }
    return null;
  }

  static String? _suggestPaymentMethod(String rawText) {
    final lower = rawText.toLowerCase();
    const rules = <(String, List<String>)>[
      (
        'TNG',
        [
          "touch 'n go",
          'touch n go',
          'tng ewallet',
          'tng digital',
          'duitnow qr',
          'wallet balance',
        ],
      ),
      (
        'Credit Card',
        [
          'visa',
          'mastercard',
          'amex',
          'credit card',
          'contactless',
          'paywave',
          '信用卡',
        ],
      ),
      (
        'Debit Card',
        [
          'mydebit',
          'debit card',
          'debit',
          '借记卡',
          '储蓄卡',
        ],
      ),
      (
        'Cash',
        [
          'cash tendered',
          'cash received',
          'tunai',
          'baki',
          '现金',
          '找零',
        ],
      ),
    ];

    for (final (methodName, keywords) in rules) {
      for (final keyword in keywords) {
        if (lower.contains(keyword)) return methodName;
      }
    }
    return null;
  }

  static List<double> _extractCandidateAmounts(
    List<String> lines,
    String? detectedCurrency,
  ) {
    final scored = <double, int>{};
    final isZeroDecimal = const {'JPY', 'KRW', 'IDR', 'VND'}
        .contains(detectedCurrency?.toUpperCase());

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final lower = line.toLowerCase();
      final prevLower = i > 0 ? lines[i - 1].toLowerCase() : '';

      final matches = _decimalAmountRegex.allMatches(line).toList();
      final rawValues = <double>[];

      for (final m in matches) {
        final rawNum = m.group(1)?.replaceAll(',', '');
        final val = double.tryParse(rawNum ?? '');
        if (val != null && val > 0 && val <= 999999.99) {
          rawValues.add(double.parse(val.toStringAsFixed(2)));
        }
      }

      if (rawValues.isEmpty && isZeroDecimal) {
        for (final m in _integerAmountRegex.allMatches(line)) {
          final rawNum = m.group(1)?.replaceAll(',', '');
          final val = double.tryParse(rawNum ?? '');
          if (val != null && val >= 10 && val <= 9999999) {
            rawValues.add(val);
          }
        }
      }

      if (rawValues.isEmpty) continue;

      var lineScore = 0;
      if (_containsAny(lower, _strongTotalKeywords)) {
        lineScore += 110;
      } else if (_containsWordTotal(lower)) {
        lineScore += 75;
      } else if (_containsAny(prevLower, _strongTotalKeywords)) {
        lineScore += 95;
      } else if (_containsWordTotal(prevLower) &&
          !_decimalAmountRegex.hasMatch(lines[i - 1])) {
        lineScore += 65;
      }

      if (_containsAny(lower, _subtotalKeywords)) {
        lineScore -= 35;
      }
      if (_containsAny(lower, _negativeKeywords)) {
        lineScore -= 65;
      }
      if (_containsAny(lower, _balanceKeywords)) {
        lineScore -= 85;
      }

      if (lines.length >= 4 && i >= (lines.length * 0.4).floor()) {
        lineScore += 15;
      }

      for (var j = 0; j < rawValues.length; j++) {
        final val = rawValues[j];
        final rightBonus = j == rawValues.length - 1 ? 8 : 0;
        final totalScore = lineScore + rightBonus;
        final existing = scored[val];
        if (existing == null || totalScore > existing) {
          scored[val] = totalScore;
        }
      }
    }

    if (scored.isEmpty) return const [];

    final entries = scored.entries.toList()
      ..sort((a, b) {
        final scoreCmp = b.value.compareTo(a.value);
        if (scoreCmp != 0) return scoreCmp;
        return b.key.compareTo(a.key);
      });

    return entries.take(4).map((e) => e.key).toList();
  }

  static bool _containsAny(String text, List<String> keywords) {
    for (final k in keywords) {
      if (text.contains(k)) return true;
    }
    return false;
  }

  static bool _containsWordTotal(String lower) {
    if (_containsAny(lower, _subtotalKeywords)) return false;
    for (final k in _generalTotalKeywords) {
      if (RegExp(r'[\u4E00-\u9FFF]').hasMatch(k)) {
        if (lower.contains(k)) return true;
      } else if (RegExp(r'\b' + RegExp.escape(k) + r'\b').hasMatch(lower)) {
        return true;
      }
    }
    return false;
  }

  static DateTime? _extractDate(List<String> lines) {
    final now = DateTime.now();
    final maxAllowed = now.add(const Duration(days: 2));

    DateTime? validate(int year, int month, int day) {
      if (year < 2020 || year > now.year + 1) return null;
      if (month < 1 || month > 12 || day < 1 || day > 31) return null;
      final candidate = DateTime(year, month, day);
      if (candidate.year != year ||
          candidate.month != month ||
          candidate.day != day) {
        return null;
      }
      if (candidate.isAfter(maxAllowed)) return null;
      return candidate;
    }

    for (final line in lines) {
      final zh = _chineseDateRegex.firstMatch(line);
      if (zh != null) {
        final parsed = validate(
          int.parse(zh.group(1)!),
          int.parse(zh.group(2)!),
          int.parse(zh.group(3)!),
        );
        if (parsed != null) return parsed;
      }

      final iso = _isoDateRegex.firstMatch(line);
      if (iso != null) {
        final parsed = validate(
          int.parse(iso.group(1)!),
          int.parse(iso.group(2)!),
          int.parse(iso.group(3)!),
        );
        if (parsed != null) return parsed;
      }

      final named = _namedMonthDateRegex.firstMatch(line);
      if (named != null) {
        final m = _monthMap[named.group(2)!.toLowerCase()];
        if (m != null) {
          final parsed = validate(
            int.parse(named.group(3)!),
            m,
            int.parse(named.group(1)!),
          );
          if (parsed != null) return parsed;
        }
      }

      final monthFirst = _monthFirstDateRegex.firstMatch(line);
      if (monthFirst != null) {
        final m = _monthMap[monthFirst.group(1)!.toLowerCase()];
        if (m != null) {
          final parsed = validate(
            int.parse(monthFirst.group(3)!),
            m,
            int.parse(monthFirst.group(2)!),
          );
          if (parsed != null) return parsed;
        }
      }

      final dmy = _dmyDateRegex.firstMatch(line);
      if (dmy != null) {
        final p1 = int.parse(dmy.group(1)!);
        final p2 = int.parse(dmy.group(2)!);
        var year = int.parse(dmy.group(3)!);
        if (year < 100) year += 2000;
        final parsed = p2 > 12 ? validate(year, p1, p2) : validate(year, p2, p1);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static String? _extractMerchantTitle(List<String> lines) {
    final limit = lines.length < 6 ? lines.length : 6;
    for (var i = 0; i < limit; i++) {
      final cleaned = lines[i].replaceAll(RegExp(r'\s+'), ' ').trim();
      if (cleaned.length < 2 || cleaned.length > 60) continue;
      final lower = cleaned.toLowerCase();
      if (_containsAny(lower, _ignoredTitlePatterns)) continue;
      if (_decimalAmountRegex.hasMatch(cleaned)) continue;
      if (_isoDateRegex.hasMatch(cleaned) ||
          _dmyDateRegex.hasMatch(cleaned) ||
          _chineseDateRegex.hasMatch(cleaned)) {
        continue;
      }
      final letterCount =
          RegExp(r'[A-Za-z\u4E00-\u9FFF]').allMatches(cleaned).length;
      if (letterCount < 2) continue;
      return cleaned;
    }
    return null;
  }
}
