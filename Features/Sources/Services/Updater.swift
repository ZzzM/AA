import Sparkle

@MainActor
public final class Updater: NSObject {

    private lazy var updaterController = SPUStandardUpdaterController(
        startingUpdater: false,
        updaterDelegate: self,
        userDriverDelegate: nil
    )

    private let betaKey = "includeBetaChannel"

    public var includeBetaChannel: Bool {
        get {
            UserDefaults.standard.bool(forKey: betaKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: betaKey)
        }
    }

    public var feedURL: URL? {
        updaterController.updater.feedURL
    }

    public var canCheckForUpdates: Bool {
        updaterController.updater.canCheckForUpdates
    }

    public override init() {
        super.init()
        updaterController.startUpdater()
    }

    public func check() {
        guard canCheckForUpdates else {
            return
        }

        updaterController.checkForUpdates(nil)
    }
}

extension Updater: SPUUpdaterDelegate {

    public func allowedChannels(
        for updater: SPUUpdater
    ) -> Set<String> {
        includeBetaChannel ? ["beta"] : []
    }
}
