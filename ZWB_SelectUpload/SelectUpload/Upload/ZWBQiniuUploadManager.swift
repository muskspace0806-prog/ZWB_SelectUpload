import Foundation

#if canImport(Qiniu)
import Qiniu
#endif

final class ZWBQiniuUploadManager {
    /// 七牛上传配置，包含 tokenProvider 和重试策略。
    private let configuration: ZWBQiniuUploadConfiguration

    init(configuration: ZWBQiniuUploadConfiguration) {
        self.configuration = configuration
    }

    /// 上传单个资源。
    func upload(
        resource: ZWBSelectedResource,
        progress: @escaping (Float) -> Void,
        completion: @escaping (Result<ZWBUploadResult, Error>) -> Void
    ) {
        requestToken(for: resource) { [weak self] result in
            guard let self else { return }
            switch result {
            case let .success(token):
                self.upload(resource: resource, token: token, retryCount: 0, progress: progress, completion: completion)
            case let .failure(error):
                completion(.failure(error))
            }
        }
    }

    /// 获取上传 token；如果 token 即将过期，会再请求一次新 token。
    private func requestToken(for resource: ZWBSelectedResource, completion: @escaping (Result<ZWBQiniuToken, Error>) -> Void) {
        configuration.tokenProvider(resource) { [configuration] result in
            switch result {
            case let .success(token) where token.isExpiring(within: configuration.tokenExpireLeeway):
                configuration.tokenProvider(resource, completion)
            default:
                completion(result)
            }
        }
    }

    /// 使用指定 token 执行上传；token 失效时按配置刷新并重试。
    private func upload(
        resource: ZWBSelectedResource,
        token: ZWBQiniuToken,
        retryCount: Int,
        progress: @escaping (Float) -> Void,
        completion: @escaping (Result<ZWBUploadResult, Error>) -> Void
    ) {
        #if canImport(Qiniu)
        guard let localURL = resource.localURL else {
            completion(.failure(ZWBSelectUploadError.validationFailed("七牛上传需要本地文件 URL")))
            return
        }

        let option = QNUploadOption(
            mime: nil,
            progressHandler: { _, percent in progress(Float(percent)) },
            params: nil,
            checkCrc: false,
            cancellationSignal: nil
        )
        let manager = QNUploadManager(configuration: QNConfiguration.defaultConfigurationV2())
        manager?.putFile(localURL.path, key: token.key, token: token.token, complete: { [weak self] info, key, response in
            guard let self else { return }
            if let info, info.isOK {
                completion(.success(ZWBUploadResult(resource: resource, key: key, response: self.stringKeyedResponse(response))))
                return
            }

            let error = self.error(from: info)
            if self.shouldRetry(error: error, retryCount: retryCount) {
                self.requestToken(for: resource) { result in
                    switch result {
                    case let .success(newToken):
                        self.upload(resource: resource, token: newToken, retryCount: retryCount + 1, progress: progress, completion: completion)
                    case let .failure(tokenError):
                        completion(.failure(tokenError))
                    }
                }
            } else {
                completion(.failure(error))
            }
        }, option: option)
        #else
        progress(0)
        completion(.failure(ZWBSelectUploadError.unsupported("请先安装 pod 'Qiniu' 后使用上传")))
        #endif
    }

    /// 判断当前错误是否允许继续重试。
    private func shouldRetry(error: Error, retryCount: Int) -> Bool {
        configuration.retryWhenTokenExpired && retryCount < configuration.maxRetryCount && isTokenExpired(error)
    }

    /// 判断错误是否属于 token 过期。
    private func isTokenExpired(_ error: Error) -> Bool {
        if case ZWBSelectUploadError.tokenExpired = error {
            return true
        }
        return false
    }

    #if canImport(Qiniu)
    /// 将七牛 SDK 响应转换成组件内部错误。
    private func error(from info: QNResponseInfo?) -> Error {
        guard let info else {
            return ZWBSelectUploadError.uploadFailed("上传失败")
        }
        if info.statusCode == 401 || info.statusCode == 403 || info.error?.localizedDescription.contains("token") == true {
            return ZWBSelectUploadError.tokenExpired
        }
        return info.error ?? ZWBSelectUploadError.uploadFailed("上传失败，状态码：\(info.statusCode)")
    }

    /// 将七牛返回的 AnyHashable 字典转换为 String key 字典，方便业务侧读取。
    private func stringKeyedResponse(_ response: [AnyHashable: Any]?) -> [String: Any] {
        guard let response else { return [:] }
        return response.reduce(into: [String: Any]()) { result, pair in
            result[String(describing: pair.key)] = pair.value
        }
    }
    #endif
}
