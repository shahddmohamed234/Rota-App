import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../config/app_config.dart';
import '../enums/note_file_type.dart';
import '../error/exceptions.dart';

/// Immutable metadata carrier for a validated note source file.
class PickedNoteFile {
  final String filePath;
  final String fileName;
  final String extension;
  final int fileSizeBytes;
  final NoteFileType fileType;

  /// Creates a [PickedNoteFile] descriptor.
  const PickedNoteFile({
    required this.filePath,
    required this.fileName,
    required this.extension,
    required this.fileSizeBytes,
    required this.fileType,
  });

  /// File size expressed in megabytes.
  double get fileSizeMB => fileSizeBytes / (1024 * 1024);
}

/// Acquires handwritten images (Camera/Gallery) and PDF documents from the
/// device while enforcing Rule 2 (JPG/JPEG/PNG/PDF only and <= 20 MB) and
/// persisting accepted files into permanent app storage.
class FilePickerService {
  final ImagePicker _imagePicker;
  final Future<Directory> Function() _documentsDirectoryProvider;

  /// Creates a [FilePickerService] with optional injectable collaborators.
  FilePickerService({
    ImagePicker? imagePicker,
    Future<Directory> Function()? documentsDirectoryProvider,
  }) : _imagePicker = imagePicker ?? ImagePicker(),
       _documentsDirectoryProvider =
           documentsDirectoryProvider ?? getApplicationDocumentsDirectory;

  /// Captures a handwritten note photo from the device camera.
  Future<PickedNoteFile?> pickImageFromCamera() async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 92,
      );
      if (picked == null) {
        return null;
      }
      return await _validateAndPersistFile(
        sourcePath: picked.path,
        fileName: picked.name,
      );
    } on RotaAppException {
      rethrow;
    } catch (error) {
      throw LocalCacheException('Failed to capture image from camera: $error');
    }
  }

  /// Selects a handwritten note image from the device photo gallery.
  Future<PickedNoteFile?> pickImageFromGallery() async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (picked == null) {
        return null;
      }
      return await _validateAndPersistFile(
        sourcePath: picked.path,
        fileName: picked.name,
      );
    } on RotaAppException {
      rethrow;
    } catch (error) {
      throw LocalCacheException('Failed to pick image from gallery: $error');
    }
  }

  /// Selects a PDF document or image file from device storage.
  Future<PickedNoteFile?> pickDocumentOrImageFile() async {
    try {
      final List<PlatformFile> files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: AppConfig.allAllowedExtensions,
      );
      if (files.isEmpty) {
        return null;
      }
      final PlatformFile selected = files.first;
      final String? sourcePath = selected.path;
      if (sourcePath == null || sourcePath.isEmpty) {
        throw const LocalCacheException(
          'Selected file does not have a readable local path.',
        );
      }
      return await _validateAndPersistFile(
        sourcePath: sourcePath,
        fileName: selected.name,
      );
    } on RotaAppException {
      rethrow;
    } catch (error) {
      throw LocalCacheException('Failed to pick document or image: $error');
    }
  }

  /// Validates [fileName] extension and [fileSizeBytes] against Rule 2.
  ///
  /// Throws [UnsupportedFileFormatException] for disallowed extensions and
  /// [FileSizeLimitExceededException] when size is <= 0 or exceeds 20 MB.
  PickedNoteFile validateAndBuildPickedFile({
    required String filePath,
    required String fileName,
    required int fileSizeBytes,
  }) {
    final String extension = _extractExtension(
      fileName: fileName,
      filePath: filePath,
    );
    final NoteFileType fileType = _resolveFileType(extension);

    if (!AppConfig.isBytesWithinLimit(fileSizeBytes)) {
      throw FileSizeLimitExceededException(
        'File exceeds the ${AppConfig.maxUploadFileSizeMB.toStringAsFixed(0)} MB maximum upload limit.',
        actualBytes: fileSizeBytes,
      );
    }

    return PickedNoteFile(
      filePath: filePath,
      fileName: fileName,
      extension: extension,
      fileSizeBytes: fileSizeBytes,
      fileType: fileType,
    );
  }

  Future<PickedNoteFile> _validateAndPersistFile({
    required String sourcePath,
    required String fileName,
  }) async {
    final File sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw const LocalCacheException('Selected file no longer exists on disk.');
    }

    final int byteLength = sourceFile.lengthSync();
    final PickedNoteFile validated = validateAndBuildPickedFile(
      filePath: sourcePath,
      fileName: fileName,
      fileSizeBytes: byteLength,
    );

    final String permanentPath = await _copyToPermanentStorage(
      sourceFile: sourceFile,
      fileName: validated.fileName,
      extension: validated.extension,
    );

    return PickedNoteFile(
      filePath: permanentPath,
      fileName: validated.fileName,
      extension: validated.extension,
      fileSizeBytes: validated.fileSizeBytes,
      fileType: validated.fileType,
    );
  }

  Future<String> _copyToPermanentStorage({
    required File sourceFile,
    required String fileName,
    required String extension,
  }) async {
    final Directory docsDir = await _documentsDirectoryProvider();
    final Directory notesStorageDir = Directory(
      '${docsDir.path}${Platform.pathSeparator}rota_notes',
    );
    if (!await notesStorageDir.exists()) {
      await notesStorageDir.create(recursive: true);
    }

    final String safeBaseName = fileName
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    final int timestamp = DateTime.now().microsecondsSinceEpoch;
    final String targetName = safeBaseName.isEmpty
        ? 'note_$timestamp.$extension'
        : '${timestamp}_$safeBaseName';
    final String destinationPath =
        '${notesStorageDir.path}${Platform.pathSeparator}$targetName';

    final File copiedFile = await sourceFile.copy(destinationPath);
    return copiedFile.path;
  }

  String _extractExtension({
    required String fileName,
    required String filePath,
  }) {
    final String candidate = fileName.contains('.') ? fileName : filePath;
    final int dotIndex = candidate.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == candidate.length - 1) {
      return '';
    }
    return candidate.substring(dotIndex + 1).trim().toLowerCase();
  }

  NoteFileType _resolveFileType(String extension) {
    if (AppConfig.allowedPdfExtensions.contains(extension)) {
      return NoteFileType.pdfDocument;
    }
    if (AppConfig.allowedImageExtensions.contains(extension)) {
      return NoteFileType.handwrittenImage;
    }
    throw UnsupportedFileFormatException(
      'Unsupported file format ".$extension". Allowed formats: JPG, JPEG, PNG, PDF.',
      extension: extension,
    );
  }
}
