import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notesical/screens/note_editor_screen.dart';
import 'screens/home_screen.dart';
import 'bloc/note_bloc.dart';
import 'bloc/note_event.dart';
import 'database/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final bloc = NoteBloc(databaseHelper: DatabaseHelper.instance);
        bloc.add(LoadNotes());
        return bloc;
      },
      child: MaterialApp(
        routes: {'/editor': (context) => const NoteEditorScreen()},
        title: 'Notes',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.yellow),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
