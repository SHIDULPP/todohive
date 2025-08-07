//database for todo

import 'package:hive_flutter/hive_flutter.dart';

class ToDoDatabase extends HiveObject{
  List toDoList = [];
  

  //hive reference
  final _myBox = Hive.box('mybox');

  //loading first time ever
  void initialData() {
    
  }

  //loading database
  void loadData() {
    toDoList= _myBox.get("TODOLIST");
  }

  //updating database
  void updateData() {
    _myBox.put("TODOLIST", toDoList);
  }

  
}
