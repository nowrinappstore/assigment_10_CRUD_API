import 'package:flutter/material.dart';
import 'package:m_9/module_10/CRUD/screens/crud.dart';

import 'module_9/UI/task_home_page.dart';


class MyApp extends StatelessWidget{
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(),
      home: Crud(),

    );
  }
}