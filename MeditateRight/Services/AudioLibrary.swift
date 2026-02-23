//
//  AudioLibrary.swift
//  MeditateRight
//
//  Loads alarm audio from Bundle's audio_assets folder. Supports .mp4 (audio), .wav, .mp3.
//

import Foundation
import AVFoundation
import Combine

struct AudioAsset: Identifiable {
    let id: String
    let displayName: String
    let url: URL
}

@MainActor
final class AudioLibrary: ObservableObject {
    static let shared = AudioLibrary()
    private static let folderName = "audio_assets"
    private static let allowedExtensions = ["mp4", "wav", "mp3"]
    
    @Published private(set) var assets: [AudioAsset] = []
    
    private init() {
        loadAssets()
    }
    
    func loadAssets() {
        let paths = Bundle.main.paths(forResourcesOfType: nil, inDirectory: AudioLibrary.folderName)
        assets = paths
            .map { URL(fileURLWithPath: $0) }
            .filter { AudioLibrary.allowedExtensions.contains($0.pathExtension.lowercased()) }
            .map { url in
                AudioAsset(
                    id: url.lastPathComponent,
                    displayName: url.deletingPathExtension().lastPathComponent,
                    url: url
                )
            }
            .sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
    }
    
    /// Use this URL with AVPlayer or AVAudioPlayer for the selected alarm.
    func url(for asset: AudioAsset?) -> URL? {
        asset?.url
    }
}
