import SwiftUI

/// Calm launch screen in the flat style of the app icon: the icon tile appears, its three layers settle
/// from the bottom up and the code brackets fade in. Below it the name, and a thin progress bar that
/// follows the real first data load. Follows light/dark mode; no animation with Reduce Motion.
struct SplashView: View {
    let progress: Double
    let phase: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false
    @State private var footerIn = false

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()
                DevToolsMark(revealed: shown, animated: !reduceMotion)
                    .frame(width: 132, height: 132)
                    .scaleEffect(shown || reduceMotion ? 1 : 0.94)
                    .opacity(shown ? 1 : 0)

                Text(verbatim: "DevTools")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(.primary)
                    .opacity(shown ? 1 : 0)
                    .offset(y: shown || reduceMotion ? 0 : 6)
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
                .opacity(footerIn ? 1 : 0)
                .padding(.bottom, 54)
            }
            .padding(.horizontal, 24)
        }
        .onAppear(perform: start)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L("DevTools wordt geladen"))
    }

    private func start() {
        if reduceMotion {
            shown = true; footerIn = true
            return
        }
        withAnimation(.easeOut(duration: 0.35)) { shown = true }
        withAnimation(.easeOut(duration: 0.3).delay(0.45)) { footerIn = true }
    }
}

/// The DevTools icon drawn natively (1024 design grid): white tile, three stacked layers and `<>`.
/// `revealed` animates the layers in from the bottom up, then the brackets.
struct DevToolsMark: View {
    var revealed = true
    var animated = true

    static let blue = Color(red: 0x0A / 255, green: 0x66 / 255, blue: 0xF0 / 255)
    static let mid = Color(red: 0x6F / 255, green: 0xB6 / 255, blue: 0xFF / 255)
    static let light = Color(red: 0xDC / 255, green: 0xEB / 255, blue: 0xFF / 255)

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width / 1024
            ZStack {
                RoundedRectangle(cornerRadius: 230 * s, style: .continuous)
                    .fill(.white)
                    .overlay(RoundedRectangle(cornerRadius: 230 * s, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.08), lineWidth: 1))
                    .shadow(color: .black.opacity(0.12), radius: 18 * s * 2, y: 10 * s * 2)

                layer(y: 640, color: Self.light, s: s, index: 0)
                layer(y: 530, color: Self.mid, s: s, index: 1)
                layer(y: 420, color: Self.blue, s: s, index: 2)

                Brackets()
                    .stroke(.white, style: StrokeStyle(lineWidth: 44 * s, lineCap: .round, lineJoin: .round))
                    .frame(width: 1024 * s, height: 1024 * s)
                    .opacity(revealed ? 1 : 0)
                    .animation(animated ? .easeOut(duration: 0.25).delay(0.4) : nil, value: revealed)
            }
            .frame(width: geo.size.width, height: geo.size.width)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func layer(y: CGFloat, color: Color, s: CGFloat, index: Int) -> some View {
        Diamond(centerY: y)
            .fill(color)
            .overlay(Diamond(centerY: y).stroke(color, style: StrokeStyle(lineWidth: 40 * s, lineJoin: .round)))
            .frame(width: 1024 * s, height: 1024 * s)
            .offset(y: revealed || !animated ? 0 : 60 * s)
            .opacity(revealed ? 1 : 0)
            .animation(animated ? .spring(response: 0.45, dampingFraction: 0.8).delay(0.08 * Double(index)) : nil, value: revealed)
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
