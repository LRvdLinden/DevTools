import SwiftUI

/// Launch screen (approved design): the three layers and the `<>` fall one by one from above the screen
/// and land on each other, then the white tile forms around them into the app icon, a light shine sweeps
/// over it, and the name and a thin progress bar (following the real first load) appear. About 3.5 s.
/// Follows light/dark mode; with Reduce Motion everything is shown at once without movement.
struct SplashView: View {
    let progress: Double
    let phase: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var started = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color(.systemBackground).ignoresSafeArea()

                VStack(spacing: 24) {
                    Spacer()
                    DevToolsMark(revealed: started, animated: !reduceMotion, dropDistance: geo.size.height)
                        .frame(width: 140, height: 140)

                    Text(verbatim: "DevTools")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(.primary)
                        .opacity(started ? 1 : 0)
                        .offset(y: started || reduceMotion ? 0 : 8)
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.45).delay(2.6), value: started)
                    Spacer()

                    VStack(spacing: 10) {
                        ProgressView(value: min(max(progress, 0.04), 1))
                            .progressViewStyle(.linear)
                            .tint(DevToolsMark.blue)
                            .frame(width: 160)
                            .animation(.easeInOut(duration: 0.3), value: progress)
                        Text(phase)
                            .font(.footnote.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .contentTransition(.opacity)
                            .animation(.easeInOut, value: phase)
                            .lineLimit(1)
                    }
                    .opacity(started ? 1 : 0)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.35).delay(2.9), value: started)
                    .padding(.bottom, 54)
                }
                .padding(.horizontal, 24)
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        .ignoresSafeArea()
        .onAppear { started = true }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L("DevTools wordt geladen"))
    }
}

/// The DevTools icon drawn natively (1024 design grid): white tile, three stacked layers and `<>`.
/// With `revealed` going from false to true the pieces fall in from `dropDistance` points above,
/// the tile forms around them and a shine sweeps over it.
struct DevToolsMark: View {
    var revealed = true
    var animated = true
    var dropDistance: CGFloat = 900

    static let blue = Color(red: 0x0A / 255, green: 0x66 / 255, blue: 0xF0 / 255)
    static let mid = Color(red: 0x6F / 255, green: 0xB6 / 255, blue: 0xFF / 255)
    static let light = Color(red: 0xDC / 255, green: 0xEB / 255, blue: 0xFF / 255)

    private func fall(_ delay: Double) -> Animation? {
        animated ? .spring(duration: 0.75, bounce: 0.32).delay(delay) : nil
    }

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width / 1024
            let tileShape = RoundedRectangle(cornerRadius: 230 * s, style: .continuous)
            ZStack {
                // The tile forms last, around the landed pieces.
                tileShape
                    .fill(.white)
                    .overlay(tileShape.strokeBorder(Color.black.opacity(0.08), lineWidth: 1))
                    .shadow(color: .black.opacity(0.12), radius: 24 * s * 2, y: 12 * s * 2)
                    .scaleEffect(revealed ? 1 : 0.55)
                    .opacity(revealed ? 1 : 0)
                    .animation(animated ? .spring(duration: 0.55, bounce: 0.35).delay(1.95) : nil, value: revealed)

                piece(delay: 0.25) { Diamond(centerY: 640).layer(Self.light, s: s) }
                piece(delay: 0.65) { Diamond(centerY: 530).layer(Self.mid, s: s) }
                piece(delay: 1.05) { Diamond(centerY: 420).layer(Self.blue, s: s) }
                piece(delay: 1.5) {
                    Brackets().stroke(.white, style: StrokeStyle(lineWidth: 44 * s, lineCap: .round, lineJoin: .round))
                }

                // Shine sweeping over the finished icon.
                LinearGradient(colors: [.white.opacity(0), .white.opacity(0.7), .white.opacity(0)], startPoint: .leading, endPoint: .trailing)
                    .frame(width: 260 * s, height: 1900 * s)
                    .rotationEffect(.degrees(20))
                    .offset(x: (revealed ? 1400 : -1400) * s)
                    .animation(animated ? .easeInOut(duration: 0.6).delay(2.45) : nil, value: revealed)
                    .opacity(animated ? 1 : 0)
                    .frame(width: 1024 * s, height: 1024 * s)
                    .clipShape(tileShape)
                    .allowsHitTesting(false)
            }
            .frame(width: geo.size.width, height: geo.size.width)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    /// A piece that falls from above the screen and lands in place.
    private func piece<Content: View>(delay: Double, @ViewBuilder _ content: () -> Content) -> some View {
        content()
            .offset(y: revealed || !animated ? 0 : -dropDistance)
            .animation(fall(delay), value: revealed)
    }

    /// One layer: a flat rhombus centred at x 512, `centerY` in the 1024 grid.
    struct Diamond: Shape {
        var centerY: CGFloat
        func path(in rect: CGRect) -> Path {
            let s = rect.width / 1024
            var p = Path()
            p.move(to: CGPoint(x: 512 * s, y: (centerY - 150) * s))
            p.addLine(to: CGPoint(x: 800 * s, y: centerY * s))
            p.addLine(to: CGPoint(x: 512 * s, y: (centerY + 150) * s))
            p.addLine(to: CGPoint(x: 224 * s, y: centerY * s))
            p.closeSubpath()
            return p
        }

        func layer(_ color: Color, s: CGFloat) -> some View {
            fill(color).overlay(stroke(color, style: StrokeStyle(lineWidth: 40 * s, lineJoin: .round)))
        }
    }

    /// `<` and `>` lying on the top layer (flattened like the layer).
    struct Brackets: Shape {
        func path(in rect: CGRect) -> Path {
            let s = rect.width / 1024
            func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: (512 + x) * s, y: (420 + y * 0.52) * s) }
            var p = Path()
            p.move(to: pt(-60, -95)); p.addLine(to: pt(-150, 0)); p.addLine(to: pt(-60, 95))
            p.move(to: pt(60, -95)); p.addLine(to: pt(150, 0)); p.addLine(to: pt(60, 95))
            return p
        }
    }
}

#Preview {
    SplashView(progress: 0.4, phase: "Apps laden…")
}
