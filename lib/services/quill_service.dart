import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:dart_quill_delta/dart_quill_delta.dart';
import '../models/note.dart';

class QuillService {
  QuillController createControllerFromNote(Note note) {
    final controller = QuillController.basic();

    if (note.hasRichFormatting && note.deltaOperations != null) {
      try {
        final delta = Delta.fromJson(note.deltaOperations!);
        controller.document = Document.fromDelta(delta);
      } catch (e) {
        _loadPlainText(controller, note.content);
      }
    } else if (note.content.isNotEmpty) {
      _loadPlainText(controller, note.content);
    }

    return controller;
  }

  void _loadPlainText(QuillController controller, String text) {
    final document = Document()..insert(0, text);
    controller.document = document;
  }

  String getPlainText(QuillController controller) {
    return controller.document.toPlainText();
  }

  String getDeltaJson(QuillController controller) {
    try {
      final delta = controller.document.toDelta();
      return jsonEncode(delta.toJson());
    } catch (e) {
      return '';
    }
  }

  bool hasListFormatting(QuillController controller) {
    try {
      final ops = controller.document.toDelta().toJson();
      return ops.any((op) {
        if (op['attributes'] == null) return false;
        final attrs = op['attributes'] as Map;
        return attrs.containsKey('list') || attrs.containsKey('ul');
      });
    } catch (e) {
      return false;
    }
  }

  void toggleBulletList(QuillController controller, FocusNode focusNode) {
    focusNode.requestFocus();

    final selection = controller.selection;

    if (controller.document.length == 0) {
      _insertInitialBullet(controller);
      return;
    }

    if (!selection.isValid || selection.isCollapsed) {
      _selectCurrentLine(controller);
    }

    _applyBulletListFormat(controller);
  }

  void _insertInitialBullet(QuillController controller) {
    controller.document.insert(0, '• ');
    controller.updateSelection(
      const TextSelection.collapsed(offset: 2),
      ChangeSource.local,
    );
  }

  void _selectCurrentLine(QuillController controller) {
    final selection = controller.selection;
    final currentPosition = selection.isValid ? selection.start : 0;
    final docLength = controller.document.length;
    final text = controller.document.toPlainText();
    final lines = text.split('\n');

    int startPos = 0;
    for (int i = 0; i < lines.length; i++) {
      final lineStart = startPos;
      final lineEnd = startPos + lines[i].length;

      if (currentPosition >= lineStart && currentPosition <= lineEnd) {
        controller.updateSelection(
          TextSelection(
            baseOffset: lineStart,
            extentOffset: lineEnd < docLength ? lineEnd + 1 : lineEnd,
          ),
          ChangeSource.local,
        );
        break;
      }
      startPos = lineEnd + 1;
    }

    if (!controller.selection.isValid) {
      controller.updateSelection(
        TextSelection(baseOffset: 0, extentOffset: docLength),
        ChangeSource.local,
      );
    }
  }

  void _applyBulletListFormat(QuillController controller) {
    try {
      controller.formatSelection(Attribute.ul);
    } catch (e1) {
      try {
        controller.formatSelection(Attribute.list);
      } catch (e2) {
        _manualBulletInsertion(controller);
      }
    }
  }

  void _manualBulletInsertion(QuillController controller) {
    final text = controller.document.toPlainText();
    final selection = controller.selection;

    if (selection.isValid && text.isNotEmpty) {
      final lines = text.split('\n');
      final bulletedLines = lines
          .map((line) {
            if (line.trim().startsWith('•')) return line;
            return '• $line';
          })
          .join('\n');

      final newDoc = Document()..insert(0, bulletedLines);
      controller.document = newDoc;
    }
  }

  bool isLineFormatted(QuillController controller, int offset) {
    try {
      final delta = controller.document.toDelta();
      final ops = delta.toJson();

      for (var op in ops) {
        if (op['attributes'] != null) {
          final attrs = op['attributes'] as Map;
          if (attrs.containsKey('list') || attrs.containsKey('ul')) {
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
