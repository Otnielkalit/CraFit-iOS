//
//  GoalCard.swift
//  Crafitx
//
//  Created by otnielkalit on 19/04/26.
//

import SwiftUI

struct GoalCard: View {
    let item: GoalItem
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                // Ikon Section
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(isSelected ? Color.white.opacity(0.18) : item.accent.opacity(0.16))
                        .frame(width: 48, height: 48)

                    Image(systemName: item.systemImage)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(isSelected ? Color.white : item.accent)
                }

                Text(item.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(isSelected ? Color.white : Color.dsTextPrimary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true) // Mencegah teks terpotong
                
                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(isSelected ? Color.appTeal : Color.dsSurface.opacity(0.92))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.dsBorder.opacity(0.9), lineWidth: isSelected ? 0 : 1)
                    )
            }
        }
        .buttonStyle(.plain) // Penting agar tidak ada efek highlight abu-abu default
    }
}
