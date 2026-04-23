//
//  AppBackground.swift
//  Crafitx
//
//  Created by otnielkalit on 13/04/26.
//

import SwiftUI

struct AppBackground<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content){
        self.content = content()
    }
    
    var body: some View {
        ZStack {
            Color.dsBackground
                .ignoresSafeArea()
            content
        }
    }
}
