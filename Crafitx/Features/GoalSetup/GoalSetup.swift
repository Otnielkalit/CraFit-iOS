//
//  GoalSetup.swift
//  Crafitx
//
//  Created by otnielkalit on 13/04/26.
//

import SwiftUI

struct GoalItem: Identifiable, Hashable {
    let id: String
    let title: String
    let systemImage: String
    let accent: Color
}

struct GoalSetup: View {
    @State private var selectedGoalIds: Set<String> = []
    @State private var otherGoalText: String = ""
    @State private var navigateToHome = false

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
    ]

    private let goalItems: [GoalItem] = [
        GoalItem(id: "kesehatan", title: "Kesehatan", systemImage: "heart.fill", accent: .appTeal),
        GoalItem(id: "keluarga", title: "Keluarga", systemImage: "figure.2.and.child.holdinghands", accent: .appPurple),
        // Keep accents within the same calm palette (avoid warm orange in light mode).
        GoalItem(id: "finansial", title: "Finansial", systemImage: "wallet.pass.fill", accent: .appPurple.opacity(0.85)),
        GoalItem(id: "fokus", title: "Fokus & Produktivitas", systemImage: "bolt.fill", accent: .appTeal),
        GoalItem(id: "percayaDiri", title: "Kepercayaan Diri", systemImage: "figure.mind.and.body", accent: .appPurple),
        GoalItem(id: "tidur", title: "Tidur Lebih Baik", systemImage: "moon.fill", accent: .appTeal),
    ]

    var body: some View {
        AppBackground {
            VStack(alignment: .leading, spacing: 0) {
                headerSection

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(goalItems) { item in
                                GoalCard(item: item, isSelected: selectedGoalIds.contains(item.id)) {
                                    if selectedGoalIds.contains(item.id) {
                                        selectedGoalIds.remove(item.id)
                                    } else {
                                        selectedGoalIds.insert(item.id)
                                    }
                                }
                            }
                        }

                        manualInputSection
                    }
                    .padding(.top, 8)
                }

                Spacer(minLength: 16)

                PrimaryButton(title: "Simpan tujuanku", icon: "arrow.right") {
                    saveAndContinue()
                }
                .disabled(selectedGoalIds.isEmpty && otherGoalText.isEmpty)
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 24)
        }
        .navigationDestination(isPresented: $navigateToHome) {
            HomeView()
        }
    }

    private func saveAndContinue() {
        // Logika Penggabungan Data (Backend Mindset)
        let selectedTitles = goalItems.filter { selectedGoalIds.contains($0.id) }.map { $0.title }
        let allGoals = selectedTitles + (otherGoalText.isEmpty ? [] : [otherGoalText])

        let finalGoalString = allGoals.joined(separator: ", ")

        // Simpan ke Key-Value Store iPhone
        UserDefaults.standard.set(finalGoalString, forKey: "user_goal")

        navigateToHome = true
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Kenapa kamu mau berubah?")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(Color.dsTextPrimary)

            Text("Pilih apa yang paling berarti buatmu.")
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(Color.dsTextSecondary)
        }
        .padding(.top, 28)
        .padding(.bottom, 8)
    }

    private var manualInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tujuan Lainnya")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.dsTextPrimary)

            TextField("Tuliskan alasanmu di sini...", text: $otherGoalText)
                .padding()
                .background(Color.dsSurface.opacity(0.92))
                .cornerRadius(16)
                .foregroundColor(.dsTextPrimary)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(otherGoalText.isEmpty ? Color.dsBorder.opacity(0.9) : Color.appTeal, lineWidth: 1)
                )
        }
    }
}

#Preview {
    GoalSetup()
}
