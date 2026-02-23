//
//  ReflectionView.swift
//  MeditateRight
//
//  Post-meditation: "What did you notice?", toggles, difficulty/pain ratings, no-judgment messaging.
//

import SwiftUI
import CoreData

struct ReflectionView: View {
    @ObservedObject var appState: AppState
    let durationSeconds: Int
    let onDismiss: () -> Void
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var distractingThoughts = false
    @State private var restlessness = false
    @State private var physicality = false
    @State private var difficultyToDo: Double = 5
    @State private var difficultyStick: Double = 5
    @State private var painLevel: Double = 5
    @State private var freeText: String = ""
    @State private var adaptiveWisdom: String?
    @State private var isLoadingWisdom = false
    
    private let dictum = "There is no such thing as a bad meditation."
    private let elaboration = "If you spent 20 minutes being distracted and realized it 20 times, you didn't \"fail.\" You performed 20 \"reps\" of mindfulness by noticing the distraction. A \"bad\" meditation is only the one you didn't do. The struggle is meditation."
    private let painMessage = "Reminder: Pain is inevitable. But the more you watch the pain's birth and death, the more you internalize its transitory nature."
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("What did you notice?")
                        .font(.title2.bold())
                    concernToggles
                    difficultyRatings
                    freeTextField
                    getReflectionButton
                    if isLoadingWisdom {
                        HStack(spacing: 8) {
                            ProgressView()
                            Text("Ranking wisdom for you…")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    }
                    if let wisdom = adaptiveWisdom {
                        adaptiveWisdomSection(wisdom)
                    }
                    dictumSection
                    if painLevel >= 7 {
                        painMessageSection
                    }
                }
                .padding()
            }
            .navigationTitle("Reflection")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        saveReflection()
                        onDismiss()
                    }
                }
            }
        }
    }
    
    private var freeTextField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Specify your state further (optional)")
                .font(.headline)
            TextEditor(text: $freeText)
                .frame(minHeight: 80)
                .padding(8)
                .background(Color(.tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.separator), lineWidth: 0.5)
                )
        }
    }
    
    private var getReflectionButton: some View {
        Button {
            fetchAdaptiveWisdom()
        } label: {
            Label("Get reflection", systemImage: "sparkles")
                .frame(maxWidth: .infinity)
                .padding()
        }
        .buttonStyle(.borderedProminent)
        .disabled(isLoadingWisdom)
    }
    
    private func adaptiveWisdomSection(_ wisdom: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("For you")
                .font(.headline)
            Text(wisdom)
                .font(.body)
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.accentColor.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func fetchAdaptiveWisdom() {
        isLoadingWisdom = true
        let response = SurveyResponse(
            distractingThoughts: distractingThoughts,
            restlessness: restlessness,
            physicality: physicality,
            difficultyToDo: difficultyToDo,
            difficultyStick: difficultyStick,
            painLevel: painLevel,
            freeText: freeText
        )
        Task { @MainActor in
            let wisdom = await AdaptiveWisdomService.selectWisdom(for: response)
            adaptiveWisdom = wisdom
            isLoadingWisdom = false
        }
    }
    
    private var concernToggles: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Common concerns")
                .font(.headline)
            Toggle("Lots of Distracting Thoughts", isOn: $distractingThoughts)
            Toggle("Inability to Sit Still / Restlessness", isOn: $restlessness)
            Toggle("Physicality (Itching, leg cramps, mouth watering)", isOn: $physicality)
        }
    }
    
    private var difficultyRatings: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How difficult was it? (1 = very easy, 10 = very hard)")
                .font(.headline)
            ratingRow(label: "To do the meditation", value: $difficultyToDo)
            ratingRow(label: "To stick with it for the full time", value: $difficultyStick)
            ratingRow(label: "How painful the overall experience was", value: $painLevel)
        }
    }
    
    private func ratingRow(label: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.subheadline)
            Slider(value: value, in: 1...10, step: 1)
            Text("\(Int(value.wrappedValue))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
    
    private var dictumSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(dictum)
                .font(.headline)
            Text(elaboration)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var painMessageSection: some View {
        Text(painMessage)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.tertiarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func saveReflection() {
        let request = MeditationSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \MeditationSession.date, ascending: false)]
        request.fetchLimit = 1
        guard let session = try? viewContext.fetch(request).first else { return }
        session.distractingThoughts = distractingThoughts
        session.restlessness = restlessness
        session.physicality = physicality
        session.difficultyToDo = Int16(difficultyToDo)
        session.difficultyStick = Int16(difficultyStick)
        session.painLevel = Int16(painLevel)
        try? viewContext.save()
    }
}
