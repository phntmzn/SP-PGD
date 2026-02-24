import AppKit
import SwiftUI

@main
struct PinkGreenGradientApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            AnimatedGradientView()
                .ignoresSafeArea()
        }
        .windowStyle(.hiddenTitleBar)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reconfigureOverlayWindow),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            NSApplication.shared.setActivationPolicy(.regular)
            NSApplication.shared.presentationOptions = []
            self.configureOverlayWindow()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        NSApplication.shared.presentationOptions = []
        NotificationCenter.default.removeObserver(self)
    }

    @objc
    private func reconfigureOverlayWindow() {
        configureOverlayWindow()
    }

    private func configureOverlayWindow() {
        guard let window = NSApplication.shared.windows.first else { return }
        guard let screen = window.screen ?? NSScreen.main else { return }

        window.styleMask = [.borderless]
        window.isMovableByWindowBackground = false
        window.level = NSWindow.Level(rawValue: NSWindow.Level.screenSaver.rawValue + 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        window.canBecomeVisibleWithoutLogin = true
        window.hasShadow = false
        window.isOpaque = false
        window.ignoresMouseEvents = false
        window.hidesOnDeactivate = false
        window.backgroundColor = .clear
        window.setFrame(screen.frame, display: true)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        NSApplication.shared.activate(ignoringOtherApps: true)
    }
}

enum GradientPreset: String {
    case calm = "Calm"
    case neon = "Neon"
    case pulse = "Pulse"
}

struct AnimatedGradientView: View {
    @State private var showControls = false
    @State private var paused = false
    @State private var speed: Double = 1.0
    @State private var glow: Double = 0.6
    @State private var hueShift: Double = 22
    @State private var motion: Double = 260

    private let pink = Color(red: 1.0, green: 0.33, blue: 0.70)
    private let green = Color(red: 0.35, green: 0.92, blue: 0.45)

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: paused)) { context in
            let t = context.date.timeIntervalSinceReferenceDate * speed
            let swing = sin(t)
            let drift = cos(t * 0.82)
            let alt = sin(t * 1.17)

            let startX = min(max(0.0, 0.2 + 0.3 * swing), 1.0)
            let startY = min(max(0.0, 0.2 + 0.3 * drift), 1.0)
            let endX = min(max(0.0, 0.8 - 0.3 * swing), 1.0)
            let endY = min(max(0.0, 0.8 - 0.3 * drift), 1.0)

            ZStack(alignment: .topLeading) {
                LinearGradient(
                    colors: [pink, green],
                    startPoint: UnitPoint(x: startX, y: startY),
                    endPoint: UnitPoint(x: endX, y: endY)
                )
                .hueRotation(.degrees(hueShift * alt))

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [pink.opacity(glow), .clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 560
                        )
                    )
                    .offset(x: motion * swing, y: -180 * drift)
                    .blur(radius: 55)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [green.opacity(glow), .clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 560
                        )
                    )
                    .offset(x: -motion * swing, y: 210 * drift)
                    .blur(radius: 55)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [pink.opacity(glow * 0.9), .clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 600
                        )
                    )
                    .offset(x: -0.75 * motion * drift, y: -230 * alt)
                    .blur(radius: 72)
                    .blendMode(.plusLighter)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [green.opacity(glow * 0.85), .clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 620
                        )
                    )
                    .offset(x: 0.65 * motion * alt, y: -260 * swing)
                    .blur(radius: 74)
                    .blendMode(.plusLighter)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white.opacity(glow * 0.18), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 700
                        )
                    )
                    .offset(x: 0.5 * motion * swing, y: 0.55 * motion * drift)
                    .blur(radius: 95)

                VStack {
                    HStack {
                        Menu {
                            Button(showControls ? "Hide Controls" : "Show Controls") {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    showControls.toggle()
                                }
                            }

                            Button(paused ? "Resume Animation" : "Pause Animation") {
                                paused.toggle()
                            }

                            Divider()

                            Section("Presets") {
                                Button(GradientPreset.calm.rawValue) {
                                    applyPreset(.calm)
                                }
                                Button(GradientPreset.neon.rawValue) {
                                    applyPreset(.neon)
                                }
                                Button(GradientPreset.pulse.rawValue) {
                                    applyPreset(.pulse)
                                }
                            }

                            Divider()

                            Button("Reset Settings") {
                                resetValues()
                            }

                            Button("Bring Overlay Front") {
                                NSApplication.shared.activate(ignoringOtherApps: true)
                                NSApplication.shared.windows.first?.orderFrontRegardless()
                            }

                            Button("Quit App") {
                                NSApplication.shared.terminate(nil)
                            }
                        } label: {
                            Label("Menu", systemImage: "line.3.horizontal")
                        }
                        .menuStyle(.borderlessButton)

                        Spacer()
                        Button(showControls ? "Hide Controls" : "Show Controls") {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showControls.toggle()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.black.opacity(0.45))
                    }
                    .padding(20)
                    Spacer()
                }

                if showControls {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Gradient Controls")
                            .font(.headline)

                        HStack {
                            Text("Speed")
                            Slider(value: $speed, in: 0.2...3.0)
                            Text(speed, format: .number.precision(.fractionLength(2)))
                                .monospacedDigit()
                                .frame(width: 48, alignment: .trailing)
                        }

                        HStack {
                            Text("Glow")
                            Slider(value: $glow, in: 0.15...1.0)
                            Text(glow, format: .number.precision(.fractionLength(2)))
                                .monospacedDigit()
                                .frame(width: 48, alignment: .trailing)
                        }

                        HStack {
                            Text("Hue")
                            Slider(value: $hueShift, in: 0...60)
                            Text(hueShift, format: .number.precision(.fractionLength(0)))
                                .monospacedDigit()
                                .frame(width: 48, alignment: .trailing)
                        }

                        HStack {
                            Text("Motion")
                            Slider(value: $motion, in: 80...420)
                            Text(motion, format: .number.precision(.fractionLength(0)))
                                .monospacedDigit()
                                .frame(width: 48, alignment: .trailing)
                        }

                        HStack(spacing: 10) {
                            Button(paused ? "Resume" : "Pause") {
                                paused.toggle()
                            }
                            .buttonStyle(.borderedProminent)

                            Button("Reset") {
                                resetValues()
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(14)
                    .foregroundStyle(.white)
                    .frame(width: 360)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .padding(20)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .background(Color.black.opacity(0.12))
            .opacity(0.72)
        }
    }

    private func resetValues() {
        speed = 1.0
        glow = 0.6
        hueShift = 22
        motion = 260
        paused = false
    }

    private func applyPreset(_ preset: GradientPreset) {
        switch preset {
        case .calm:
            speed = 0.55
            glow = 0.45
            hueShift = 16
            motion = 160
        case .neon:
            speed = 1.35
            glow = 0.85
            hueShift = 36
            motion = 320
        case .pulse:
            speed = 2.1
            glow = 0.95
            hueShift = 48
            motion = 390
        }
        paused = false
    }
}
