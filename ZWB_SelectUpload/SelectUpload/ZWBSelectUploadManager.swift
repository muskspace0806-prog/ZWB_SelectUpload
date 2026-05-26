import UIKit

final class ZWBSelectUploadManager {
    /// 当前正在展示的选择器，需要强引用避免代理提前释放。
    private var activePicker: AnyObject?
    /// 当前选择上传流程使用的配置。
    private var configuration: ZWBSelectUploadConfiguration?
    /// 当前选择上传流程使用的回调集合。
    private var callbacks = ZWBSelectUploadCallbacks()

    /// 全局门面实例，负责串联选择、确认上传和上传流程。
    static let shared = ZWBSelectUploadManager()

    private init() {}

    /// 从触发视图打开相册选择流程。
    static func selectPhoto(
        from view: UIView,
        configuration: ZWBSelectUploadConfiguration = ZWBSelectUploadConfiguration(),
        callbacks: ZWBSelectUploadCallbacks = ZWBSelectUploadCallbacks()
    ) {
        shared.startPhoto(from: view, configuration: configuration, callbacks: callbacks)
    }

    /// 从触发视图打开音频选择流程，先让用户选择系统 Music 或本地音频文件。
    static func selectAudio(
        from view: UIView,
        configuration: ZWBSelectUploadConfiguration = ZWBSelectUploadConfiguration(),
        callbacks: ZWBSelectUploadCallbacks = ZWBSelectUploadCallbacks()
    ) {
        shared.startAudio(from: view, configuration: configuration, callbacks: callbacks)
    }

    /// 从触发视图打开普通文件选择流程。
    static func selectFile(
        from view: UIView,
        configuration: ZWBSelectUploadConfiguration = ZWBSelectUploadConfiguration(),
        callbacks: ZWBSelectUploadCallbacks = ZWBSelectUploadCallbacks()
    ) {
        shared.startFile(from: view, configuration: configuration, callbacks: callbacks)
    }

    /// 使用 TZImagePickerController 打开相册选择。
    private func startPhoto(
        from view: UIView,
        configuration: ZWBSelectUploadConfiguration,
        callbacks: ZWBSelectUploadCallbacks
    ) {
        prepare(configuration: configuration, callbacks: callbacks)
        guard let viewController = resolveViewController(from: view) else {
            finishMissingViewController()
            return
        }
        let picker = ZWBPhotoPicker(configuration: configuration.photo) { [weak self, weak viewController] result in
            guard let self, let viewController else { return }
            self.handleSelection(result, from: viewController)
        }
        activePicker = picker
        picker.present(from: viewController)
    }

    /// 展示音频来源选择弹窗。
    private func startAudio(
        from view: UIView,
        configuration: ZWBSelectUploadConfiguration,
        callbacks: ZWBSelectUploadCallbacks
    ) {
        prepare(configuration: configuration, callbacks: callbacks)
        guard let viewController = resolveViewController(from: view) else {
            finishMissingViewController()
            return
        }
        let alert = UIAlertController(title: "选择音频来源", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "系统 Music", style: .default) { [weak self, weak viewController] _ in
            guard let self, let viewController else { return }
            self.startMusic(from: viewController)
        })
        alert.addAction(UIAlertAction(title: "本地音频文件", style: .default) { [weak self, weak viewController] _ in
            guard let self, let viewController else { return }
            self.startLocalAudio(from: viewController)
        })
        alert.addAction(UIAlertAction(title: "取消", style: .cancel) { [weak self] _ in
            self?.callbacks.onSelectCancel?()
            self?.finish(resources: [], failures: [], cancelled: true)
        })
        if let popover = alert.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = view.bounds
            popover.permittedArrowDirections = []
        }
        viewController.present(alert, animated: true)
    }

    /// 打开系统 Music 选择器。
    private func startMusic(from viewController: UIViewController) {
        guard let configuration else { return }
        let picker = ZWBMusicPicker(allowsMultipleSelection: configuration.audio.allowMultipleSelection) { [weak self, weak viewController] result in
            guard let self, let viewController else { return }
            self.handleSelection(result, from: viewController)
        }
        activePicker = picker
        picker.present(from: viewController)
    }

    /// 打开本地音频文件选择器。
    private func startLocalAudio(from viewController: UIViewController) {
        guard let configuration else { return }
        let picker = ZWBAudioPicker(configuration: configuration.audio) { [weak self, weak viewController] result in
            guard let self, let viewController else { return }
            self.handleSelection(result, from: viewController)
        }
        activePicker = picker
        picker.present(from: viewController)
    }

    /// 使用 UIDocumentPickerViewController 打开普通文件选择。
    private func startFile(
        from view: UIView,
        configuration: ZWBSelectUploadConfiguration,
        callbacks: ZWBSelectUploadCallbacks
    ) {
        prepare(configuration: configuration, callbacks: callbacks)
        guard let viewController = resolveViewController(from: view) else {
            finishMissingViewController()
            return
        }
        let picker = ZWBDocumentPicker(configuration: configuration.document) { [weak self, weak viewController] result in
            guard let self, let viewController else { return }
            self.handleSelection(result, from: viewController)
        }
        activePicker = picker
        picker.present(from: viewController)
    }

    /// 保存本次流程上下文。
    private func prepare(configuration: ZWBSelectUploadConfiguration, callbacks: ZWBSelectUploadCallbacks) {
        self.configuration = configuration
        self.callbacks = callbacks
    }

    /// 从触发视图的响应链中查找最近的 UIViewController。
    private func resolveViewController(from view: UIView) -> UIViewController? {
        var responder: UIResponder? = view
        while let currentResponder = responder {
            if let viewController = currentResponder as? UIViewController {
                return viewController
            }
            responder = currentResponder.next
        }
        return nil
    }

    /// 找不到承载控制器时结束流程并返回明确错误。
    private func finishMissingViewController() {
        let error = ZWBSelectUploadError.unsupported("无法从触发视图找到可用于展示选择器的控制器")
        let resource = ZWBSelectedResource(type: .file)
        finish(resources: [], failures: [ZWBUploadFailure(resource: resource, error: error)], cancelled: false)
    }

    /// 统一处理选择器返回结果。
    private func handleSelection(_ result: Result<[ZWBSelectedResource], Error>, from viewController: UIViewController) {
        switch result {
        case let .success(resources) where resources.isEmpty:
            callbacks.onSelectCancel?()
            callbacks.onFinish?(ZWBSelectUploadResult(selectedResources: [], uploadResults: [], failedResources: [], isCancelled: true))
            activePicker = nil
        case let .success(resources):
            callbacks.onSelectComplete?(resources)
            continueAfterSelection(resources, from: viewController)
        case let .failure(error):
            finish(resources: [], failures: [ZWBUploadFailure(resource: ZWBSelectedResource(type: .file), error: error)], cancelled: false)
            activePicker = nil
        }
    }

    /// 根据上传模式决定选择后是否继续上传。
    private func continueAfterSelection(_ resources: [ZWBSelectedResource], from viewController: UIViewController) {
        guard let configuration else { return }
        switch configuration.uploadMode {
        case .none:
            finish(resources: resources, failures: [], cancelled: false)
            activePicker = nil
        case .askUser:
            askToUpload(resources, from: viewController)
        case .automatic:
            upload(resources, from: viewController)
        }
    }

    /// 选择后询问用户是否上传。
    private func askToUpload(_ resources: [ZWBSelectedResource], from viewController: UIViewController) {
        let alert = UIAlertController(title: "是否上传", message: "已选择 \(resources.count) 个资源，是否继续上传？", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "不上传", style: .cancel) { [weak self] _ in
            self?.finish(resources: resources, failures: [], cancelled: false)
            self?.activePicker = nil
        })
        alert.addAction(UIAlertAction(title: "上传", style: .default) { [weak self, weak viewController] _ in
            guard let self, let viewController else { return }
            self.upload(resources, from: viewController)
        })
        viewController.present(alert, animated: true)
    }

    /// 开始上传资源；系统 Music 中没有 localURL 的条目会被标记为失败。
    private func upload(_ resources: [ZWBSelectedResource], from viewController: UIViewController) {
        guard let configuration, let qiniu = configuration.qiniu else {
            let failures = resources.map { ZWBUploadFailure(resource: $0, error: ZWBSelectUploadError.missingUploadConfiguration) }
            finish(resources: resources, failures: failures, cancelled: false)
            return
        }

        let uploadableResources = resources.filter { $0.localURL != nil }
        let missingURLFailures = resources.filter { $0.localURL == nil }.map {
            ZWBUploadFailure(resource: $0, error: ZWBSelectUploadError.musicItemMissingLocalURL)
        }

        guard !uploadableResources.isEmpty else {
            finish(resources: resources, failures: missingURLFailures, cancelled: false)
            return
        }

        if configuration.hud.showUploadProgressHUD {
            ZWBHUD.showLoading("上传中...", in: viewController.view)
        }

        let uploader = ZWBQiniuUploadManager(configuration: qiniu)
        uploadSequentially(
            uploadableResources,
            uploader: uploader,
            view: viewController.view,
            results: [],
            failures: missingURLFailures
        )
    }

    /// 串行上传资源，避免第一版引入复杂并发状态。
    private func uploadSequentially(
        _ resources: [ZWBSelectedResource],
        uploader: ZWBQiniuUploadManager,
        view: UIView,
        results: [ZWBUploadResult],
        failures: [ZWBUploadFailure]
    ) {
        guard let resource = resources.first else {
            ZWBHUD.hide(in: view)
            if failures.isEmpty {
                ZWBHUD.showSuccess("上传完成", in: view)
            } else {
                ZWBHUD.showError("部分上传失败", in: view)
            }
            let allResources = results.map(\.resource) + failures.map(\.resource)
            finish(resources: allResources, uploadResults: results, failures: failures, cancelled: false)
            activePicker = nil
            return
        }

        callbacks.onUploadStart?(resource)
        uploader.upload(resource: resource, progress: { [weak self] progress in
            self?.callbacks.onUploadProgress?(resource, progress)
        }, completion: { [weak self] result in
            guard let self else { return }
            var nextResults = results
            var nextFailures = failures
            switch result {
            case let .success(uploadResult):
                self.callbacks.onUploadSuccess?(resource, uploadResult)
                nextResults.append(uploadResult)
            case let .failure(error):
                self.callbacks.onUploadFailure?(resource, error)
                nextFailures.append(ZWBUploadFailure(resource: resource, error: error))
            }
            self.uploadSequentially(Array(resources.dropFirst()), uploader: uploader, view: view, results: nextResults, failures: nextFailures)
        })
    }

    /// 触发最终流程回调。
    private func finish(
        resources: [ZWBSelectedResource],
        uploadResults: [ZWBUploadResult] = [],
        failures: [ZWBUploadFailure],
        cancelled: Bool
    ) {
        callbacks.onFinish?(ZWBSelectUploadResult(
            selectedResources: resources,
            uploadResults: uploadResults,
            failedResources: failures,
            isCancelled: cancelled
        ))
    }
}
