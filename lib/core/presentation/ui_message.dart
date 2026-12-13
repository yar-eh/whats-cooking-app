import 'package:equatable/equatable.dart';

enum UiMessageType { success, info, error }

/// A one-shot message a cubit asks the UI to show (for example a snackbar).
/// Each instance has a unique [id], so repeating the same text still emits a
/// new state and shows again.
///
/// An optional [actionLabel] / [onAction] adds a button to the snackbar
/// (for example "Undo").
class UiMessage extends Equatable {
  UiMessage.success(this.text, {this.actionLabel, this.onAction})
    : type = UiMessageType.success,
      id = _nextId++;
  UiMessage.info(this.text, {this.actionLabel, this.onAction})
    : type = UiMessageType.info,
      id = _nextId++;
  UiMessage.error(this.text, {this.actionLabel, this.onAction})
    : type = UiMessageType.error,
      id = _nextId++;

  static int _nextId = 0;

  final String text;
  final UiMessageType type;
  final int id;
  final String? actionLabel;
  final MessageAction? onAction;

  @override
  List<Object?> get props => [id, text, type];
}

typedef MessageAction = void Function();
