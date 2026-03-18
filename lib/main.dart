import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:todo_app/bloc/todo_bloc.dart';
import 'package:todo_app/todo_screen.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: await getApplicationDocumentsDirectory(),
  );

  runApp(
    BlocProvider(
      create: (_) => TodoBloc(),
      child: const MaterialApp(
        home: TodoScreen(),
        debugShowCheckedModeBanner: false,
      ),
    ),
  );
}
