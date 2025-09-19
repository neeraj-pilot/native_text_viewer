import Flutter
import UIKit
import VisionKit

class NativeTextImageView: NSObject, FlutterPlatformView, UIScrollViewDelegate {
    private var scrollView: UIScrollView
    private var imageView: UIImageView
    private var containerView: UIView
    private var methodChannel: FlutterMethodChannel?
    private var doubleTapGesture: UITapGestureRecognizer?

    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger?
    ) {
        self.containerView = UIView(frame: frame)
        self.scrollView = UIScrollView(frame: frame)
        self.imageView = UIImageView(frame: frame)
        super.init()

        setupScrollView()
        setupImageView()

        if let messenger = messenger {
            methodChannel = FlutterMethodChannel(
                name: "native_text_viewer_\(viewId)",
                binaryMessenger: messenger
            )
            methodChannel?.setMethodCallHandler(handleMethodCall)
        }

        containerView.addSubview(scrollView)
        scrollView.addSubview(imageView)
        setupConstraints()
        setupGestures()

        checkiOSVersionAndEnableLiveText()

        // Auto-load image if path is provided in arguments
        if let args = args as? [String: Any],
           let path = args["path"] as? String,
           let source = args["source"] as? String {
            // Delay slightly to ensure view is ready
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.loadImage(path: path, source: source) { _ in }
            }
        }
    }

    func view() -> UIView {
        return containerView
    }

    private func setupScrollView() {
        scrollView.delegate = self
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 5.0
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.backgroundColor = .black
        scrollView.bouncesZoom = true
        scrollView.decelerationRate = .fast
    }

    private func setupImageView() {
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .black
        imageView.clipsToBounds = true
        imageView.isUserInteractionEnabled = true

        // Set container background to black
        containerView.backgroundColor = .black
    }

    private func setupGestures() {
        // Add double-tap gesture for zoom
        doubleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTapGesture?.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTapGesture!)
    }

    @objc private func handleDoubleTap(_ recognizer: UITapGestureRecognizer) {
        if scrollView.zoomScale > scrollView.minimumZoomScale {
            scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
        } else {
            let touchPoint = recognizer.location(in: imageView)
            let newZoomScale = scrollView.maximumZoomScale / 2.0

            let scrollViewSize = scrollView.bounds.size
            let width = scrollViewSize.width / newZoomScale
            let height = scrollViewSize.height / newZoomScale
            let x = touchPoint.x - (width / 2.0)
            let y = touchPoint.y - (height / 2.0)

            let rectToZoomTo = CGRect(x: x, y: y, width: width, height: height)
            scrollView.zoom(to: rectToZoomTo, animated: true)
        }
    }

    private func setupConstraints() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: containerView.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
    }

    private func checkiOSVersionAndEnableLiveText() {
        if #available(iOS 16.0, *) {
            Task { @MainActor in
                let interaction = ImageAnalysisInteraction()
                interaction.preferredInteractionTypes = [.textSelection, .dataDetectors]
                imageView.addInteraction(interaction)
            }

            NotificationCenter.default.addObserver(
                self,
                selector: #selector(textWasCopied),
                name: UIPasteboard.changedNotification,
                object: nil
            )
        } else if #available(iOS 15.0, *) {
            // For iOS 15, we can only enable user interaction
            // Live Text is automatically available when enabled
            imageView.isUserInteractionEnabled = true

            NotificationCenter.default.addObserver(
                self,
                selector: #selector(textWasCopied),
                name: UIPasteboard.changedNotification,
                object: nil
            )
        } else {
            showToastMessage()
        }
    }

    private func showToastMessage() {
        showToast("Live Text isn't supported on iOS \(UIDevice.current.systemVersion). Please upgrade your OS.", duration: 3.0)
    }

    private func showToast(_ message: String, duration: TimeInterval = 1.0) {
        let toastLabel = UILabel()
        toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        toastLabel.textColor = UIColor.white
        toastLabel.font = UIFont.systemFont(ofSize: 14.0)
        toastLabel.textAlignment = .center
        toastLabel.text = message
        toastLabel.alpha = 0.0
        toastLabel.layer.cornerRadius = 10
        toastLabel.clipsToBounds = true
        toastLabel.numberOfLines = 0

        containerView.addSubview(toastLabel)
        toastLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            toastLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            toastLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -50),
            toastLabel.leadingAnchor.constraint(greaterThanOrEqualTo: containerView.leadingAnchor, constant: 20),
            toastLabel.trailingAnchor.constraint(lessThanOrEqualTo: containerView.trailingAnchor, constant: -20),
            toastLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 50)
        ])

        let padding: CGFloat = 16
        toastLabel.layoutMargins = UIEdgeInsets(top: padding, left: padding, bottom: padding, right: padding)

        UIView.animate(withDuration: 0.4, delay: 0.1, options: .curveEaseOut, animations: {
            toastLabel.alpha = 1.0
        }, completion: { _ in
            UIView.animate(withDuration: 0.4, delay: duration, options: .curveEaseIn, animations: {
                toastLabel.alpha = 0.0
            }, completion: { _ in
                toastLabel.removeFromSuperview()
            })
        })
    }

    @objc private func textWasCopied() {
        methodChannel?.invokeMethod("onTextCopied", arguments: nil)
    }

    private func handleMethodCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "loadImage":
            if let args = call.arguments as? [String: Any],
               let imagePath = args["path"] as? String,
               let source = args["source"] as? String {
                loadImage(path: imagePath, source: source, result: result)
            } else {
                result(FlutterError(code: "INVALID_ARGUMENTS",
                                   message: "Invalid arguments for loadImage",
                                   details: nil))
            }
        case "getIOSVersion":
            result(UIDevice.current.systemVersion)
        case "isLiveTextAvailable":
            if #available(iOS 15.0, *) {
                result(true)
            } else {
                result(false)
            }
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func loadImage(path: String, source: String, result: @escaping FlutterResult = { _ in }) {
        switch source {
        case "file":
            if let image = UIImage(contentsOfFile: path) {
                imageView.image = image
                configureZoomScaleForImage()
                analyzeImageIfAvailable()
                result(true)
            } else {
                result(FlutterError(code: "LOAD_ERROR",
                                   message: "Failed to load image from path: \(path)",
                                   details: nil))
            }
        case "asset":
            if let image = UIImage(named: path) {
                imageView.image = image
                configureZoomScaleForImage()
                analyzeImageIfAvailable()
                result(true)
            } else {
                result(FlutterError(code: "LOAD_ERROR",
                                   message: "Failed to load image asset: \(path)",
                                   details: nil))
            }
        case "network":
            loadNetworkImage(from: path, result: result)
        default:
            result(FlutterError(code: "INVALID_SOURCE",
                               message: "Invalid image source: \(source)",
                               details: nil))
        }
    }

    private func configureZoomScaleForImage() {
        guard let image = imageView.image else { return }

        imageView.frame = CGRect(x: 0, y: 0, width: image.size.width, height: image.size.height)

        scrollView.contentSize = image.size

        let scrollViewFrame = scrollView.frame
        let scaleWidth = scrollViewFrame.size.width / scrollView.contentSize.width
        let scaleHeight = scrollViewFrame.size.height / scrollView.contentSize.height
        let minScale = min(scaleWidth, scaleHeight)

        scrollView.minimumZoomScale = minScale
        scrollView.maximumZoomScale = max(1.0, minScale * 5.0)
        scrollView.zoomScale = minScale

        centerImageInScrollView()
    }

    private func centerImageInScrollView() {
        let scrollViewSize = scrollView.bounds.size
        let imageSize = imageView.frame.size

        let horizontalSpace = imageSize.width < scrollViewSize.width ? (scrollViewSize.width - imageSize.width) / 2 : 0
        let verticalSpace = imageSize.height < scrollViewSize.height ? (scrollViewSize.height - imageSize.height) / 2 : 0

        scrollView.contentInset = UIEdgeInsets(top: verticalSpace, left: horizontalSpace, bottom: verticalSpace, right: horizontalSpace)
    }

    // MARK: - UIScrollViewDelegate

    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        centerImageInScrollView()
    }

    private func loadNetworkImage(from urlString: String, result: @escaping FlutterResult) {
        guard let url = URL(string: urlString) else {
            result(FlutterError(code: "INVALID_URL",
                               message: "Invalid URL: \(urlString)",
                               details: nil))
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "NETWORK_ERROR",
                                       message: "Failed to load network image: \(error.localizedDescription)",
                                       details: nil))
                    return
                }

                guard let data = data, let image = UIImage(data: data) else {
                    result(FlutterError(code: "DECODE_ERROR",
                                       message: "Failed to decode image data",
                                       details: nil))
                    return
                }

                self?.imageView.image = image
                self?.configureZoomScaleForImage()
                self?.analyzeImageIfAvailable()
                result(true)
            }
        }.resume()
    }

    private func analyzeImageIfAvailable() {
        if #available(iOS 16.0, *) {
            guard let image = imageView.image else { return }

            Task { @MainActor in
                guard let interaction = imageView.interactions.first(where: { $0 is ImageAnalysisInteraction }) as? ImageAnalysisInteraction else {
                    return
                }

                let analyzer = ImageAnalyzer()
                let configuration = ImageAnalyzer.Configuration([.text, .machineReadableCode])

                do {
                    let analysis = try await analyzer.analyze(image, configuration: configuration)
                    interaction.analysis = analysis
                    interaction.preferredInteractionTypes = [.textSelection, .dataDetectors]

                    // Check if any text was found
                    if !analysis.hasResults(for: .text) && !analysis.hasResults(for: .machineReadableCode) {
                        showToast("No text found", duration: 1.0)
                    }
                } catch {
                    print("Failed to analyze image: \(error)")
                    showToast("No text found", duration: 1.0)
                }
            }
        } else if #available(iOS 15.0, *) {
            // iOS 15 doesn't provide text detection feedback, just enable Live Text
            // We can't determine if text exists without iOS 16+ ImageAnalyzer
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}