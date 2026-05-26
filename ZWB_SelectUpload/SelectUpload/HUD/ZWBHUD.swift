import UIKit

#if canImport(MBProgressHUD)
import MBProgressHUD
#endif

enum ZWBHUD {
    /// 展示加载 HUD。
    static func showLoading(_ text: String?, in view: UIView?) {
        guard let view else { return }
        #if canImport(MBProgressHUD)
        let hud = MBProgressHUD.showAdded(to: view, animated: true)
        hud.label.text = text
        #endif
    }

    /// 展示成功提示 HUD。
    static func showSuccess(_ text: String?, in view: UIView?) {
        showMessage(text, in: view)
    }

    /// 展示失败提示 HUD。
    static func showError(_ text: String?, in view: UIView?) {
        showMessage(text, in: view)
    }

    /// 隐藏当前 view 上的 HUD。
    static func hide(in view: UIView?) {
        guard let view else { return }
        #if canImport(MBProgressHUD)
        MBProgressHUD.hide(for: view, animated: true)
        #endif
    }

    /// 展示短文本提示。
    private static func showMessage(_ text: String?, in view: UIView?) {
        guard let view else { return }
        #if canImport(MBProgressHUD)
        let hud = MBProgressHUD.showAdded(to: view, animated: true)
        hud.mode = .text
        hud.label.text = text
        hud.hide(animated: true, afterDelay: 1.5)
        #endif
    }
}
