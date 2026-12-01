import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

part 'src/core.dart';
part 'src/plan_logic.dart';
part 'src/plan_widgets.dart';
part 'src/asset_logic.dart';
part 'src/asset_catalog.dart';
part 'src/asset_widgets.dart';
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
