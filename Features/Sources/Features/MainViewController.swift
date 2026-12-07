import Services
import AppKit

@MainActor
public final class MainViewController: NSViewController {

    private let updater: Updater

    private let scrollView = NSScrollView()
    private let documentView = NSView()
    private let betaSwitch = NSSwitch()

    private let contentWidth: CGFloat = 300
    private let rowHeight: CGFloat = 26

    private let cardWidth: CGFloat = 132
    private let cardHeight: CGFloat = 76
    private let cardSpacing: CGFloat = 8

    private var documentHeight: CGFloat = 0

    // MARK: - Init

    public init(updater: Updater) {
        self.updater = updater
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - View

    public override func loadView() {
        let rootView = NSView(
            frame: NSRect(x: 0, y: 0, width: 300, height: 320)
        )

        rootView.wantsLayer = true
        rootView.layer?.backgroundColor =
            NSColor.windowBackgroundColor.cgColor

        view = rootView

        setupUI()
    }

    // MARK: - Setup

    private func setupUI() {
        setupScrollView()
        setupContent()
        setupUpdateButton()
    }

    // MARK: - ScrollView

    private func setupScrollView() {
        scrollView.hasVerticalScroller = false
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true

        scrollView.borderType = .noBorder
        scrollView.drawsBackground = false
        scrollView.contentView.drawsBackground = false

        scrollView.documentView = documentView

        scrollView.frame = NSRect(
            x: 0,
            y: 44,
            width: contentWidth,
            height: 276
        )

        view.addSubview(scrollView)
    }

    // MARK: - Coordinate Conversion

    /// 所有布局统一使用顶部坐标
    /// 转换为 AppKit 默认坐标系

    private func makeFrame(
        x: CGFloat,
        top: CGFloat,
        width: CGFloat,
        height: CGFloat
    ) -> NSRect {

        NSRect(
            x: x,
            y: documentHeight - top - height,
            width: width,
            height: height
        )
    }

    // MARK: - Content

    private func setupContent() {

        documentHeight =
            12
            + 40
            + 6 + 1 + 8
            + 20
            + cardHeight * 2 + cardSpacing
            + 8 + 1 + 8
            + 20
            + rowHeight * 2
            + 10

        documentView.frame = NSRect(
            x: 0,
            y: 0,
            width: contentWidth,
            height: documentHeight
        )

        var top: CGFloat = 12

        setupHeader(top: &top)

        // Header separator
        top += 6
        addSeparator(top: top)
        top += 9

        // Hardware
       // addSection("Hardware", top: &top)
        setupHardwareCards(top: &top)

        // Hardware / Updater separator
        top += 8
        addSeparator(top: top)
        top += 9

        // Updater
     //   addSection("Updater", top: &top)
        addFeedRow(top: &top)
        addBetaRow(top: &top)

        scrollView.layoutSubtreeIfNeeded()

        let visibleHeight = scrollView.contentView.bounds.height

        scrollView.contentView.scroll(
            to: NSPoint(
                x: 0,
                y: max(0, documentHeight - visibleHeight)
            )
        )

        scrollView.reflectScrolledClipView(
            scrollView.contentView
        )
    }

    // MARK: - Header

    private func setupHeader(top: inout CGFloat) {

        let icon = NSImageView(
            frame: makeFrame(
                x: 12,
                top: top + 2,
                width: 36,
                height: 36
            )
        )

        icon.image = NSApplication.shared.applicationIconImage
        icon.imageScaling = .scaleProportionallyUpOrDown

        let title = NSTextField(
            labelWithString:
                "KAI · Version \(Bundle.appVersionName) · Build \(Bundle.appBuild)"
        )

        title.font = .systemFont(
            ofSize: 11,
            weight: .semibold
        )

        title.textColor = .labelColor
        title.lineBreakMode = .byTruncatingTail

        title.frame = makeFrame(
            x: 58,
            top: top + 3,
            width: 230,
            height: 16
        )

        let system = NSTextField(
            labelWithString: ProcessInfo.osVersionName
        )

        system.font = .systemFont(ofSize: 10)
        system.textColor = .secondaryLabelColor

        system.frame = makeFrame(
            x: 58,
            top: top + 21,
            width: 230,
            height: 14
        )

        documentView.addSubview(icon)
        documentView.addSubview(title)
        documentView.addSubview(system)

        top += 40
    }

    // MARK: - Hardware Cards

    private func setupHardwareCards(top: inout CGFloat) {

        let cards: [(String, String, String)] = [
            ("cpu", "Chip", SystemInfo.chip),
            ("memorychip", "Memory", SystemInfo.memory),
            ("display", "GPU", SystemInfo.gpuName),
            ("internaldrive", "SSD", SystemInfo.disk)
        ]

        for (index, item) in cards.enumerated() {

            let column = index % 2
            let row = index / 2

            let cardTop =
                top + CGFloat(row) * (cardHeight + cardSpacing)

            let card = HardwareCardView(
                icon: item.0,
                title: item.1,
                value: item.2,
                frame: makeFrame(
                    x: 12 + CGFloat(column) * (cardWidth + cardSpacing),
                    top: cardTop,
                    width: cardWidth,
                    height: cardHeight
                )
            )

            documentView.addSubview(card)
        }

        top += cardHeight * 2 + cardSpacing
    }

    // MARK: - Section

    private func addSection(
        _ title: String,
        top: inout CGFloat
    ) {

        let label = NSTextField(
            labelWithString: .localized(title)
        )

        label.font = .systemFont(
            ofSize: 11,
            weight: .semibold
        )

        label.textColor = .secondaryLabelColor

        label.frame = makeFrame(
            x: 12,
            top: top,
            width: 276,
            height: 16
        )

        documentView.addSubview(label)

        top += 20
    }

    // MARK: - Separator

    private func addSeparator(top: CGFloat) {

        let separator = NSBox(
            frame: makeFrame(
                x: 12,
                top: top,
                width: 276,
                height: 1
            )
        )

        separator.boxType = .separator
        separator.alphaValue = 0.4

        documentView.addSubview(separator)
    }

    // MARK: - Feed URL

    private func addFeedRow(top: inout CGFloat) {

        let label = NSTextField(
            labelWithString: .localized("FeedURL")
        )

        label.font = .systemFont(ofSize: 11)

        label.frame = makeFrame(
            x: 12,
            top: top,
            width: 105,
            height: rowHeight
        )

        let button = NSButton(
            title: updater.feedURL?.host ?? "FeedURL",
            target: self,
            action: #selector(openFeedURL)
        )

        button.isBordered = false
        button.font = .systemFont(ofSize: 10)
        button.contentTintColor = .linkColor
        button.alignment = .right

        button.image = NSImage(
            systemSymbolName: "arrow.up.right",
            accessibilityDescription: "Open URL"
        )

        button.imagePosition = .imageTrailing

        button.frame = makeFrame(
            x: 117,
            top: top,
            width: 171,
            height: rowHeight
        )

        documentView.addSubview(label)
        documentView.addSubview(button)

        top += rowHeight
    }

    // MARK: - Beta

    private func addBetaRow(top: inout CGFloat) {

        let label = NSTextField(
            labelWithString: .localized("Beta")
        )

        label.font = .systemFont(ofSize: 11)

        label.frame = makeFrame(
            x: 12,
            top: top,
            width: 105,
            height: rowHeight
        )

        betaSwitch.controlSize = .small
        betaSwitch.state =
            updater.includeBetaChannel ? .on : .off

        betaSwitch.target = self
        betaSwitch.action = #selector(toggleBeta)

        betaSwitch.frame = makeFrame(
            x: 248,
            top: top,
            width: 40,
            height: rowHeight
        )

        documentView.addSubview(label)
        documentView.addSubview(betaSwitch)

        top += rowHeight
    }

    // MARK: - Update Button

    private func setupUpdateButton() {

        let button = NSButton(
            title: .localized("checkForUpdates"),
            target: self,
            action: #selector(checkForUpdates)
        )

        button.bezelStyle = .rounded
        button.controlSize = .regular

        button.font = .systemFont(
            ofSize: 12,
            weight: .medium
        )

        button.frame = NSRect(
            x: 12,
            y: 8,
            width: 276,
            height: 28
        )

        view.addSubview(button)
    }

    // MARK: - Actions

    @objc private func toggleBeta() {
        updater.includeBetaChannel =
            betaSwitch.state == .on
    }

    @objc private func openFeedURL() {
        guard let url = updater.feedURL else {
            return
        }

        NSWorkspace.shared.open(url)
    }

    @objc private func checkForUpdates() {
        updater.check()
    }
}

// MARK: - Hardware Card

@MainActor
private final class HardwareCardView: NSView {

    init(
        icon: String,
        title: String,
        value: String,
        frame: NSRect
    ) {
        super.init(frame: frame)

        wantsLayer = true

        layer?.backgroundColor =
            NSColor.controlBackgroundColor
                .withAlphaComponent(0.65).cgColor

        layer?.cornerRadius = 10
        layer?.masksToBounds = true

        setupSubviews(
            icon: icon,
            title: title,
            value: value
        )
    }

    private func setupSubviews(
        icon: String,
        title: String,
        value: String
    ) {

        // Icon
        let image = NSImageView(
            frame: NSRect(
                x: 10,
                y: 49,
                width: 16,
                height: 16
            )
        )

        image.image = NSImage(
            systemSymbolName: icon,
            accessibilityDescription: title
        )

        image.contentTintColor = .secondaryLabelColor

        // Title
        let titleLabel = NSTextField(
            labelWithString: .localized(title)
        )

        titleLabel.font = .systemFont(
            ofSize: 10,
            weight: .medium
        )

        titleLabel.textColor = .secondaryLabelColor
        titleLabel.lineBreakMode = .byTruncatingTail

        titleLabel.frame = NSRect(
            x: 31,
            y: 49,
            width: bounds.width - 41,
            height: 16
        )
        // Value
        let valueLabel = NSTextField(
            wrappingLabelWithString: value
        )

        valueLabel.font = .systemFont(
            ofSize: 12,
            weight: .semibold
        )

        valueLabel.textColor = .labelColor
        valueLabel.alignment = .left
        valueLabel.lineBreakMode = .byWordWrapping

        valueLabel.maximumNumberOfLines = 2

        valueLabel.frame = NSRect(
            x: 10,
            y: 10,
            width: bounds.width - 20,
            height: 34
        )

        valueLabel.toolTip = value
        addSubview(image)
        addSubview(titleLabel)
        addSubview(valueLabel)
    }

    // MARK: - Adaptive Font

    private static func fittedFont(
        for value: String,
        maxWidth: CGFloat
    ) -> NSFont {

        var size: CGFloat = 12

        while size > 9 {

            let font = NSFont.systemFont(
                ofSize: size,
                weight: .semibold
            )

            let textWidth = (value as NSString).size(
                withAttributes: [.font: font]
            ).width

            if textWidth <= maxWidth {
                return font
            }

            size -= 0.5
        }

        return NSFont.systemFont(
            ofSize: 9,
            weight: .semibold
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

