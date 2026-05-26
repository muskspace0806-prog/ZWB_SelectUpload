import Foundation
import UIKit

enum ZWBSelectedResourceType: Equatable {
    /// 图片资源，通常来自相册选择。
    case image
    /// 视频资源，通常来自相册选择。
    case video
    /// 音频资源，可能来自本地文件或系统 Music。
    case audio
    /// 普通文件资源，通常来自系统文件选择器。
    case file
}

struct ZWBSelectedResource: Equatable {
    /// 资源类型，用于区分图片、视频、音频和文件。
    let type: ZWBSelectedResourceType
    /// 可访问的本地文件 URL；系统 Music 云端或受保护歌曲可能没有该值。
    let localURL: URL?
    /// 图片对象；相册图片选择可能直接返回 UIImage。
    let image: UIImage?
    /// 展示或上传时使用的文件名。
    let fileName: String?
    /// 文件扩展名，优先来自传入值，否则从 localURL 推断。
    let fileExtension: String?
    /// 文件大小，单位字节；存在 localURL 时会尝试自动读取。
    let fileSize: Int64?
    /// 音频或视频时长，单位秒。
    let duration: TimeInterval?
    /// 系统 Music 中的歌曲标题。
    let mediaItemTitle: String?
    /// 系统 Music 中的艺术家名称。
    let mediaItemArtist: String?
    /// 系统 Music 媒体库中的持久化 ID。
    let mediaItemPersistentID: UInt64?

    init(
        type: ZWBSelectedResourceType,
        localURL: URL? = nil,
        image: UIImage? = nil,
        fileName: String? = nil,
        fileExtension: String? = nil,
        fileSize: Int64? = nil,
        duration: TimeInterval? = nil,
        mediaItemTitle: String? = nil,
        mediaItemArtist: String? = nil,
        mediaItemPersistentID: UInt64? = nil
    ) {
        self.type = type
        self.localURL = localURL
        self.image = image
        self.fileName = fileName ?? localURL?.lastPathComponent
        self.fileExtension = fileExtension ?? localURL?.pathExtension.lowercased()
        self.fileSize = fileSize ?? localURL.flatMap(Self.fileSize)
        self.duration = duration
        self.mediaItemTitle = mediaItemTitle
        self.mediaItemArtist = mediaItemArtist
        self.mediaItemPersistentID = mediaItemPersistentID
    }

    /// 从本地 URL 读取文件大小；读取失败时返回 nil，避免阻断选择流程。
    private static func fileSize(for url: URL) -> Int64? {
        guard let values = try? url.resourceValues(forKeys: [.fileSizeKey]), let size = values.fileSize else {
            return nil
        }
        return Int64(size)
    }

    /// 自定义相等判断，避免直接比较 UIImage 导致模型难以测试和使用。
    static func == (lhs: ZWBSelectedResource, rhs: ZWBSelectedResource) -> Bool {
        lhs.type == rhs.type &&
        lhs.localURL == rhs.localURL &&
        lhs.fileName == rhs.fileName &&
        lhs.fileExtension == rhs.fileExtension &&
        lhs.fileSize == rhs.fileSize &&
        lhs.duration == rhs.duration &&
        lhs.mediaItemTitle == rhs.mediaItemTitle &&
        lhs.mediaItemArtist == rhs.mediaItemArtist &&
        lhs.mediaItemPersistentID == rhs.mediaItemPersistentID
    }
}
