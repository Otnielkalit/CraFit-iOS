//
//  SessionSummaryView.swift
//  Crafitx
//
//  Created by otnielkalit on 19/04/26.
//

import SwiftUI

struct SessionSummaryView: View {
    let intensityBefore: Int
    let intensityAfter: Int
    let isSessionCompleted: Bool
    let onGoHome: () -> Void
    let onResumeAR: () -> Void
    
    @EnvironmentObject private var arSession: ARSessionStore
    
    var body: some View {
        AppBackground {
            VStack(spacing: 0) {
                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(Color.appTeal.opacity(0.1))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.appTeal)
                            .shadow(color: .appTeal.opacity(0.5), radius: 10)
                    }
                    
                    VStack(spacing: 8) {
                        Text(isSessionCompleted ? "Kamu berhasil!" : "Sesi dijeda")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.dsTextPrimary)
                        
                        Text(isSessionCompleted ? "Target durasi selesai. Kamu sudah melewati puncaknya." : "Kamu bisa lanjutkan kapan saja—waktunya masih ada.")
                            .font(.system(size: 16))
                            .foregroundColor(.dsTextSecondary)
                    }
                }
                .padding(.top, 30)

                HStack(spacing: 16) {
                    summaryStatCard(
                        title: "DURASI",
                        value: arSession.durationMinutesString,
                        sub: isSessionCompleted ? "✦ Selesai" : "⏳ Belum selesai",
                        icon: "timer"
                    )
                    summaryStatCard(
                        title: "OBJEK AR",
                        value: "\(arSession.objectsFound)",
                        sub: "🪄 Ditemukan",
                        icon: "sparkles"
                    )
                }
                .padding(.horizontal, 24)
                .padding(.top, 30)

                VStack(alignment: .leading, spacing: 15) {
                    Text("INTENSITAS CRAVING")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.5)
                        .foregroundColor(.dsTextSecondary.opacity(0.75))
                    
                    HStack(alignment: .center) {
                        HStack(spacing: 10) {
                            Text("\(intensityBefore)")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.dsTextSecondary.opacity(0.9))
                            Image(systemName: "chart.line.downtrend.xyaxis")
                                .foregroundColor(.appTeal)
                            Text("\(intensityAfter)")
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(.dsTextPrimary)
                        }
                        
                        Spacer()
                        
                        WaveShape()
                            .stroke(Color.appTeal, lineWidth: 3)
                            .frame(width: 100, height: 40)
                    }
                    
                    Text("\"Pikiranmu sekarang jauh lebih tenang dan jernih.\"")
                        .font(.system(size: 13))
                        .italic()
                        .foregroundColor(.dsTextSecondary.opacity(0.9))
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(Color.dsSurface.opacity(0.92))
                        .overlay(
                            RoundedRectangle(cornerRadius: 30, style: .continuous)
                                .stroke(Color.dsBorder.opacity(0.9), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 24)
                .padding(.top, 16)

                Spacer()
                VStack(spacing: 8) {
                    if isSessionCompleted {
                        Button(action: {
                            onGoHome()
                        }) {
                            Text("Kembali ke beranda")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color.appTeal)
                                .cornerRadius(30)
                        }
                    } else {
                        Button(action: {
                            onResumeAR()
                        }) {
                            Text("Kembali ke AR")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color.appTeal)
                                .cornerRadius(30)
                        }

                        Button(action: {
                            onGoHome()
                        }) {
                            Text("Kembali ke beranda")
                                .font(.system(size: 16, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .foregroundColor(.dsTextSecondary)
                                .padding(.vertical, 12)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    private func summaryStatCard(title: String, value: String, sub: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.dsTextSecondary.opacity(0.75))
            
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.dsTextPrimary)
            
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10))
                Text(sub)
                    .font(.system(size: 10))
            }
            .foregroundColor(.dsTextSecondary.opacity(0.95))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.dsSurface.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.dsBorder.opacity(0.9), lineWidth: 1)
                )
        )
    }
}

struct WaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height * 0.2))
        path.addCurve(to: CGPoint(x: rect.width, y: rect.height * 0.8),
                      control1: CGPoint(x: rect.width * 0.4, y: rect.height * 0.2),
                      control2: CGPoint(x: rect.width * 0.6, y: rect.height * 1.2))
        return path
    }
}

#Preview {
    NavigationStack {
        SessionSummaryView(
            intensityBefore: 8,
            intensityAfter: 3,
            isSessionCompleted: false,
            onGoHome: {},
            onResumeAR: {}
        )
            .environmentObject(ARSessionStore())
    }
}
