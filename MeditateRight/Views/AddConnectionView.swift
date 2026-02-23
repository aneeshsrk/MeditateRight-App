//
//  AddConnectionView.swift
//  MeditateRight
//
//  Add a connection by their user ID (share yours so they can add you back).
//

import SwiftUI

struct AddConnectionView: View {
    let onAdded: () -> Void
    let onDismiss: () -> Void
    @State private var otherUserId: String = ""
    @State private var otherName: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Your user ID (share this so others can add you)")
                        .font(.caption)
                    Text(ProfileService.myUserId)
                        .font(.caption2)
                        .textSelection(.enabled)
                }
                Section("Add connection") {
                    TextField("Their user ID", text: $otherUserId)
                        .textContentType(.username)
                        .autocapitalization(.none)
                    TextField("Display name", text: $otherName)
                        .textContentType(.name)
                }
            }
            .navigationTitle("Add connection")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onDismiss)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addConnection()
                    }
                    .disabled(otherUserId.trimmingCharacters(in: .whitespaces).isEmpty || otherUserId == ProfileService.myUserId)
                }
            }
        }
    }
    
    private func addConnection() {
        let id = otherUserId.trimmingCharacters(in: .whitespaces)
        let name = otherName.trimmingCharacters(in: .whitespaces).isEmpty ? "Meditator" : otherName
        ProfileService.addConnection(userId: id, name: name)
        onAdded()
        onDismiss()
    }
}
