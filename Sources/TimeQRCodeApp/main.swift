import Cocoa
import CoreImage

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow!
    private let button = NSButton(title: "查看时间", target: nil, action: nil)
    private let progressIndicator = NSProgressIndicator()
    private let thinkingLabel = NSTextField(labelWithString: "AI Thinking...")
    private let qrCodeURL = "https://time.is"
    private lazy var fixedQRCodeImage = makeQRCodeImage(from: qrCodeURL, sideLength: 220)
    private var progressTimer: Timer?
    private var startedAt: Date?
    private let duration: TimeInterval = 5

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        createWindow()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    private func createWindow() {
        let windowSize = NSSize(width: 360, height: 220)
        window = NSWindow(
            contentRect: NSRect(origin: .zero, size: windowSize),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "AI 时间助手"
        window.isReleasedWhenClosed = false
        window.center()

        let contentView = NSView(frame: NSRect(origin: .zero, size: windowSize))
        contentView.wantsLayer = true
        contentView.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor

        button.target = self
        button.action = #selector(showTimeButtonClicked)
        button.bezelStyle = .rounded
        button.font = .systemFont(ofSize: 16, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setContentHuggingPriority(.required, for: .horizontal)

        progressIndicator.minValue = 0
        progressIndicator.maxValue = 100
        progressIndicator.doubleValue = 0
        progressIndicator.isIndeterminate = false
        progressIndicator.controlSize = .regular
        progressIndicator.translatesAutoresizingMaskIntoConstraints = false
        progressIndicator.isHidden = true

        thinkingLabel.font = .systemFont(ofSize: 13, weight: .regular)
        thinkingLabel.textColor = .secondaryLabelColor
        thinkingLabel.alignment = .center
        thinkingLabel.translatesAutoresizingMaskIntoConstraints = false
        thinkingLabel.isHidden = true

        contentView.addSubview(button)
        contentView.addSubview(progressIndicator)
        contentView.addSubview(thinkingLabel)
        window.contentView = contentView

        NSLayoutConstraint.activate([
            button.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            button.centerYAnchor.constraint(equalTo: contentView.centerYAnchor, constant: -22),
            button.widthAnchor.constraint(equalToConstant: 110),
            button.heightAnchor.constraint(equalToConstant: 34),

            progressIndicator.topAnchor.constraint(equalTo: button.bottomAnchor, constant: 24),
            progressIndicator.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            progressIndicator.widthAnchor.constraint(equalToConstant: 240),

            thinkingLabel.topAnchor.constraint(equalTo: progressIndicator.bottomAnchor, constant: 10),
            thinkingLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            thinkingLabel.widthAnchor.constraint(equalToConstant: 240)
        ])

        window.makeKeyAndOrderFront(nil)
    }

    @objc private func showTimeButtonClicked() {
        button.isEnabled = false
        progressIndicator.doubleValue = 0
        progressIndicator.isHidden = false
        thinkingLabel.isHidden = false
        startedAt = Date()

        progressTimer?.invalidate()
        progressTimer = Timer.scheduledTimer(
            timeInterval: 0.05,
            target: self,
            selector: #selector(updateProgress),
            userInfo: nil,
            repeats: true
        )
    }

    @objc private func updateProgress() {
        guard let startedAt else { return }

        let elapsed = Date().timeIntervalSince(startedAt)
        let fraction = min(elapsed / duration, 1)
        progressIndicator.doubleValue = fraction * 100

        if fraction >= 1 {
            progressTimer?.invalidate()
            progressTimer = nil
            progressIndicator.doubleValue = 100
            showQRCodeAlert()
        }
    }

    private func showQRCodeAlert() {
        let alert = NSAlert()
        alert.messageText = "请扫码查看时间"
        alert.informativeText = qrCodeURL
        alert.alertStyle = .informational
        alert.addButton(withTitle: "好的")

        if let qrImage = fixedQRCodeImage {
            let imageView = NSImageView(frame: NSRect(x: 0, y: 0, width: 220, height: 220))
            imageView.image = qrImage
            imageView.imageScaling = .scaleProportionallyUpOrDown
            alert.accessoryView = imageView
        }

        alert.beginSheetModal(for: window) { [weak self] _ in
            self?.resetInterface()
        }
    }

    private func resetInterface() {
        button.isEnabled = true
        progressIndicator.isHidden = true
        thinkingLabel.isHidden = true
        progressIndicator.doubleValue = 0
    }

    private func makeQRCodeImage(from text: String, sideLength: CGFloat) -> NSImage? {
        guard
            let data = text.data(using: .utf8),
            let filter = CIFilter(name: "CIQRCodeGenerator")
        else {
            return nil
        }

        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")

        guard let outputImage = filter.outputImage else {
            return nil
        }

        let scaleX = sideLength / outputImage.extent.width
        let scaleY = sideLength / outputImage.extent.height
        let transformedImage = outputImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        let representation = NSCIImageRep(ciImage: transformedImage)
        let image = NSImage(size: NSSize(width: sideLength, height: sideLength))
        image.addRepresentation(representation)
        return image
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
