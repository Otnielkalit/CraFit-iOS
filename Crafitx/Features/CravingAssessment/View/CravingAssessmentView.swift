//
//  CravingAssessmentView.swift
//  Crafitx
//

import SwiftUI

struct CravingAssessmentView: View {
    @State private var intensity: Double = 5.0
    @State private var navigateToWalking = false
    @Environment(\.dismiss) var dismiss
    @AppStorage("user_goal") var savedGoal: String = "Kesehatan"
    
    private var currentColor: Color {
        switch Int(intensity) {
        case 1...3: return .appTeal
        case 4...6: return .appPurple
        case 7...8: return .appTeal.opacity(0.9)
        case 9...10: return .appPurple.opacity(0.9)
        default: return .appTeal
        }
    }
    
    var body: some View {
        AppBackground {
            VStack(spacing: 0) {
                ZStack(alignment: .top) {
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.dsTextPrimary)
                                .frame(width: 44, height: 44)
                                .background(Circle().fill(Color.dsSurface))
                                .overlay(Circle().stroke(Color.dsBorder, lineWidth: 1))
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    
                    VStack(spacing: 12) {
                        Text("Tenang, ini pasti\nakan berlalu.")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(.dsTextPrimary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Text("Cukup gerakkan badanmu sebentar,\ndan rasakan dorongan itu perlahan sirna.")
                            .font(.system(size: 16))
                            .foregroundColor(.dsTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                    .padding(.top, 60)
                }
                .padding(.top, 10)
                
                Text("Kamu hebat sudah bertahan sejauh ini.")
                    .font(.system(size: 14, weight: .medium))
                    .italic()
                    .foregroundColor(.dsTextSecondary.opacity(0.85))
                    .padding(.top, 16)
                
                Spacer().frame(height: 32)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("ALASANMU BERTAHAN")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.5)
                        .foregroundColor(.appPurple)
                    
                    Text(savedGoal)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.dsTextPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.dsSurface)
                        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.dsBorder, lineWidth: 1))
                )
                .padding(.horizontal, 24)
                
                Spacer().frame(height: 20)
                
                VStack(spacing: 0) {
                    HStack {
                        Text("Gimana rasanya sekarang?")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.dsTextSecondary)
                        
                        Spacer()
                        
                        HStack(spacing: 6) {
                            Text(intensityLabel(for: intensity))
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(currentColor) // Dinamis
                            
                            Text("\(Int(intensity))")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 24, height: 24)
                                .background(Circle().fill(currentColor)) // Dinamis
                        }
                    }
                    
                    VStack(spacing: -5) {
                        Text("\(Int(intensity))")
                            .font(.system(size: 90, weight: .bold, design: .rounded))
                            .foregroundColor(currentColor) // Dinamis
                        
                        Text("skala intensitas")
                            .font(.system(size: 14))
                            .foregroundColor(.dsTextSecondary.opacity(0.85))
                    }
                    .padding(.vertical, 10)
                    
                    CustomSlider(value: $intensity, range: 1...10, accentColor: currentColor)
                        .frame(height: 30)
                    
                    HStack {
                        Text("Masih Aman")
                        Spacer()
                        Text("Lagi Kuat Banget")
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.dsTextSecondary.opacity(0.85))
                    .padding(.top, 12)
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 32)
                        .fill(Color.dsSurface)
                        .overlay(RoundedRectangle(cornerRadius: 32).stroke(Color.dsBorder, lineWidth: 1))
                )
                .padding(.horizontal, 24)
                
                Spacer()
                
                Button(action: {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    navigateToWalking = true
                }) {
                    HStack(spacing: 12) {
                        Text("Ayo, kita lalui ini bareng-bareng")
                        Image(systemName: "figure.walk")
                    }
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(Color.appTeal)
                    .cornerRadius(25)
                    .shadow(color: Color.appTeal.opacity(0.18), radius: 14, y: 10)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $navigateToWalking) {
            ARDistractionView(intensityBefore: Int(intensity))
        }
    }
    
    private func intensityLabel(for value: Double) -> String {
        switch Int(value) {
        case 1...3: return "Biasa Saja"
        case 4...6: return "Lagi Kerasa"
        case 7...8: return "Cukup Berat"
        case 9...10: return "Gawat Banget"
        default: return "Lagi Kerasa"
        }
    }
}

struct CustomSlider: View {
    @Binding var value: Double
    var range: ClosedRange<Double>
    var accentColor: Color
    
    var body: some View {
        GeometryReader { geometry in
            let percentage = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
            let thumbWidth: CGFloat = 28
            let trackWidth = geometry.size.width
            let activeWidth = max(0, min(trackWidth - thumbWidth, (trackWidth - thumbWidth) * CGFloat(percentage)))
            
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.dsBorder.opacity(0.5))
                    .frame(height: 8)
                
                Capsule()
                    .fill(accentColor)
                    .frame(width: activeWidth + thumbWidth / 2, height: 8)
                    .animation(.spring(), value: accentColor)
                
                Circle()
                    .fill(accentColor)
                    .frame(width: thumbWidth, height: thumbWidth)
                    .overlay(
                        Circle()
                            .stroke(Color.dsSurface, lineWidth: 2)
                    )
                    .shadow(color: accentColor.opacity(0.6), radius: 8)
                    .offset(x: activeWidth)
                    .animation(.spring(), value: accentColor)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { gesture in
                                let xOffset = gesture.location.x - thumbWidth / 2
                                let newPercentage = xOffset / (trackWidth - thumbWidth)
                                let clampedPercentage = max(0, min(1, newPercentage))
                                let rawValue = range.lowerBound + Double(clampedPercentage) * (range.upperBound - range.lowerBound)
                                
                                let newValue = round(rawValue)
                                if newValue != value {
                                    UISelectionFeedbackGenerator().selectionChanged()
                                    self.value = newValue
                                }
                            }
                    )
            }
            .frame(height: geometry.size.height, alignment: .center)
        }
    }
}

#Preview {
    CravingAssessmentView()
}
