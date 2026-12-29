import 'package:material_ui/material_ui.dart';

// Same grades as GRADE_MAP in your backend schemas/gpa.py
const List<String> grades = [
  'S',
  'O',
  'A+',
  'A',
  'B+',
  'B',
  'C',
  'D',
  'P',
  'F',
];

// One row of the form = one subject
class CourseRow {
  final TextEditingController name = TextEditingController();
  final TextEditingController credits = TextEditingController();
  String grade = 'A';

  void dispose() {
    name.dispose();
    credits.dispose();
  }
}
