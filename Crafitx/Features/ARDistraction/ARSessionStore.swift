import Foundation
import SwiftUI
import Combine

enum ARHuntAsset: String, CaseIterable, Identifiable {
    case cosmonautSuit = "CosmonautSuit_en"
    case lunarRover = "LunarRover_English"
    case hab = "hab_en"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cosmonautSuit: return "Astronaut"
        case .lunarRover: return "Lunar Rover"
        case .hab: return "Habitat"
        }
    }

    var systemImage: String {
        switch self {
        case .cosmonautSuit: return "person.fill"
        case .lunarRover: return "car.fill"
        case .hab: return "house.fill"
        }
    }
}

final class ARSessionStore: ObservableObject {
    @Published var remainingSeconds: Int
    @Published var objectsFound: Int
    @Published var isRunning: Bool

    // AR hunt state
    @Published var selectedAsset: ARHuntAsset? = nil
    @Published var targetWorldPosition: SIMD3<Float>? = nil
    @Published var arrowAngleRadians: Double = 0 // UI rotation angle
    @Published var arrowDistanceMeters: Double? = nil
    @Published var isArrowDismissed: Bool = false
    @Published var didReachTarget: Bool = false
    @Published var didSpawnTarget: Bool = false

    let totalSeconds: Int

    init(totalSeconds: Int = 15 * 60) {
        self.totalSeconds = totalSeconds
        self.remainingSeconds = totalSeconds
        self.objectsFound = 0
        self.isRunning = false
    }

    var elapsedSeconds: Int { max(0, totalSeconds - remainingSeconds) }
    var isCompleted: Bool { remainingSeconds <= 0 }

    var remainingTimeString: String {
        let minutes = max(0, remainingSeconds) / 60
        let seconds = max(0, remainingSeconds) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var durationMinutesString: String {
        let minutes = max(1, Int(round(Double(elapsedSeconds) / 60.0)))
        return "\(minutes) min"
    }

    func start() {
        guard !isCompleted else { return }
        isRunning = true
    }

    func pause() {
        isRunning = false
    }

    func reset() {
        isRunning = false
        remainingSeconds = totalSeconds
        objectsFound = 0
        selectedAsset = nil
        targetWorldPosition = nil
        arrowAngleRadians = 0
        arrowDistanceMeters = nil
        isArrowDismissed = false
        didReachTarget = false
        didSpawnTarget = false
    }

    func tick() {
        guard isRunning, remainingSeconds > 0 else { return }
        remainingSeconds -= 1
        if remainingSeconds <= 0 {
            remainingSeconds = 0
            isRunning = false
        }
    }
}

