import 'package:christone/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension NumExtensions on num {
  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  );
  static final NumberFormat _inrWithPaise = NumberFormat.currency(
    locale: 'en_IN',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );
  static final NumberFormat _inrCompact = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 1,
  );

  /// ₹1,23,456 — whole rupees with Indian grouping (paise shown only when
  /// the value has a fractional part).
  String get asCurrency {
    final hasFraction = this % 1 != 0;
    return (hasFraction ? _inrWithPaise : _inr).format(this);
  }

  /// ₹1,23,456.50 — always two decimals.
  String get asCurrencyPrecise => _inrWithPaise.format(this);

  /// ₹1.2L / ₹12K — compact form for tight spaces.
  String get asCurrencyCompact => _inrCompact.format(this);

  String get asCompact => NumberFormat.compact().format(this);
  String get asPercentage => '${toStringAsFixed(1)}%';

  Duration get milliseconds => Duration(milliseconds: toInt());
  Duration get seconds => Duration(seconds: toInt());

  SizedBox get verticalSpace => SizedBox(height: toDouble());
  SizedBox get horizontalSpace => SizedBox(width: toDouble());
}
