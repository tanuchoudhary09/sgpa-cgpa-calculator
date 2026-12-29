import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'course_row.dart';

// One page used for both tabs. isCgpa is sent through the constructor.
class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key, required this.isCgpa});

  final bool isCgpa;

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  List<CourseRow> courses = [CourseRow()];
  final TextEditingController prevCgpa = TextEditingController();
  final TextEditingController prevCredits = TextEditingController();

  bool isLoading = false;
  Map<String, dynamic>? result; // null = nothing calculated yet

  @override
  void dispose() {
    for (final c in courses) {
      c.dispose();
    }
    prevCgpa.dispose();
    prevCredits.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void addCourse() {
    setState(() {
      courses.add(CourseRow());
    });
  }

  void removeCourse(int index) {
    setState(() {
      courses[index].dispose();
      courses.removeAt(index);
    });
  }

  void resetAll() {
    for (final c in courses) {
      c.dispose();
    }
    setState(() {
      courses = [CourseRow()];
      prevCgpa.clear();
      prevCredits.clear();
      result = null;
    });
  }

  // Checks the fields before calling the API
  bool inputsAreValid() {
    for (final c in courses) {
      final credits = int.tryParse(c.credits.text.trim());
      if (c.name.text.trim().isEmpty || credits == null) {
        showMessage('Fill in the name and credits of every subject');
        return false;
      }
      if (credits < 1 || credits > 10) {
        showMessage('Credits must be between 1 and 10');
        return false;
      }
    }
    if (widget.isCgpa) {
      final cgpa = double.tryParse(prevCgpa.text.trim());
      final credits = int.tryParse(prevCredits.text.trim());
      if (cgpa == null || credits == null) {
        showMessage('Fill in your previous CGPA and previous credits');
        return false;
      }
      if (cgpa < 0 || cgpa > 10 || credits < 1) {
        showMessage('CGPA must be 0 to 10 and previous credits at least 1');
        return false;
      }
    }
    return true;
  }

  Future<void> calculate() async {
    if (!inputsAreValid()) return;

    setState(() {
      isLoading = true;
      result = null;
    });

    // Turn each CourseRow into the JSON shape your CourseInput expects
    final courseList = courses
        .map(
          (c) => {
            'name': c.name.text.trim(),
            'credits': int.parse(c.credits.text.trim()),
            'grade': c.grade,
          },
        )
        .toList();

    final String path;
    final Map<String, dynamic> body;

    if (widget.isCgpa) {
      path = '/gpa/cgpa';
      body = {
        'previous_cgpa': double.parse(prevCgpa.text.trim()),
        'previous_credits': int.parse(prevCredits.text.trim()),
        'current_courses': courseList,
      };
    } else {
      path = '/gpa/sgpa';
      body = {'courses': courseList};
    }

    try {
      final data = await postToApi(path, body);
      if (!mounted) return;
      setState(() {
        result = data;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(e.message);
    } catch (e) {
      if (!mounted) return;
      showMessage('Something went wrong. Please try again.');
    }

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // One subject row: name, credits, grade dropdown, delete button
  Widget buildCourseRow(int index) {
    final course = courses[index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              controller: course.name,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextField(
              controller: course.credits,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Credits',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<String>(
            value: course.grade,
            items: grades
                .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                .toList(),
            onChanged: (String? value) {
              setState(() {
                course.grade = value ?? 'A';
              });
            },
          ),
          if (courses.length > 1)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => removeCourse(index),
            ),
        ],
      ),
    );
  }

  Widget buildResultCard() {
    final data = result!;

    return Card(
      margin: const EdgeInsets.only(top: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              widget.isCgpa ? 'Updated CGPA' : 'SGPA',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${data['gpa']}',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.emoji_events),
              title: Text('${data['verdict']}'),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book),
              title: Text('Total credits: ${data['total_credits']}'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isCgpa) ...[
            Text(
              'Previous record',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: prevCgpa,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Previous CGPA',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: prevCredits,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Previous credits',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          Text(
            widget.isCgpa ? 'Current semester' : 'Subjects',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < courses.length; i++) buildCourseRow(i),
          TextButton.icon(
            onPressed: addCourse,
            icon: const Icon(Icons.add),
            label: const Text('Add subject'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: isLoading ? null : calculate,
                  child: const Text('Calculate'),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(onPressed: resetAll, child: const Text('Reset')),
            ],
          ),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (result != null) buildResultCard(),
        ],
      ),
    );
  }
}
