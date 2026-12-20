import 'package:flutter/material.dart';
import 'database_helper.dart';

// LOGIC: open the database before running the app
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.initDatabase();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // STATIC: app settings and theme
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "My Study Planner",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // LOGIC: list of goals, every goal is a map (id, subject, hours, done)
  List<Map<String, dynamic>> goals = [];

  // LOGIC: load the saved goals when the screen opens
  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  void loadGoals() async {
    var savedGoals = await DatabaseHelper.getGoals();
    setState(() {
      goals = savedGoals;
    });
  }

  // LOGIC: statistics for the cards
  int get totalHours {
    return goals.fold(0, (sum, goal) => sum + (goal["hours"] as int));
  }

  int get completedGoals {
    return goals.where((goal) => goal["done"] == true).length;
  }

  int get remainingGoals {
    return goals.where((goal) => goal["done"] == false).length;
  }

  // LOGIC: open the add goal screen and wait for the new goal
  void addGoal() async {
    var newGoal = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddGoalScreen(),
      ),
    );

    // LOGIC: if the user pressed back we get null so we do nothing
    if (newGoal == null) {
      return;
    }

    // LOGIC: save it in the database and keep the id it gives us
    int id = await DatabaseHelper.insertGoal(newGoal);
    newGoal["id"] = id;

    setState(() {
      goals.add(newGoal);
    });
  }

  // LOGIC: mark the goal as done or not done
  void toggleGoal(int index) async {
    setState(() {
      goals[index]["done"] = !goals[index]["done"];
    });
    await DatabaseHelper.updateGoal(goals[index]["id"], goals[index]["done"]);
  }

  // LOGIC: delete the goal
  void deleteGoal(int index) async {
    int id = goals[index]["id"];
    setState(() {
      goals.removeAt(index);
    });
    await DatabaseHelper.deleteGoal(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: app bar
      appBar: AppBar(
        title: const Text("My Study Planner"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // STATIC: page content
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATIC: the 3 statistics cards
            Row(
              children: [
                Expanded(
                  child: StatCard(label: "Total hours", value: totalHours),
                ),
                Expanded(
                  child: StatCard(label: "Completed", value: completedGoals),
                ),
                Expanded(
                  child: StatCard(label: "Remaining", value: remainingGoals),
                ),
              ],
            ),
            const SizedBox(
              height: 16,
            ),
            // STATIC: heading
            const Text(
              "Study Goals",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            // STATIC: goals list or a message if there are no goals
            Expanded(
              child: goals.isEmpty
                  ? const Center(
                      child: Text(
                        "No goals yet. Tap + to add one!",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  // CONNECTION: the list is built from the goals data
                  : ListView.builder(
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        var goal = goals[index];
                        bool done = goal["done"];
                        return Card(
                          child: ListTile(
                            // CONNECTION: tapping calls the logic functions
                            onTap: () {
                              toggleGoal(index);
                            },
                            leading: Checkbox(
                              value: done,
                              onChanged: (value) {
                                toggleGoal(index);
                              },
                            ),
                            title: Text(
                              goal["subject"],
                              style: TextStyle(
                                decoration:
                                    done ? TextDecoration.lineThrough : null,
                                color: done ? Colors.grey : null,
                              ),
                            ),
                            subtitle: Text("${goal["hours"]} hours"),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                deleteGoal(index);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      // STATIC: add button, opens the add goal screen
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          addGoal();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC: one card for one statistic, used 3 times
class StatCard extends StatelessWidget {
  final String label;
  final int value;

  const StatCard({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              "$value",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 4,
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  // LOGIC: controllers for the two text fields
  TextEditingController subjectController = TextEditingController();
  TextEditingController hoursController = TextEditingController();

  // LOGIC: error messages, null means there is no error
  String? subjectError;
  String? hoursError;

  // LOGIC: dispose the controllers when the screen is closed
  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  // LOGIC: check the input and send the new goal back
  void saveGoal() {
    String subject = subjectController.text.trim();
    int? hours = int.tryParse(hoursController.text.trim());

    setState(() {
      if (subject.isEmpty) {
        subjectError = "Please enter a subject";
      } else {
        subjectError = null;
      }

      if (hours == null || hours <= 0) {
        hoursError = "Hours must be a number above 0";
      } else {
        hoursError = null;
      }
    });

    if (subjectError != null || hoursError != null) {
      return;
    }

    Navigator.pop(context, {
      "subject": subject,
      "hours": hours,
      "done": false,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: app bar
      appBar: AppBar(
        title: const Text("Add Goal"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // STATIC: the form
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: subjectController,
              decoration: InputDecoration(
                labelText: "Subject",
                errorText: subjectError,
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            TextField(
              controller: hoursController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Hours",
                errorText: hoursError,
              ),
            ),
            const SizedBox(
              height: 24,
            ),
            ElevatedButton(
              onPressed: () {
                saveGoal();
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}
