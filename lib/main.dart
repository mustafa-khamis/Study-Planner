import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // STATIC: Root application configuration and theme.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: App bar.
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: false,
      ),
      // STATIC: Main content block.
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATIC: Study goals heading.
            Text(
              'Study Goals',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            // STATIC: Hard-coded goal cards.
            Card(
              child: ListTile(
                leading: Icon(Icons.calculate),
                title: Text('Mathematics'),
                subtitle: Text('5 hours'),
              ),
            ),
            Card(
              child: ListTile(
                leading: Icon(Icons.science),
                title: Text('Physics'),
                subtitle: Text('3 hours'),
              ),
            ),
            Card(
              child: ListTile(
                leading: Icon(Icons.computer),
                title: Text('Programming'),
                subtitle: Text('4 hours'),
              ),
            ),
          ],
        ),
      ),
      // STATIC: Non-functional floating action button.
      floatingActionButton: const FloatingActionButton(
        onPressed: null,
        tooltip: 'Add study goal',
        child: Icon(Icons.add),
      ),
    );
  }
}
