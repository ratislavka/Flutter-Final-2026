import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

enum PhotoPickStatus { picked, cancelled, denied, permanentlyDenied }

typedef PhotoPickResult = ({PhotoPickStatus status, String? path});

class ProfilePhotoService {
  ProfilePhotoService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PhotoPickResult> pickImage(ImageSource source) async {
    final permission = source == ImageSource.camera
        ? Permission.camera
        : Permission.photos;
    var status = await permission.status;
    if (!status.isGranted && !status.isLimited) {
      status = await permission.request();
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return (status: PhotoPickStatus.permanentlyDenied, path: null);
    }
    if (!status.isGranted && !status.isLimited) {
      return (status: PhotoPickStatus.denied, path: null);
    }

    final image = await _picker.pickImage(
      source: source,
      imageQuality: 88,
      maxWidth: 1600,
    );
    if (image == null) {
      return (status: PhotoPickStatus.cancelled, path: null);
    }
    return (status: PhotoPickStatus.picked, path: image.path);
  }

  Future<bool> openSettings() => openAppSettings();
}
