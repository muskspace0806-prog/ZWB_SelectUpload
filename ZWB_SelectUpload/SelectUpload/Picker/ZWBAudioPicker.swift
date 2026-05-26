import UIKit
import UniformTypeIdentifiers

final class ZWBAudioPicker: NSObject, UIDocumentPickerDelegate {
    /// 本地音频文件选择配置。
    private let configuration: ZWBAudioSelectConfiguration
    /// 本地音频文件选择完成回调。
    private let completion: (Result<[ZWBSelectedResource], Error>) -> Void

    init(
        configuration: ZWBAudioSelectConfiguration,
        completion: @escaping (Result<[ZWBSelectedResource], Error>) -> Void
    ) {
        self.configuration = configuration
        self.completion = completion
    }

    /// 展示系统文件选择器，并限定为音频类型。
    func present(from viewController: UIViewController) {
        let contentTypes = configuration.allowedTypes.isEmpty ? [UTType.audio] : configuration.allowedTypes
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: contentTypes, asCopy: true)
        picker.delegate = self
        picker.allowsMultipleSelection = configuration.allowMultipleSelection
        viewController.present(picker, animated: true)
    }

    /// 将选择到的本地音频 URL 转换成统一资源模型。
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        let limitedURLs = Array(urls.prefix(configuration.maxSelectionCount))
        let resources = limitedURLs.map { url in
            ZWBSelectedResource(type: .audio, localURL: url)
        }
        completion(.success(resources))
    }

    /// 用户取消本地音频选择时返回空数组，由上层统一处理为取消。
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        completion(.success([]))
    }
}
