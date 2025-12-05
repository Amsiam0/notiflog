import 'package:isar/isar.dart';

part 'selected_app.g.dart';

@collection
class SelectedApp {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String packageName;
}
