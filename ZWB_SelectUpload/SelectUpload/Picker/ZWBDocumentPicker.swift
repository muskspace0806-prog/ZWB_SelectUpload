import UIKit
import UniformTypeIdentifiers

final class ZWBDocumentPicker: NSObject, UIDocumentPickerDelegate {
    /// 普通文件选择配置。
    private let configuration: ZWBDocumentSelectConfiguration
    /// 普通文件选择完成回调。
    private let completion: (Result<[ZWBSelectedResource], Error>) -> Void

    init(
        configuration: ZWBDocumentSelectConfiguration,
        completion: @escaping (Result<[ZWBSelectedResource], Error>) -> Void
    ) {
        self.configuration = configuration
        self.completion = completion
    }

    /// 展示系统文件选择器。
    func present(from viewController: UIViewController) {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: configuration.allowedTypes, asCopy: true)
        picker.delegate = self
        picker.allowsMultipleSelection = configuration.allowMultipleSelection
        viewController.present(picker, animated: true)
    }

    /// 将选择到的文件 URL 转换成统一资源模型。
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        let limitedURLs = Array(urls.prefix(configuration.maxSelectionCount))
        let resources = limitedURLs.map { url in
            ZWBSelectedResource(type: .file, localURL: url)
        }
        completion(.success(resources))
    }

    /// 用户取消文件选择时返回空数组，由上层统一处理为取消。
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        completion(.success([]))
    }
}
