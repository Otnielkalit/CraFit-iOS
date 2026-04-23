//
//  CrafitxApp.swift
//  Crafitx
//
//  Created by otnielkalit on 10/04/26.
//

import SwiftUI

@main
struct CrafitxApp: App {
    @State private var showSplashScreen = true
    var body: some Scene {
        WindowGroup {
            if showSplashScreen {
                SplashScreen()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                self.showSplashScreen = false
                            }
                        }
                    }
            } else {
                WelcomeView()
            }
        }
    }
}



