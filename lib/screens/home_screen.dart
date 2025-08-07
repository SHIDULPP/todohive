import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:todohive/database/constants.dart';
import 'package:todohive/database/database.dart';
import 'package:todohive/database/notifiers.dart';
import 'package:todohive/screens/todoTile.dart';
import 'package:shared_preferences/shared_preferences.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  //reference to the box
  final _myBox = Hive.box('mybox');

  ToDoDatabase db = ToDoDatabase();

  final _controllerfornewtask = TextEditingController();

  @override
  void initState() {
    if (_myBox.get("TODOLIST") == null) {
      //db.initialData();
      
    } else {
      db.loadData();
    }

    super.initState();
  }

  bool? get value => null;

  //check box was taped
  void checkBoxchanged(bool? value, int index) {
    setState(() {
      db.toDoList[index][1] = !db.toDoList[index][1];
    });
    db.updateData();
  }

  //delete task

  void deleteTask(int index) {
    setState(() {
      db.toDoList.removeAt(index);
    });
    db.updateData();
  }

  //delete all task
  void deleteAll(){
    setState(() {
      db.toDoList.clear();
    });
    db.updateData();
  }

  //add task onpressed

  Future<void> _showMyDilog() async {
    return showAdaptiveDialog<void>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
              // backgroundColor: Colors.amber[200],
              // ignore: sized_box_for_whitespace
              content: Container(
                height: 152,
                width: 300,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const Row(
                      children: [
                        Text(
                          'Add tasks',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    TextField(
                      controller: _controllerfornewtask,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'What do you wanna do',
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                            onPressed: Navigator.of(context).pop,
                            child: const Text('Cancel')),
                        const SizedBox(
                          width: 20,
                        ),
                        TextButton(
                            onPressed: () {
                              setState(() {
                                db.toDoList
                                    .add([_controllerfornewtask.text, false]);
                              });

                              Navigator.of(context).pop();
                              _controllerfornewtask.clear();
                              db.updateData();
                            },
                            child: const Text('Add task'))
                      ],
                    )
                  ],
                ),
              ));
        });
  }

  //adding new tasks

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      // backgroundColor: Colors.teal[100],
      appBar: AppBar(
        elevation: 0,
        // backgroundColor: const Color.fromARGB(255, 59, 72, 71),
        title: const Text('TO DO'),
        centerTitle: true,
        actions: [
          IconButton(onPressed: deleteAll, 
          icon: Icon(Icons.delete)),
          IconButton(
            onPressed: () async {
              isDarkNotifier.value = !isDarkNotifier.value;
              final SharedPreferences prefs =
                  await SharedPreferences.getInstance();
              await prefs.setBool(Kconstant.isThemeKey, isDarkNotifier.value);
              
            },
            icon: ValueListenableBuilder(
              valueListenable: isDarkNotifier,
              builder: (context, isDarkMode, child) {
                return Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode);
              },
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: db.toDoList.length,
        itemBuilder: (context, index) {
          return ToDo(
            taskName: db.toDoList[index][0],
            taskcompleted: db.toDoList[index][1],
            onChanged: (p0) => checkBoxchanged(value, index),
            deleteFunction: (context) => deleteTask(index),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showMyDilog();
        },
        // backgroundColor: Colors.yellow[300],
        child: const Icon(Icons.add),
      ),
    );
  }
}
