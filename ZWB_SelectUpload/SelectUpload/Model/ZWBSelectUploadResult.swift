import Foundation

enum ZWBSelectUploadError: LocalizedError, Equatable {
    /// 当前环境或依赖不支持该能力。
    case unsupported(String)
    /// 资源校验失败，例如格式、大小或 URL 不满足上传要求。
    case validationFailed(String)
    /// 用户要求上传，但没有传入七牛上传配置。
    case missingUploadConfiguration
    /// 系统 Music 选中的条目没有可上传的本地文件 URL。
    case musicItemMissingLocalURL
    /// 七牛上传 token 已过期。
    case tokenExpired
    /// 上传失败，附带可读错误信息。
    case uploadFailed(String)

    /// 面向用户展示的错误文案。
    var errorDescription: String? {
        switch self {
        case let .unsupported(message), let .validationFailed(message), let .uploadFailed(message):
            return message
        case .missingUploadConfiguration:
            return "缺少七牛上传配置"
        case .musicItemMissingLocalURL:
            return "系统音乐条目没有可上传的本地文件 URL"
        case .tokenExpired:
            return "上传 token 已过期"
        }
    }
}

struct ZWBQiniuToken: Equatable {
    /// 七牛上传 token，由业务服务端签发。
    let token: String
    /// 七牛对象 key；为空时由七牛或服务端策略决定。
    let key: String?
    /// token 过期时间；为空时只能依赖上传失败后的重试。
    let expiresAt: Date?

    init(token: String, key: String? = nil, expiresAt: Date? = nil) {
        self.token = token
        self.key = key
        self.expiresAt = expiresAt
    }

    /// 判断 token 是否已经进入过期缓冲期。
    func isExpiring(within leeway: TimeInterval, now: Date = Date()) -> Bool {
        guard let expiresAt else {
            return false
        }
        return expiresAt.timeIntervalSince(now) <= leeway
    }
}

struct ZWBUploadResult: Equatable {
    /// 上传成功对应的原始资源。
    let resource: ZWBSelectedResource
    /// 上传成功后的七牛对象 key。
    let key: String?
    /// 七牛 SDK 返回的响应内容。
    let response: [String: Any]

    static func == (lhs: ZWBUploadResult, rhs: ZWBUploadResult) -> Bool {
        lhs.resource == rhs.resource && lhs.key == rhs.key
    }
}

struct ZWBUploadFailure: Equatable {
    /// 上传失败对应的原始资源。
    let resource: ZWBSelectedResource
    /// 失败原因。
    let error: Error

    static func == (lhs: ZWBUploadFailure, rhs: ZWBUploadFailure) -> Bool {
        lhs.resource == rhs.resource && String(describing: lhs.error) == String(describing: rhs.error)
    }
}

struct ZWBSelectUploadResult: Equatable {
    /// 本次流程选中的资源。
    let selectedResources: [ZWBSelectedResource]
    /// 上传成功结果集合。
    let uploadResults: [ZWBUploadResult]
    /// 上传失败结果集合。
    let failedResources: [ZWBUploadFailure]
    /// 是否由用户取消选择。
    let isCancelled: Bool

    /// 是否存在失败资源。
    var hasFailures: Bool {
        !failedResources.isEmpty
    }

    /// 流程是否成功完成；取消或存在失败都不算成功。
    var isSuccess: Bool {
        !isCancelled && failedResources.isEmpty
    }
}

struct ZWBSelectUploadCallbacks {
    /// 选择完成回调。
    var onSelectComplete: (([ZWBSelectedResource]) -> Void)?
    /// 用户取消选择回调。
    var onSelectCancel: (() -> Void)?
    /// 单个资源开始上传回调。
    var onUploadStart: ((ZWBSelectedResource) -> Void)?
    /// 单个资源上传进度回调，progress 范围为 0...1。
    var onUploadProgress: ((ZWBSelectedResource, Float) -> Void)?
    /// 单个资源上传成功回调。
    var onUploadSuccess: ((ZWBSelectedResource, ZWBUploadResult) -> Void)?
    /// 单个资源上传失败回调。
    var onUploadFailure: ((ZWBSelectedResource, Error) -> Void)?
    /// 整个选择上传流程结束回调。
    var onFinish: ((ZWBSelectUploadResult) -> Void)?

    init(
        onSelectComplete: (([ZWBSelectedResource]) -> Void)? = nil,
        onSelectCancel: (() -> Void)? = nil,
        onUploadStart: ((ZWBSelectedResource) -> Void)? = nil,
        onUploadProgress: ((ZWBSelectedResource, Float) -> Void)? = nil,
        onUploadSuccess: ((ZWBSelectedResource, ZWBUploadResult) -> Void)? = nil,
        onUploadFailure: ((ZWBSelectedResource, Error) -> Void)? = nil,
        onFinish: ((ZWBSelectUploadResult) -> Void)? = nil
    ) {
        self.onSelectComplete = onSelectComplete
        self.onSelectCancel = onSelectCancel
        self.onUploadStart = onUploadStart
        self.onUploadProgress = onUploadProgress
        self.onUploadSuccess = onUploadSuccess
        self.onUploadFailure = onUploadFailure
        self.onFinish = onFinish
    }
}
