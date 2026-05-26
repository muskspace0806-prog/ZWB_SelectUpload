import UIKit

#if canImport(TZImagePickerController)
import TZImagePickerController
#endif

final class ZWBPhotoPicker: NSObject {
    /// 相册选择配置。
    private let configuration: ZWBPhotoSelectConfiguration
    /// 相册选择完成回调。
    private let completion: (Result<[ZWBSelectedResource], Error>) -> Void

    init(
        configuration: ZWBPhotoSelectConfiguration,
        completion: @escaping (Result<[ZWBSelectedResource], Error>) -> Void
    ) {
        self.configuration = configuration
        self.completion = completion
    }

    /// 展示 TZImagePickerController；未安装依赖时返回不支持错误。
    func present(from viewController: UIViewController) {
        #if canImport(TZImagePickerController)
        guard let picker = TZImagePickerController(maxImagesCount: configuration.maxSelectionCount, delegate: nil) else {
            completion(.failure(ZWBSelectUploadError.unsupported("无法初始化相册选择器")))
            return
        }
        picker.allowPickingImage = configuration.allowImage
        picker.allowPickingVideo = configuration.allowVideo
        picker.allowPickingGif = configuration.allowGIF
        picker.allowTakePicture = configuration.showCameraEntry
        picker.allowPickingOriginalPhoto = configuration.allowOriginalPhoto
        picker.didFinishPickingPhotosHandle = { [weak self] photos, assets, isSelectOriginalPhoto in
            let images = photos ?? []
            let resources = images.map { image in
                ZWBSelectedResource(type: .image, image: image)
            }
            self?.completion(.success(resources))
        }
        picker.didFinishPickingVideoHandle = { [weak self] coverImage, asset in
            let resource = ZWBSelectedResource(type: .video, image: coverImage)
            self?.completion(.success([resource]))
        }
        viewController.present(picker, animated: true)
        #else
        completion(.failure(ZWBSelectUploadError.unsupported("请先安装 pod 'TZImagePickerController/Basic' 后使用相册选择")))
        #endif
    }
}
