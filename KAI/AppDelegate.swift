//
//  AppDelegate.swift
//  KAI
//
//  Created by zm on 2026/12/5.
//

import AppKit
import Services

final class AppDelegate: NSObject, NSApplicationDelegate {

    private var window: MainWindow!

    func applicationDidFinishLaunching(_ notification: Notification) {
        
        self.window = MainWindow(updater: .init())
        window.makeKeyAndOrderFront(nil)

        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(
        _ sender: NSApplication
    ) -> Bool {
        true
    }
}
