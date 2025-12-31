import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart';
import '../models/note.dart';
import '../services/quill_service.dart';
import '../bloc/note_bloc.dart';
import '../bloc/note_event.dart';

class NotePopup extends StatefulWidget {
  final Note? note;
  final VoidCallback? onNoteUpdated;

  const NotePopup({super.key, this.note, this.onNoteUpdated});

  @override
  State<NotePopup> createState() => _NotePopupState();

  static Future<void> show({
    required BuildContext context,
    Note? note,
    VoidCallback? onNoteUpdated,
  }) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Note',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) =>
          NotePopup(note: note, onNoteUpdated: onNoteUpdated),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
        );
      },
    );
  }
}

class _NotePopupState extends State<NotePopup> {
  final QuillService _quillService = QuillService();

  late final TextEditingController _titleController;
  late final QuillController _quillController;

  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  static const double _popupSize = 400.0;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _initializeControllers() {
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _quillController = widget.note != null
        ? _quillService.createControllerFromNote(widget.note!)
        : QuillController.basic();
  }

  void _disposeControllers() {
    _titleController.dispose();
    _quillController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final plainText = _quillService.getPlainText(_quillController);
    final deltaJson = _quillService.getDeltaJson(_quillController);

    if (title.isEmpty && plainText.isEmpty) {
      if (mounted && context.mounted) {
        Navigator.pop(context);
      }
      return;
    }

    final now = DateTime.now();
    final noteType = _quillService.hasListFormatting(_quillController)
        ? 'list'
        : 'text';

    if (mounted && context.mounted) {
      if (widget.note != null) {
        final updatedNote = widget.note!.copyWith(
          type: noteType,
          title: title,
          content: plainText,
          contentDelta: deltaJson,
          updatedAt: now,
        );
        context.read<NoteBloc>().add(UpdateNote(updatedNote));
      } else {
        final newNote = Note(
          type: noteType,
          title: title,
          content: plainText,
          contentDelta: deltaJson,
          createdAt: now,
          updatedAt: now,
        );
        context.read<NoteBloc>().add(AddNote(newNote));
      }
      Navigator.pop(context);
      widget.onNoteUpdated?.call();
    }
  }

  void _toggleBulletList() {
    _quillService.toggleBulletList(_quillController, _focusNode);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Material(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        elevation: 24,
        shadowColor: Colors.black38,
        child: Container(
          width: _popupSize,
          height: _popupSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200, width: 1),
          ),
          child: Column(
            children: [_buildToolbar(), _buildContent(), _buildSaveButton()],
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(
            icon: Icon(Icons.format_list_bulleted, color: Colors.grey.shade700),
            onPressed: _toggleBulletList,
            tooltip: 'Bullet list',
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
            visualDensity: VisualDensity.compact,
            splashRadius: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitleField(),
            const Divider(height: 1, thickness: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: _buildQuillEditor(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.yellow.shade100.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
      child: TextField(
        controller: _titleController,
        decoration: InputDecoration(
          hintText: 'Title',
          hintStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade500,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          isDense: true,
        ),
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          height: 1.3,
          letterSpacing: -0.5,
        ),
        maxLines: null,
      ),
    );
  }

  Widget _buildQuillEditor() {
    return QuillEditor.basic(
      controller: _quillController,
      focusNode: _focusNode,
    );
  }

  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _saveNote,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            backgroundColor: Colors.blue.shade600,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Save',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
