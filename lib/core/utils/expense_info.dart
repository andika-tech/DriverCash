import 'package:flutter/material.dart';

import '../../data/models/enums.dart';

IconData ikonKategori(ExpenseCategory k) => switch (k) {
      ExpenseCategory.fuel => Icons.local_gas_station_rounded,
      ExpenseCategory.parking => Icons.local_parking_rounded,
      ExpenseCategory.food => Icons.restaurant_rounded,
      ExpenseCategory.maintenance => Icons.build_rounded,
      ExpenseCategory.other => Icons.receipt_long_rounded,
    };