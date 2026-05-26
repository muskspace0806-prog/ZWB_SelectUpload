//
//  ViewController.swift
//  ZWB_SelectUpload
//
//  Created by hule on 2026/5/26.
//

import UIKit

class ViewController: UIViewController {
    /// 首页标题。
    private let titleLabel = UILabel()
    /// 首页说明文案。
    private let subtitleLabel = UILabel()
    /// 三个入口按钮的纵向容器。
    private let stackView = UIStackView()
    /// 展示选择和上传流程结果。
    private let resultTextView = UITextView()

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
    }

    /// 配置首页的基础 UI 和 Auto Layout。
    private func configureUI() {
        view.backgroundColor = .systemBackground
        title = "选择上传"

        titleLabel.text = "ZWB Select Upload"
        titleLabel.font = .preferredFont(forTextStyle: .largeTitle)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.textAlignment = .center

        subtitleLabel.text = "选择相册、音频或文件，默认只选择不上传。可在配置中启用询问上传或自动上传。"
        subtitleLabel.font = .preferredFont(forTextStyle: .body)
        subtitleLabel.adjustsFontForContentSizeCategory = true
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0
        subtitleLabel.textAlignment = .center

        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .fill

        resultTextView.isEditable = false
        resultTextView.font = .preferredFont(forTextStyle: .footnote)
        resultTextView.adjustsFontForContentSizeCategory = true
        resultTextView.backgroundColor = .secondarySystemBackground
        resultTextView.layer.cornerRadius = 12
        resultTextView.text = "选择结果会显示在这里"

        let contentStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel, stackView, resultTextView])
        contentStack.axis = .vertical
        contentStack.spacing = 24
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(contentStack)
        [
            makeButton(title: "选择相册", action: #selector(selectPhoto)),
            makeButton(title: "选择音频", action: #selector(selectAudio)),
            makeButton(title: "选择文件", action: #selector(selectFile))
        ].forEach(stackView.addArrangedSubview)

        NSLayoutConstraint.activate([
            contentStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            contentStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            contentStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            resultTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 160)
        ])
    }

    /// 创建统一样式的入口按钮。
    private func makeButton(title: String, action: Selector) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.cornerStyle = .large
        let button = UIButton(configuration: configuration)
        button.addTarget(self, action: action, for: .touchUpInside)
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        button.accessibilityHint = "打开\(title)流程"
        return button
    }

    /// 点击相册入口。
    @objc private func selectPhoto(_ sender: UIButton) {
        ZWBSelectUploadManager.selectPhoto(from: sender, configuration: demoConfiguration(), callbacks: callbacks())
    }

    /// 点击音频入口。
    @objc private func selectAudio(_ sender: UIButton) {
        ZWBSelectUploadManager.selectAudio(from: sender, configuration: demoConfiguration(), callbacks: callbacks())
    }

    /// 点击文件入口。
    @objc private func selectFile(_ sender: UIButton) {
        ZWBSelectUploadManager.selectFile(from: sender, configuration: demoConfiguration(), callbacks: callbacks())
    }

    /// 示例页面使用的默认配置，默认只选择不上传。
    private func demoConfiguration() -> ZWBSelectUploadConfiguration {
        var configuration = ZWBSelectUploadConfiguration()
        configuration.uploadMode = .none
        return configuration
    }

    /// 示例页面使用的回调，用于把流程状态展示到文本框。
    private func callbacks() -> ZWBSelectUploadCallbacks {
        
        ZWBSelectUploadCallbacks(
            onSelectComplete: { [weak self] resources in
                self?.append("选择完成：\(resources.count) 个资源")
            },
            onSelectCancel: { [weak self] in
                self?.append("用户取消选择")
            },
            onUploadProgress: { [weak self] resource, progress in
                self?.append("上传进度：\(resource.fileName ?? "资源") \(Int(progress * 100))%")
            },
            onFinish: { [weak self] result in
                self?.append("流程结束：选择 \(result.selectedResources.count)，成功上传 \(result.uploadResults.count)，失败 \(result.failedResources.count)，取消：\(result.isCancelled)")
            }
        )
    }

    /// 向结果文本框追加一行日志。
    private func append(_ text: String) {
        let previous = resultTextView.text == "选择结果会显示在这里" ? "" : resultTextView.text ?? ""
        resultTextView.text = (previous + "\n" + text).trimmingCharacters(in: .whitespacesAndNewlines)
    }

}
