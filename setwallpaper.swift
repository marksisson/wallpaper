#!/usr/bin/env swift

import Foundation
import AppKit

func printUsage() {
    let executable = (CommandLine.arguments.first as NSString?)?.lastPathComponent ?? "setwallpaper"
    print("""
    Usage:
      \(executable) <image-path-or-file-url>

    Examples:
      \(executable) /Users/me/Pictures/wallpaper.jpg
      \(executable) file:///Users/me/Pictures/wallpaper.png
    """)
}

guard CommandLine.arguments.count == 2 else {
    printUsage()
    exit(1)
}

let argument = CommandLine.arguments[1]

// Support both plain paths and file:// URLs
let imageURL: URL
if argument.hasPrefix("file://") {
    guard let url = URL(string: argument) else {
        print("Invalid file URL.")
        exit(1)
    }
    imageURL = url
} else {
    imageURL = URL(fileURLWithPath: argument)
}

guard FileManager.default.fileExists(atPath: imageURL.path) else {
    print("File does not exist at path: \(imageURL.path)")
    exit(1)
}

let workspace = NSWorkspace.shared
let screens = NSScreen.screens

if screens.isEmpty {
    print("No screens detected.")
    exit(1)
}

var hadError = false

for screen in screens {
    do {
        try workspace.setDesktopImageURL(
            imageURL,
            for: screen,
            options: [:]
        )
    } catch {
        hadError = true
        print("Failed to set wallpaper for screen \(screen): \(error)")
    }
}

if hadError {
    exit(1)
} else {
    print("Wallpaper set successfully on \(screens.count) screen(s).")
}

