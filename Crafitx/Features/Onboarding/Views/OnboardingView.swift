//
//  OnboardingContainer.swift
//  Crafitx
//
//  Created by otnielkalit on 13/04/26.
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var navigateToGoalSetup = false

    var body: some View {
        NavigationStack {
            AppBackground {
                ZStack {
                    onboardingBackground

                    VStack(spacing: 0) {
                        TabView(selection: $currentPage) {
                            OnboardingSlideView(
                                title: "Craving itu sinyal,\nbukan perintah.",
                                description: "Otak kamu meminta reward cepat. Rasanya kuat  tapi hanya \nsementara. ",
                                highlightedText: "Kamu selalu punya kendali.",
                                imageName: "brainOnboarding",
                                softenImageBackground: true
                            ).tag(0)

                            OnboardingSlideView(
                                title: "Puncaknya hanya 3 menit.",
                                description: "Craving mencapai puncak dalam 3 menit, lalu turun. Kalau kamu bisa melewati 15 menit pertama, craving itu akan melemah dengan ",
                                highlightedText: "sendirinya.",
                                imageName: "graficOnboarding",
                                imageHeight: 280,
                                imageHorizontalPadding: 26,
                                imageTopPadding: 34
                            ).tag(1)

                            OnboardingSlideView(
                                title: "Jalan. Temukan. Lupa.",
                                description: "Crafit menempatkan objek-objek ajaib di sekitarmu. Kejar mereka, bergerak aktif, dan rasakan pikiranmu menjadi lebih tenang dalam hitungan ",
                                highlightedText: "menit.",
                                imageName: "AROnboarding",
                                imageHeight: 340,
                                imageHorizontalPadding: 18,
                                imageTopPadding: 34
                            ).tag(2)
                        }
                        .tabViewStyle(.page(indexDisplayMode: .never))

                        footerSection
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("CraFit")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.appTeal, .appPurple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
            }
            .navigationDestination(isPresented: $navigateToGoalSetup) {
                GoalSetup()
            }
        }
    }

    var footerSection: some View {
        VStack(spacing: 24) {
            HStack(spacing: 8) {
                ForEach(0 ..< 3, id: \.self) { index in
                    Capsule()
                        .frame(width: currentPage == index ? 30 : 8, height: 8)
                        .foregroundColor(currentPage == index ? .appTeal : .dsTextSecondary.opacity(0.25))
                        .animation(.spring(), value: currentPage)
                }
            }

            Button {
                if currentPage < 2 {
                    currentPage += 1
                } else {
                    navigateToGoalSetup = true
                }
            } label: {
                Text(currentPage == 2 ? "Ayo Mulai" : "Selanjutnya")
                    .font(.system(size: 22, weight: .bold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.appTeal)
            .controlSize(.large)
            .padding(.horizontal, 30)
            .padding(.bottom, 20)
        }
    }

    private var onboardingBackground: some View {
        Color.dsBackground
            .ignoresSafeArea()
    }
}

#Preview {
    OnboardingView()
}
