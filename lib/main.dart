import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

part 'src/core.dart';
part 'src/finance_logic.dart';
part 'src/csv_logic.dart';
part 'src/csv_widgets.dart';
part 'src/booking_widgets.dart';
part 'src/app.dart';
part 'src/models.dart';
part 'src/demo_data.dart';
part 'src/workspace.dart';
part 'src/settings_widgets.dart';

void main() => runApp(const AchtPlus());
