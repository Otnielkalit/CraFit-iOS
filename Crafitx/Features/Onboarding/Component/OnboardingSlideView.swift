//
//  OnboardingPageView.swift
//  Crafitx
//
//  Created by otnielkalit on 13/04/26.
//

import SwiftUI

struct OnboardingSlideView: View {
    let title: String
    let description: String
    let highlightedText: String?
    let imageName: String
    var softenImageBackground: Bool = false
    var imageHeight: CGFloat = 300
    var imageHorizontalPadding: CGFloat = 0
    var imageTopPadding: CGFloat = 50
    var showActionButton: Bool = false
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 40) {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(height: imageHeight)
                .compositingGroup()
                .blendMode(softenImageBackground ? .screen : .normal)
                .background {
                    if softenImageBackground {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color.dsSurface.opacity(0.9))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(Color.dsBorder.opacity(0.9), lineWidth: 1)
                            )
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(.top, imageTopPadding)
                .padding(.horizontal, imageHorizontalPadding)

            VStack(spacing: 20) {
                Text(title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.dsTextPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(10)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(2)

                Text(styledDescription)
                    .font(.system(size: 18))
                    .multilineTextAlignment(.center)
                    .lineSpacing(14)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
            }
            .padding(.horizontal, 40)

            Spacer()

            if showActionButton {
                Button(action: {
                    action?()
                }) {
                    Text("Ayo Mulai")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.appTeal)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 30)
            }
        }
    }

    private var styledDescription: AttributedString {
        var fullText = AttributedString(description)

        fullText.foregroundColor = Color.dsTextSecondary.opacity(0.95)

        if let highlightedText {
            var highlight = AttributedString(highlightedText)
            highlight.foregroundColor = Color.appTeal
            fullText += highlight
        }

        return fullText
    }
}
