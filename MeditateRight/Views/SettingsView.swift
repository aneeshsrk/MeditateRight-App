//
//  SettingsView.swift
//  MeditateRight
//
//  Total time (optional) with blurb: "Time meditated should not be the focus..."
//

import SwiftUI
import CoreData

struct SettingsView: View {
    let sessions: [MeditationSession]
    let onDismiss: () -> Void
    @AppStorage("openai_api_key") private var openAIAPIKey: String = ""
    @State private var profileName: String = ""
    @State private var showProfileSaved = false
    
    private var streak: Int {
        StreakAndTotalService.consecutiveDaysStreak(sessions: sessions)
    }
    
    private var totalSeconds: Int {
        StreakAndTotalService.totalMeditationSeconds(sessions: sessions)
    }
    
    private var totalTimeFormatted: String {
        let h = totalSeconds / 3600
        let m = (totalSeconds % 3600) / 60
        if h > 0 {
            return "\(h)h \(m)m"
        } else {
            return "\(m) min"
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("Display name", text: $profileName)
                        .textContentType(.name)
                    if let p = ProfileService.myProfile {
                        Text("App download date: \(p.appDownloadDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Button("Save profile") {
                        saveProfile()
                    }
                    .disabled(profileName.trimmingCharacters(in: .whitespaces).isEmpty)
                } header: {
                    Text("Profile")
                } footer: {
                    Text("Your name and download date are shown on your public profile. Add planned meditation times on the Home tab.")
                }
                Section {
                    HStack {
                        Text("Total time meditated")
                        Spacer()
                        Text(totalTimeFormatted)
                            .foregroundStyle(.secondary)
                    }
                } footer: {
                    Text("Time meditated should not be the focus. Approach every meditation as though it's your first.")
                }
                Section {
                    SecureField("OpenAI API key (optional)", text: $openAIAPIKey)
                        .textContentType(.password)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                } header: {
                    Text("Adaptive wisdom")
                } footer: {
                    Text("If set, the app uses AI to pick a wisdom quote that best fits your post-meditation survey. Otherwise a rule-based selection is used.")
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                profileName = ProfileService.myProfile?.name ?? ""
            }
            .alert("Profile saved", isPresented: $showProfileSaved) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your profile is updated. Others can see it in the Community tab.")
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: onDismiss)
                }
            }
        }
    }
    
    private func saveProfile() {
        let planned = ProfileService.myProfile?.plannedTimesToday ?? []
        ProfileService.createOrUpdateMyProfile(
            name: profileName.trimmingCharacters(in: .whitespaces),
            currentStreak: streak,
            plannedTimesToday: planned
        )
        showProfileSaved = true
    }
}
