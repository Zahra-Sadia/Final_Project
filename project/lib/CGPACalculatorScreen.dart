import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'loginscreen.dart';

class CGPACalculatorScreen extends StatefulWidget {
  const CGPACalculatorScreen({super.key});

  @override
  State<CGPACalculatorScreen> createState() => _CGPACalculatorScreenState();
}

class _CGPACalculatorScreenState extends State<CGPACalculatorScreen> {
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController creditController = TextEditingController();
  final TextEditingController gradeController = TextEditingController();

  List<Map<String, dynamic>> subjects = [];
  double cgpa = 0.0;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadSubjects();
  }

  //  READ
  Future<void> loadSubjects() async {
    setState(() => isLoading = true);
    try {
      final data = await Supabase.instance.client
          .from('subjects')
          .select()
          .eq('user_id', Supabase.instance.client.auth.currentUser!.id)
          .order('created_at', ascending: true);

      setState(() {
        subjects = List<Map<String, dynamic>>.from(data);
      });
      calculateCGPA();
    } catch (e) {
      showMessage("Error loading subjects: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  //  CREATE
  Future<void> addSubject() async {
    String subject = subjectController.text.trim();
    double credit = double.tryParse(creditController.text) ?? 0;
    double grade = double.tryParse(gradeController.text) ?? 0;

    if (subject.isEmpty || credit <= 0 || grade <= 0) {
      showMessage("Please fill all fields correctly");
      return;
    }

    if (grade > 4.0) {
      showMessage("Grade point cannot exceed 4.0");
      return;
    }

    try {
      final response = await Supabase.instance.client
          .from('subjects')
          .insert({
            'user_id': Supabase.instance.client.auth.currentUser!.id,
            'subject': subject,
            'credit': credit,
            'grade': grade,
          })
          .select()
          .single();

      setState(() {
        subjects.add(response);
      });
      calculateCGPA();

      subjectController.clear();
      creditController.clear();
      gradeController.clear();
    } catch (e) {
      showMessage("Error adding subject: $e");
    }
  }

  //  UPDATE
  Future<void> updateSubject(int index) async {
    final item = subjects[index];

    subjectController.text = item['subject'];
    creditController.text = item['credit'].toString();
    gradeController.text = item['grade'].toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Subject"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectController,
              decoration: const InputDecoration(labelText: "Subject Name"),
            ),
            TextField(
              controller: creditController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Credit Hour"),
            ),
            TextField(
              controller: gradeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Grade Point"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              double newCredit = double.tryParse(creditController.text) ?? 0;
              double newGrade = double.tryParse(gradeController.text) ?? 0;
              String newSubject = subjectController.text.trim();

              if (newGrade > 4.0) {
                showMessage("Grade point cannot exceed 4.0");
                return;
              }

              try {
                await Supabase.instance.client
                    .from('subjects')
                    .update({
                      'subject': newSubject,
                      'credit': newCredit,
                      'grade': newGrade,
                    })
                    .eq('id', item['id']);

                setState(() {
                  subjects[index]['subject'] = newSubject;
                  subjects[index]['credit'] = newCredit;
                  subjects[index]['grade'] = newGrade;
                });
                calculateCGPA();

                subjectController.clear();
                creditController.clear();
                gradeController.clear();

                Navigator.pop(context);
              } catch (e) {
                showMessage("Error updating: $e");
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  //  DELETE
  Future<void> deleteSubject(int index) async {
    try {
      await Supabase.instance.client
          .from('subjects')
          .delete()
          .eq('id', subjects[index]['id']);

      setState(() {
        subjects.removeAt(index);
      });
      calculateCGPA();
    } catch (e) {
      showMessage("Error deleting subject: $e");
    }
  }

  void calculateCGPA() {
    double totalCredits = 0;
    double totalPoints = 0;

    for (var item in subjects) {
      totalCredits += item['credit'];
      totalPoints += item['credit'] * item['grade'];
    }

    setState(() {
      cgpa = totalCredits == 0 ? 0.0 : totalPoints / totalCredits;
    });
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    subjectController.dispose();
    creditController.dispose();
    gradeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student CGPA Calculator"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(187, 237, 71, 207),
        foregroundColor: const Color.fromARGB(248, 0, 0, 23),
      ),
      endDrawer: NavigationDrawer(
        children: [
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text("Settings"),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Profile Page"),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () async {
              await Supabase.instance.client.auth.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images.jpg"),
            fit: BoxFit.cover,
            opacity: 0.4,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  TextField(
                    controller: subjectController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      labelText: "Subject Name",
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: creditController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      labelText: "Credit Hour",
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: gradeController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      labelText: "Grade Point",
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: addSubject,
                    child: const Text("Add Subject"),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "CGPA: ${cgpa.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: subjects.isEmpty
                        ? const Center(child: Text("No subjects added yet"))
                        : ListView.builder(
                            itemCount: subjects.length,
                            itemBuilder: (context, index) {
                              return Card(
                                color: Colors.white.withValues(alpha: 0.7),
                                child: ListTile(
                                  title: Text(subjects[index]['subject']),
                                  subtitle: Text(
                                    "Credit: ${subjects[index]['credit']} | Grade: ${subjects[index]['grade']}",
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      //  Edit button
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Colors.blue,
                                        ),
                                        onPressed: () => updateSubject(index),
                                      ),
                                      //  Delete button
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () => deleteSubject(index),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
