//
//  TimerView.swift
//  MeditateRight
//
//  Analog-feel countdown timer; alarm from audio_assets (.mp4/.wav/.mp3). No flashy animations.
//

import SwiftUI
import AVFoundation
import CoreData

struct TimerView: View {
    @ObservedObject var appState: AppState
    let sessions: [MeditationSession]
    @Environment(\.managedObjectContext) private var viewContext
    
    @StateObject private var audioLibrary = AudioLibrary.shared
    @State private var selectedDurationMinutes: Int = 10
    @State private var selectedAlarmId: String?
    @State private var isRunning = false
    @State private var remainingSeconds: Int = 0
    @State private var timerTask: Task<Void, Never>?
    @State private var player: AVAudioPlayer?
    @State private var showLowWillpower = false
    @State private var syncedSession: AgreedSession?
    @State private var syncedSecondsRemaining: Int = 0
    @State private var syncedTimerTask: Task<Void, Never>?
    
    private let durationOptions = [1, 5, 10, 15, 20, 25, 30]
    
    private var isInSyncedWindow: Bool {
        guard let s = syncedSession else { return false }
        let now = Date()
        return now >= s.startTime && now < s.endTime
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                if isInSyncedWindow {
                    syncedSessionView
                } else if !isRunning {
                    durationPicker
                    alarmPicker
                    countdownCircle
                    startButton
                    lowWillpowerButton
                } else {
                    countdownCircle
                    pauseResumeButton
                }
            }
            .padding()
            .navigationTitle(syncedSession != nil && isInSyncedWindow ? "Synced session" : "Timer")
            .sheet(isPresented: $showLowWillpower) {
                LowWillpowerView(appState: appState, onDismiss: { showLowWillpower = false })
            }
            .onAppear {
                syncedSession = ProfileService.activeOrUpcomingSession()
                if let s = syncedSession, Date() >= s.startTime, Date() < s.endTime {
                    syncedSecondsRemaining = max(0, Int(s.endTime.timeIntervalSince(Date())))
                    if syncedTimerTask == nil { startSyncedCountdown() }
                }
                if let preset = appState.presetTimerMinutes {
                    selectedDurationMinutes = preset
                    appState.presetTimerMinutes = nil
                }
            }
            .onDisappear {
                timerTask?.cancel()
                timerTask = nil
                syncedTimerTask?.cancel()
                syncedTimerTask = nil
            }
        }
    }
    
    private var syncedSessionView: some View {
        VStack(spacing: 24) {
            Text("Meditating together")
                .font(.headline)
            Text("Session ends at \(syncedSession?.endTime.formatted(date: .omitted, time: .shortened) ?? "")")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 8)
                    .frame(width: 200, height: 200)
                let total = max(1, Int(syncedSession?.endTime.timeIntervalSince(syncedSession?.startTime ?? Date()) ?? 1))
                Circle()
                    .trim(from: 0, to: 1 - CGFloat(syncedSecondsRemaining) / CGFloat(total))
                    .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                Text(syncedTimeString)
                    .font(.system(size: 44, weight: .light, design: .rounded))
                    .monospacedDigit()
            }
            .frame(height: 220)
            if syncedTimerTask == nil && syncedSecondsRemaining > 0 {
                Button("Start synced countdown") {
                    startSyncedCountdown()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
    
    private var syncedTimeString: String {
        let m = syncedSecondsRemaining / 60
        let s = syncedSecondsRemaining % 60
        return String(format: "%d:%02d", m, s)
    }
    
    private func startSyncedCountdown() {
        guard let s = syncedSession else { return }
        let now = Date()
        syncedSecondsRemaining = max(0, Int(s.endTime.timeIntervalSince(now)))
        syncedTimerTask = Task { @MainActor in
            while syncedSecondsRemaining > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
                syncedSecondsRemaining = max(0, Int(s.endTime.timeIntervalSince(Date())))
            }
            await MainActor.run {
                playAlarm()
                syncedTimerTask = nil
                appState.lastCompletedDurationSeconds = Int(s.endTime.timeIntervalSince(s.startTime))
                appState.showReflectionAfterTimer = true
                saveSession(durationSeconds: Int(s.endTime.timeIntervalSince(s.startTime)))
            }
        }
    }
    
    private var durationPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Duration")
                .font(.headline)
            Picker("Minutes", selection: $selectedDurationMinutes) {
                ForEach(durationOptions, id: \.self) { m in
                    Text("\(m) min").tag(m)
                }
            }
            .pickerStyle(.segmented)
        }
    }
    
    private var alarmPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Alarm sound")
                .font(.headline)
            if audioLibrary.assets.isEmpty {
                Text("Add .mp4, .wav, or .mp3 files to the app’s audio_assets folder.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Picker("Alarm", selection: $selectedAlarmId) {
                    Text("None").tag(nil as String?)
                    ForEach(audioLibrary.assets) { asset in
                        Text(asset.displayName).tag(asset.id as String?)
                    }
                }
                .pickerStyle(.menu)
            }
        }
    }
    
    private var countdownCircle: some View {
        ZStack {
            if isRunning {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 8)
                    .frame(width: 200, height: 200)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
            } else {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 8)
                    .frame(width: 200, height: 200)
            }
            Text(timeString)
                .font(.system(size: 44, weight: .light, design: .rounded))
                .monospacedDigit()
        }
        .frame(height: 220)
    }
    
    private var progress: CGFloat {
        let total = selectedDurationMinutes * 60
        guard total > 0 else { return 0 }
        return CGFloat(total - remainingSeconds) / CGFloat(total)
    }
    
    private var timeString: String {
        let total = isRunning ? remainingSeconds : (selectedDurationMinutes * 60)
        let m = total / 60
        let s = total % 60
        return String(format: "%d:%02d", m, s)
    }
    
    private var startButton: some View {
        Button {
            startSession()
        } label: {
            Text("Start")
                .frame(maxWidth: .infinity)
                .padding()
        }
        .buttonStyle(.borderedProminent)
        .disabled(isRunning)
    }
    
    private var pauseResumeButton: some View {
        HStack(spacing: 16) {
            Button("Pause") {
                timerTask?.cancel()
                timerTask = nil
                isRunning = false
            }
            .buttonStyle(.bordered)
        }
    }
    
    private var lowWillpowerButton: some View {
        Button {
            showLowWillpower = true
        } label: {
            Text("I don't feel like meditating today.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    private func startSession() {
        remainingSeconds = selectedDurationMinutes * 60
        isRunning = true
        let totalSeconds = remainingSeconds
        timerTask = Task { @MainActor in
            while remainingSeconds > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
                remainingSeconds -= 1
            }
            await MainActor.run {
                playAlarm()
                isRunning = false
                timerTask = nil
                appState.lastCompletedDurationSeconds = totalSeconds
                appState.showReflectionAfterTimer = true
                saveSession(durationSeconds: totalSeconds)
            }
        }
    }
    
    private func playAlarm() {
        guard let id = selectedAlarmId,
              let asset = audioLibrary.assets.first(where: { $0.id == id }) else { return }
        do {
            player = try AVAudioPlayer(contentsOf: asset.url)
            player?.play()
        } catch {}
    }
    
    private func saveSession(durationSeconds: Int) {
        let session = MeditationSession(context: viewContext)
        session.date = Date()
        session.durationSeconds = Int32(durationSeconds)
        session.distractingThoughts = false
        session.restlessness = false
        session.physicality = false
        session.difficultyToDo = 0
        session.difficultyStick = 0
        session.painLevel = 0
        try? viewContext.save()
    }
}
