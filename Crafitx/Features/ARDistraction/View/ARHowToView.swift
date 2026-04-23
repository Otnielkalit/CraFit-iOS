//
//  ARHowToView.swift
//  Crafitx
//
//  Created by Cursor on 23/04/26.
//

import SwiftUI

struct ARHowToView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var arSession: ARSessionStore
    @State private var page = 0
    @State private var navigateToAR = false

    private let pages: [ARHowToPage] = [
        .init(
            title: "Arahkan kamera",
            description: "Gerakkan HP pelan untuk memindai area di sekitarmu.",
            systemImage: "camera.viewfinder"
        ),
        .init(
            title: "Cari permukaan datar",
            description: "Saat permukaan terdeteksi, objek akan muncul di dekatmu.",
            systemImage: "square.dashed.inset.filled"
        ),
        .init(
            title: "Jalan & kejar objek",
            description: "Bergerak ringan. Fokus pada misi kecil ini sampai craving turun.",
            systemImage: "figure.walk"
        ),
    ]

    var body: some View {
        AppBackground {
            VStack(spacing: 0) {
                header
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                        pageView(item)
                            .tag(index)
                            .padding(.horizontal, 24)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .padding(.top, 18)

                footer
                    .padding(.horizontal, 24)
                    .padding(.bottom, 18)
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $navigateToAR) {
            ARDistractionView()
                .environmentObject(arSession)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Cara pakai AR")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.dsTextPrimary)

                Text("Ikuti langkah singkat ini sebelum mulai.")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.dsTextSecondary)
            }

            Spacer()

            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.dsTextPrimary)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color.dsSurface))
                    .overlay(Circle().stroke(Color.dsBorder, lineWidth: 1))
            }
            .accessibilityLabel("Tutup")
        }
    }

    private func pageView(_ item: ARHowToPage) -> some View {
        VStack(spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.dsSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(Color.dsBorder, lineWidth: 1)
                    )

                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color.appTeal.opacity(0.12))
                            .frame(width: 94, height: 94)

                        Image(systemName: item.systemImage)
                            .font(.system(size: 38, weight: .semibold))
                            .foregroundColor(.appTeal)
                    }

                    VStack(spacing: 10) {
                        Text(item.title)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.dsTextPrimary)

                        Text(item.description)
                            .font(.system(size: 15))
                            .foregroundColor(.dsTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 6)
                    }
                }
                .padding(26)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 320)

            hintCard
        }
    }

    private var hintCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "hand.tap.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.appPurple)
                .padding(.top, 2)

            Text("Pastikan kamu berada di tempat aman dan cukup terang. Kalau kamera diminta izin, pilih “Allow”.")
                .font(.system(size: 14))
                .foregroundColor(.dsTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.dsSurfaceElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.dsBorder, lineWidth: 1)
                )
        )
    }

    private var footer: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Capsule()
                        .fill(index == page ? Color.appTeal : Color.dsBorder)
                        .frame(width: index == page ? 26 : 8, height: 8)
                        .animation(.spring(response: 0.35, dampingFraction: 0.9), value: page)
                }
            }

            Button {
                if page < pages.count - 1 {
                    page += 1
                } else {
                    arSession.start()
                    navigateToAR = true
                }
            } label: {
                HStack(spacing: 10) {
                    Text(page == pages.count - 1 ? "Mulai AR" : "Lanjut")
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.appTeal)
                )
            }

            Button {
                arSession.start()
                navigateToAR = true
            } label: {
                Text("Lewati")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.dsTextSecondary)
                    .padding(.vertical, 8)
            }
        }
    }
}

private struct ARHowToPage: Hashable {
    let title: String
    let description: String
    let systemImage: String
}

#Preview {
    NavigationStack {
        ARHowToView()
            .environmentObject(ARSessionStore())
    }
}

