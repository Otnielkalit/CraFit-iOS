//
//  ARDistractionView.swift
//  Crafitx
//
//  Created by otnielkalit on 19/04/26.
//

import ARKit
import RealityKit
import SwiftUI
import Combine

struct ARViewContainer: UIViewRepresentable {
    @EnvironmentObject private var arSession: ARSessionStore

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        arView.automaticallyConfigureSession = false
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        arView.session.run(config)
        context.coordinator.attach(arView: arView, store: arSession)
        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        context.coordinator.updateSelectionIfNeeded(store: arSession)
    }

    final class Coordinator {
        private weak var arView: ARView?
        private weak var store: ARSessionStore?
        private var updateSub: Cancellable?

        private var currentAsset: ARHuntAsset? = nil
        private var currentAnchor: AnchorEntity? = nil

        func attach(arView: ARView, store: ARSessionStore) {
            self.arView = arView
            self.store = store

            updateSub = arView.scene.subscribe(to: SceneEvents.Update.self) { [weak self] _ in
                self?.updateArrow()
            }
        }

        func updateSelectionIfNeeded(store: ARSessionStore) {
            guard let arView else { return }
            guard let selected = store.selectedAsset else { return }

            // Spawn only once per selection.
            if currentAsset == selected, store.didSpawnTarget { return }
            currentAsset = selected
            store.didSpawnTarget = true
            store.isArrowDismissed = false
            store.didReachTarget = false
            store.arrowDistanceMeters = nil

            // Remove previous anchor if any.
            if let currentAnchor {
                currentAnchor.removeFromParent()
                self.currentAnchor = nil
            }

            Task { @MainActor in
                do {
                    let entity: Entity
                    if let url = Bundle.main.url(forResource: selected.rawValue, withExtension: "reality") {
                        entity = try await Entity(contentsOf: url)
                    } else {
                        entity = try await Entity(named: selected.rawValue, in: .main)
                    }

                    // Bigger so it's obvious on first run.
                    entity.scale = SIMD3<Float>(repeating: 0.85)

                    // Place it once in world space so the camera can move while the object stays fixed.
                    // Prefer a raycast hit (estimated plane) from a few random screen points; fallback to a random spot in front of camera.
                    let results = randomHorizontalRaycastResults(in: arView, attempts: 12)

                    let anchor: AnchorEntity
                    if let first = results.first {
                        anchor = AnchorEntity(world: first.worldTransform)
                        entity.position = SIMD3<Float>(0, 0.02, 0)
                    } else {
                        // Randomize slightly so each app run feels fresh.
                        let angle = Float.random(in: 0..<(2 * .pi))
                        let radius = Float.random(in: 0.15...0.45)
                        let x = cos(angle) * radius
                        let z = -Float.random(in: 0.7...1.0)

                        var t = matrix_identity_float4x4
                        t.columns.3.x = x
                        t.columns.3.y = -0.1
                        t.columns.3.z = z
                        let world = arView.cameraTransform.matrix * t
                        anchor = AnchorEntity(world: world)
                        entity.position = SIMD3<Float>(0, 0, 0)
                    }

                    anchor.addChild(entity)
                    arView.scene.addAnchor(anchor)

                    // Save target position for arrow.
                    let w = anchor.transform.matrix
                    let pos = SIMD3<Float>(w.columns.3.x, w.columns.3.y, w.columns.3.z)
                    store.targetWorldPosition = pos
                    self.currentAnchor = anchor
                } catch {
                    assertionFailure("Gagal memuat CosmonautSuit_en.reality: \(error)")
                    store.didSpawnTarget = false
                }
            }
        }

        @MainActor
        private func randomHorizontalRaycastResults(in arView: ARView, attempts: Int) -> [ARRaycastResult] {
            guard arView.bounds.width > 0, arView.bounds.height > 0 else { return [] }

            // Bias towards the lower half of the screen so placements tend to land on the floor/table in view.
            // We still keep it random to avoid repetitive placement.
            var all: [ARRaycastResult] = []
            all.reserveCapacity(attempts)

            for _ in 0..<attempts {
                let x = CGFloat.random(in: arView.bounds.width * 0.2 ... arView.bounds.width * 0.8)
                let y = CGFloat.random(in: arView.bounds.height * 0.45 ... arView.bounds.height * 0.8)
                let p = CGPoint(x: x, y: y)
                let hits = arView.raycast(from: p, allowing: .estimatedPlane, alignment: .horizontal)
                if let first = hits.first {
                    all.append(first)
                    break
                }
            }

            return all
        }

        private func updateArrow() {
            guard let arView, let store else { return }
            guard let target = store.targetWorldPosition else { return }

            // Camera position and forward direction.
            let cam = arView.cameraTransform
            let camPos = cam.translation
            let camForward = cam.matrix.columns.2 // +Z points backward; forward is -Z
            let forward = SIMD3<Float>(-camForward.x, -camForward.y, -camForward.z)

            // Vector from camera to target, flattened to horizontal plane.
            var toTarget = target - camPos
            toTarget.y = 0
            let f = SIMD3<Float>(forward.x, 0, forward.z)

            let fNorm = simd_length(f)
            let tNorm = simd_length(toTarget)
            guard fNorm > 0.0001, tNorm > 0.0001 else { return }

            let fUnit = f / fNorm
            let tUnit = toTarget / tNorm

            // Signed angle using cross product Y.
            let crossY = fUnit.x * tUnit.z - fUnit.z * tUnit.x
            let dot = max(-1, min(1, fUnit.x * tUnit.x + fUnit.z * tUnit.z))
            let angle = atan2(crossY, dot) // radians
            store.arrowAngleRadians = Double(angle)

            // Distance (horizontal) to target
            store.arrowDistanceMeters = Double(tNorm)
            if tNorm <= 0.9, store.didReachTarget == false {
                store.didReachTarget = true
                store.isArrowDismissed = true
                // Count as found once you get close enough.
                store.objectsFound += 1
            }
        }
    }
}

struct ARDistractionView: View {
    @EnvironmentObject private var arSession: ARSessionStore
    @State private var navigateToSummary = false
    @State private var navigateToHome = false
    
    var intensityBefore: Int = 5
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            ARViewContainer()
                .edgesIgnoringSafeArea(.all)

            if arSession.selectedAsset == nil {
                assetPickerOverlay
            } else if !arSession.isArrowDismissed {
                arrowOverlay
            }
            
            VStack {
                HStack {
                    Spacer()
                    timerBadge
                    Spacer()
                    endSessionButton
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                Spacer()
            }
        }
        .navigationBarBackButtonHidden(true)
        .onReceive(timer) { _ in
            arSession.tick()
            if arSession.isCompleted {
                navigateToSummary = true
            }
        }
        .onAppear {
            // Pastikan timer jalan saat user balik dari summary.
            arSession.start()
        }
        .navigationDestination(isPresented: $navigateToSummary) {
            SessionSummaryView(
                intensityBefore: intensityBefore,
                intensityAfter: 1,
                isSessionCompleted: arSession.isCompleted,
                onGoHome: {
                    navigateToSummary = false
                    arSession.reset()
                    navigateToHome = true
                },
                onResumeAR: {
                    navigateToSummary = false
                    arSession.start()
                }
            )
            .environmentObject(arSession)
        }
        .navigationDestination(isPresented: $navigateToHome) {
            HomeView()
        }
    }
    
    private var timerBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: "timer")
                .foregroundColor(.appTeal)
            Text(arSession.remainingTimeString)
                .font(.system(.body, design: .monospaced))
                .bold()
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 16)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .foregroundColor(.dsTextPrimary)
    }
    
    private var endSessionButton: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            arSession.pause()
            navigateToSummary = true
        }) {
            HStack(spacing: 6) {
                Text("Selesai")
                    .font(.system(size: 14, weight: .bold))
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18))
            }
            .foregroundColor(.white)
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .background(Color.appTeal.opacity(0.2))
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(Color.appTeal.opacity(0.3), lineWidth: 1)
            )
        }
    }
    
    private var assetPickerOverlay: some View {
        VStack(spacing: 14) {
            Spacer()

            VStack(alignment: .leading, spacing: 14) {
                Text("Pilih objek untuk ditelusuri")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.dsTextPrimary)

                Text("Setelah memilih, ikuti panah untuk menemukannya.")
                    .font(.system(size: 14))
                    .foregroundColor(.dsTextSecondary)

                HStack(spacing: 12) {
                    ForEach(ARHuntAsset.allCases) { asset in
                        Button {
                            arSession.selectedAsset = asset
                            arSession.didSpawnTarget = false
                            arSession.isArrowDismissed = false
                            arSession.didReachTarget = false
                        } label: {
                            VStack(spacing: 10) {
                                Image(systemName: asset.systemImage)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Circle().fill(Color.appTeal))

                                Text(asset.displayName)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.dsTextPrimary)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color.dsSurface)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .stroke(Color.dsBorder, lineWidth: 1)
                                    )
                            )
                        }
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.dsSurfaceElevated)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.dsBorder, lineWidth: 1)
                    )
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 18)
        }
    }

    private var arrowOverlay: some View {
        let targetName = arSession.selectedAsset?.displayName ?? "objek"

        return VStack(spacing: 10) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.dsSurface.opacity(0.9))
                        .frame(width: 44, height: 44)
                        .overlay(Circle().stroke(Color.dsBorder, lineWidth: 1))

                    Image(systemName: "arrow.up")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.appTeal)
                        .rotationEffect(.radians(arSession.arrowAngleRadians))
                        .animation(.easeInOut(duration: 0.12), value: arSession.arrowAngleRadians)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Ikuti panah")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.dsTextPrimary)
                    Text("Menuju \(targetName)")
                        .font(.system(size: 12))
                        .foregroundColor(.dsTextSecondary)
                }

                Spacer()

                Button {
                    // Re-roll target placement
                    arSession.didSpawnTarget = false
                    arSession.didReachTarget = false
                    arSession.isArrowDismissed = false
                } label: {
                    Image(systemName: "shuffle")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.dsTextPrimary)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.dsSurface.opacity(0.9)))
                        .overlay(Circle().stroke(Color.dsBorder, lineWidth: 1))
                }
                .accessibilityLabel("Acak ulang posisi objek")

                Button {
                    arSession.isArrowDismissed = true
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.dsTextPrimary)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.dsSurface.opacity(0.9)))
                        .overlay(Circle().stroke(Color.dsBorder, lineWidth: 1))
                }
                .accessibilityLabel("Sembunyikan panah")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.dsSurfaceElevated.opacity(0.92))
                    .overlay(Capsule(style: .continuous).stroke(Color.dsBorder, lineWidth: 1))
            )
            .padding(.top, 52)
            .padding(.horizontal, 16)
            .allowsHitTesting(true)

            Spacer()
        }
    }
}

#Preview {
    NavigationStack {
        ARDistractionView(intensityBefore: 5)
            .environmentObject(ARSessionStore())
    }
}
