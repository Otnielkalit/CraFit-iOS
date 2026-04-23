//
//  SplashScreen.swift
//  Crafitx
//
//  Created by otnielkalit on 13/04/26.
//

import SwiftUI

struct SplashScreen: View {
    @State private var activeDotIndex = 0

    var body: some View {
        AppBackground {
            VStack {
                Spacer()
                VStack(spacing: 15) {
                    Text("CraFit")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.dsTextPrimary)

                    Text("Walk it Off")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.appSlogan)

                    loadingDots.padding(.top, 20)
                }
                Spacer()
            }
        }
    }

    private var loadingDots: some View {
        HStack(spacing: 8) {
            ForEach(0 ..< 3, id: \.self) { index in
                Circle().frame(width: 6, height: 6)
                    .foregroundColor(.appSlogan.opacity(activeDotIndex == index ? 1.0 : 0.3))
                    .animation(.easeInOut(duration: 0.5), value: activeDotIndex)
            }
        }
        .onAppear {
            startAnimation()
        }
    }

    private func startAnimation() {
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            activeDotIndex = (activeDotIndex + 1) % 3
        }
    }
}

#Preview {
    SplashScreen()
}
