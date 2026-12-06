//
//  MainWindow.swift
//  KAI
//
//  Created by zm on 2026/12/5.
//



import AppKit
import Features
import Services

final class MainWindow: NSWindow {
    
    init(updater: Updater) {
        super.init(
            contentRect: NSRect(
                x: 0,
                y: 0,
                width: 300,
                height: 320
            ),
            styleMask: [
                .titled,
                .closable,
                .miniaturizable
            ],
            backing: .buffered,
            defer: false
        )
        
        title = "KAI"
        isReleasedWhenClosed = false
       // backgroundColor = .windowBackgroundColor
        backgroundColor = .clear
        isOpaque = false
        contentViewController = MainViewController(updater: updater)
        center()
       // makeKeyAndOrderFront(nil)
    }
    
//    private func setupWindow() {
//        title = "KAI"
//        titlebarAppearsTransparent = false
//        isReleasedWhenClosed = false
//        backgroundColor = .windowBackgroundColor
//        center()
//    }
//    
//    private func setupContent() {
//        let rootView = NSView()
//        rootView.wantsLayer = true
//        rootView.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
//        
//        contentView = rootView
//    }
}
