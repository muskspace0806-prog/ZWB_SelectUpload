import MediaPlayer
import UIKit

final class ZWBMusicPicker: NSObject, MPMediaPickerControllerDelegate {
    /// 是否允许一次选择多个系统 Music 条目。
    private let allowsMultipleSelection: Bool
    /// 系统 Music 选择完成后的结果回调。
    private let completion: (Result<[ZWBSelectedResource], Error>) -> Void

    init(
        allowsMultipleSelection: Bool,
        completion: @escaping (Result<[ZWBSelectedResource], Error>) -> Void
    ) {
        self.allowsMultipleSelection = allowsMultipleSelection
        self.completion = completion
    }

    /// 展示系统 Music 选择器。
    func present(from viewController: UIViewController) {
        let picker = MPMediaPickerController(mediaTypes: .music)
        picker.delegate = self
        picker.allowsPickingMultipleItems = allowsMultipleSelection
        picker.prompt = "选择系统 Music 中的音频"
        viewController.present(picker, animated: true)
    }

    /// 将系统 Music 选中的媒体条目转换成统一资源模型。
    func mediaPicker(_ mediaPicker: MPMediaPickerController, didPickMediaItems mediaItemCollection: MPMediaItemCollection) {
        mediaPicker.dismiss(animated: true)
        let resources = mediaItemCollection.items.map { item in
            ZWBSelectedResource(
                type: .audio,
                localURL: item.assetURL,
                fileName: item.title,
                duration: item.playbackDuration,
                mediaItemTitle: item.title,
                mediaItemArtist: item.artist,
                mediaItemPersistentID: item.persistentID
            )
        }
        completion(.success(resources))
    }

    /// 用户取消系统 Music 选择时返回空数组，由上层统一处理为取消。
    func mediaPickerDidCancel(_ mediaPicker: MPMediaPickerController) {
        mediaPicker.dismiss(animated: true)
        completion(.success([]))
    }
}
