//
//  HomeView.swift
//  Crafitx
//
//  Created by otnielkalit on 18/04/26.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var arSession = ARSessionStore()
    @State private var navigateToARHowTo = false
    @AppStorage("user_goal") var savedGoal: String = "Hidup lebih sehat demi keluarga"
    
    var body: some View {
        NavigationStack {
            AppBackground {
                VStack(spacing: 0) {
                    goalBannerCard
                        .padding(.top, 20)
                    
                    Spacer(minLength: 28)
                    
                    heroFocusSection
                    
                    Spacer(minLength: 28)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 25)
                .padding(.bottom, 8)
            }
            .navigationDestination(isPresented: $navigateToARHowTo) {
                ARHowToView()
                    .environmentObject(arSession)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private var goalBannerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("TUJUANMU")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1)
                    .foregroundColor(.appPurple)
                Spacer()
                Image(systemName: "target")
                    .foregroundColor(.appPurple)
            }
            
            Text(savedGoal)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.dsTextPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(25)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(Color.dsSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 30)
                        .stroke(Color.dsBorder, lineWidth: 1)
                )
        )
    }
    
    private static let cravingCircleLabel = Color.white
    
    /// Tombol utama + petunjuk; bentuk dan warna disengaja sederhana.
    private var heroFocusSection: some View {
        VStack(spacing: 28) {
            cravingActionButton
            
            cravingHintCallout
        }
    }
    
    private var cravingHintCallout: some View {
        Text("Ketuk saat godaan muncul. Mari berjalan dan tenangkan pikiranmu.")
            .font(.system(size: 14, weight: .regular))
            .foregroundColor(.dsTextSecondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.dsSurfaceElevated)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.dsBorder, lineWidth: 1)
                    )
            )
    }
    
    private var cravingActionButton: some View {
        Button(action: { navigateToARHowTo = true }) {
            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .stroke(Self.cravingCircleLabel.opacity(0.45), lineWidth: 3)
                        .frame(width: 54, height: 54)
                    Circle()
                        .stroke(Self.cravingCircleLabel.opacity(0.65), lineWidth: 2.5)
                        .frame(width: 32, height: 32)
                    Circle()
                        .fill(Self.cravingCircleLabel.opacity(0.2))
                        .frame(width: 10, height: 10)
                }
                
                VStack(spacing: 5) {
                    Text("Aku sedang")
                    Text("craving sekarang")
                }
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Self.cravingCircleLabel)
                .multilineTextAlignment(.center)
            }
            .frame(width: 300, height: 300)
            .background(
                Circle()
                    .fill(Color.appTeal)
            )
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Aku sedang craving sekarang")
        .accessibilityHint("Ketuk untuk lihat cara pakai AR, lalu mulai")
        .shadow(color: Color.appTeal.opacity(0.25), radius: 18, x: 0, y: 10)
    }
}

#Preview {
    HomeView()
}
