import 'package:flutter_bloc/flutter_bloc.dart';
import 'note_event.dart';
import 'note_state.dart';
import '../database/database_helper.dart';

class NoteBloc extends Bloc<NoteEvent, NoteState> {
  final DatabaseHelper databaseHelper;

  NoteBloc({required this.databaseHelper}) : super(NoteInitial()) {
    on<LoadNotes>(_onLoadNotes);
    on<AddNote>(_onAddNote);
    on<UpdateNote>(_onUpdateNote);
    on<DeleteNote>(_onDeleteNote);
  }

  Future<void> _onLoadNotes(LoadNotes event, Emitter<NoteState> emit) async {
    emit(NoteLoading());
    try {
      final notes = await databaseHelper.getAllNotes();
      emit(NoteLoaded(notes));
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onAddNote(AddNote event, Emitter<NoteState> emit) async {
    try {
      await databaseHelper.insertNote(event.note);
      add(LoadNotes());
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onUpdateNote(UpdateNote event, Emitter<NoteState> emit) async {
    try {
      await databaseHelper.updateNote(event.note);
      add(LoadNotes());
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onDeleteNote(DeleteNote event, Emitter<NoteState> emit) async {
    try {
      await databaseHelper.deleteNote(event.id);
      add(LoadNotes());
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }
}
