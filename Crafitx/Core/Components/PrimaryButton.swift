//
//  PrimaryButton.swift
//  Crafitx
//
//  Created by otnielkalit on 17/04/26.
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .fontWeight(.bold)
                if let iconName = icon {
                    Image(systemName: iconName)
                }
            }
            .font(.system(size: 18))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.appTeal)
            )
        }
    }
}
    