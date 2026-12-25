import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageStorageException implements Exception {
  const ImageStorageException([this.cause]);

  final Object? cause;

  @override
  String toString() => 'ImageStorageException($cause)';
}

/// Guarda imágenes en `<documentos>/products/` y expone rutas relativas
/// (`products/<archivo>`), el mismo contrato que usa `ProductImageAvatar`.
class LocalImageStorageService {
  LocalImageStorageService({
    Future<Directory> Function()? documentsDirectory,
  }) : _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory;

  static const productsFolder = 'products';

  final Future<Directory> Function() _documentsDirectory;

  /// Escribe a un archivo temporal contiguo y lo renombra, de modo que un
  /// fallo no deja un archivo parcial. Devuelve la ruta relativa.
  Future<String> saveBytes({
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (fileName != p.basename(fileName) || fileName.startsWith('.')) {
      throw const ImageStorageException('Nombre de archivo inválido');
    }

    File? temp;
    try {
      final root = (await _documentsDirectory()).path;
      final folder = Directory(p.join(root, productsFolder));
      await folder.create(recursive: true);

      final target = File(p.join(folder.path, fileName));
      if (target.existsSync()) {
        throw const ImageStorageException('El archivo ya existe');
      }

      temp = File(p.join(folder.path, '.$fileName.tmp'));
      await temp.writeAsBytes(bytes, flush: true);
      final saved = await temp.rename(target.path);

      if (!saved.existsSync() || await saved.length() != bytes.length) {
        await saved.delete();
        throw const ImageStorageException('No se pudo verificar el archivo');
      }
      return p.posix.join(productsFolder, fileName);
    } on ImageStorageException {
      await _deleteQuietly(temp);
      rethrow;
    } on FileSystemException catch (error) {
      await _deleteQuietly(temp);
      throw ImageStorageException(error);
    }
  }

  bool isSafeRelativePath(String relativePath) {
    if (relativePath.isEmpty ||
        relativePath.contains(r'\') ||
        relativePath.contains('..')) {
      return false;
    }
    final parts = p.posix.split(p.posix.normalize(relativePath));
    return parts.length == 2 &&
        parts.first == productsFolder &&
        !p.posix.isAbsolute(relativePath);
  }

  /// `null` si el archivo no existe. Lanza [ImageStorageException] si la ruta
  /// no es una ruta relativa válida dentro de `products/`.
  Future<File?> resolve(String relativePath) async {
    if (!isSafeRelativePath(relativePath)) {
      throw const ImageStorageException('Ruta no válida');
    }
    try {
      final root = (await _documentsDirectory()).path;
      final file = File(p.join(root, relativePath));
      return file.existsSync() ? file : null;
    } on FileSystemException catch (error) {
      throw ImageStorageException(error);
    }
  }

  /// `false` si el archivo ya no existía.
  Future<bool> delete(String relativePath) async {
    final file = await resolve(relativePath);
    if (file == null) return false;
    try {
      await file.delete();
      return true;
    } on FileSystemException catch (error) {
      throw ImageStorageException(error);
    }
  }

  Future<void> _deleteQuietly(File? file) async {
    try {
      if (file != null && file.existsSync()) await file.delete();
    } on FileSystemException {
      return;
    }
  }
}
