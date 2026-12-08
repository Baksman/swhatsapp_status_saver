import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<Directory> importedMediaDirectory() async {
  final documentsDirectory = await getApplicationDocumentsDirectory();
  return Directory('${documentsDirectory.path}/imported_statuses')
      .create(recursive: true);
}
