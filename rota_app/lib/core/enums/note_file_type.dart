import '../config/app_config.dart';

enum NoteFileType {
  handwrittenImage(
    label: 'Handwritten Image',
    extensions: AppConfig.allowedImageExtensions,
  ),
  pdfDocument(
    label: 'PDF Document',
    extensions: AppConfig.allowedPdfExtensions,
  );

  final String label;
  final List<String> extensions;

  const NoteFileType({required this.label, required this.extensions});

  bool get requiresPdfRendering => this == NoteFileType.pdfDocument;
  String get key => name;
  static NoteFileType? fromExtension(String extension) {
    final String trimmed = extension.trim().toLowerCase();
    final String normalized = trimmed.startsWith('.')
        ? trimmed.substring(1)
        : trimmed;
    if (normalized.isEmpty) {
      return null;
    }
    for (final NoteFileType type in NoteFileType.values) {
      if (type.extensions.contains(normalized)) {
        return type;
      }
    }
    return null;
  }

  static NoteFileType fromKey(String key) {
    return NoteFileType.values.firstWhere(
      (NoteFileType type) => type.name == key,
      orElse: () => NoteFileType.handwrittenImage,
    );
  }
}
