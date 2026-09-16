import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension NumExtensions on num {
  String get asCurrency => NumberFormat.currency(symbol: '₹', decimalDigits: 2).format(this);
  String get asCurrencyCompact => NumberFormat.compactCurrency(symbol: '₹', decimalDigits: 1).format(this);
  String get asCompact => NumberFormat.compact().format(this);
  String get asPercentage => '${this.toStringAsFixed(1)}%';
  
  Duration get milliseconds => Duration(milliseconds: toInt());
  Duration get seconds => Duration(seconds: toInt());
  
  SizedBox get verticalSpace => SizedBox(height: toDouble());
  SizedBox get horizontalSpace => SizedBox(width: toDouble());
}
