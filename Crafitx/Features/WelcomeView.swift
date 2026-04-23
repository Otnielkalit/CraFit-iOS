//
//  WelcomeView.swift
//  Crafitx
//
//  Created by otnielkalit on 16/04/26.
//

import SwiftUI

struct WelcomeView: View {
    @State private var navigateToOnboarding = false

    var body: some View {
        NavigationStack {
            AppBackground {
                VStack(alignment: .leading, spacing: 0) {
                    logoHeader.padding(.top, 20)

                    Spacer()

                    welcomeTextContext

                    Spacer()

                    actionButton
                        .padding(.bottom, 40)
                }
                .padding(.horizontal, 30)
            }
            .navigationDestination(isPresented: $navigateToOnboarding) {
                OnboardingView()
            }
        }
    }

    private var logoHeader: some View {
        HStack {
            Text("CraFit")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.appTeal, .appPurple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        }
    }

    private var welcomeTextContext: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Tarik Napas \nsejenak.")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.dsTextPrimary)

                Text("Kamu sudah \ndi sini.")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.appTeal)
            }

            Text("Langkah pertama sering kali yang paling sulit. Crafit hadir sebagai teman tenangmu melalui setiap dorongan, membantumu menemukan jalan kembali ke ketengan.")
                .font(.system(size: 18))
                .foregroundColor(.dsTextSecondary)
                .lineSpacing(8)
        }
    }

    private var actionButton: some View {
        VStack(spacing: 24) {
            PrimaryButton(title: "Lihat cara kerjanya", icon: "arrow.right") {
                navigateToOnboarding = true
            }
        }
    }
}

#Preview {
    WelcomeView()
}
