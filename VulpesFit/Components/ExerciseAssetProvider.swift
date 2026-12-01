import SwiftUI
import UIKit

/// Loads bundled 2-frame exercise datasets (`{exercise_id}_start`, `{exercise_id}_end`)
/// from the app bundle (Asset Catalog, PNG, or WebP), with a clean minimalist vector fallback.
struct ExerciseAssetProvider: Sendable {
    static func loadBundledImage(named name: String) -> UIImage? {
        if let assetImage = UIImage(named: name) {
            return assetImage
        }
        let extensions = ["webp", "png", "jpg"]
        for ext in extensions {
            if let url = Bundle.main.url(forResource: name, withExtension: ext),
               let data = try? Data(contentsOf: url),
               let img = UIImage(data: data) {
                return img
            }
        }
        return nil
    }
}

/// Minimalist non-anatomical 2-frame vector pose fallback (no muscle overlays).
struct ExerciseVectorPoseView: View {
    let pattern: MovementPattern
    let isEndFrame: Bool
    let accentColor: Color

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let cx = w * 0.5
            let cy = h * 0.55

            // Subtle floor/reference line
            var floorPath = Path()
            floorPath.move(to: CGPoint(x: w * 0.16, y: h * 0.82))
            floorPath.addLine(to: CGPoint(x: w * 0.84, y: h * 0.82))
            context.stroke(floorPath, with: .color(VulpesTheme.border), lineWidth: 2)

            let strokeStyle = StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
            var figure = Path()
            var headCenter = CGPoint(x: cx, y: h * 0.28)

            switch pattern {
            case .horizontalPush:
                let dip: CGFloat = isEndFrame ? h * 0.14 : 0
                headCenter = CGPoint(x: w * 0.68, y: h * 0.44 + dip)
                let shoulder = CGPoint(x: w * 0.62, y: h * 0.52 + dip)
                let hip = CGPoint(x: w * 0.40, y: h * 0.64 + dip * 0.5)
                let foot = CGPoint(x: w * 0.22, y: h * 0.80)
                let hand = CGPoint(x: w * 0.66, y: h * 0.80)
                figure.move(to: foot)
                figure.addLine(to: hip)
                figure.addLine(to: shoulder)
                figure.move(to: shoulder)
                figure.addLine(to: hand)

            case .verticalPush:
                let pressOffset: CGFloat = isEndFrame ? -h * 0.16 : 0
                headCenter = CGPoint(x: cx, y: h * 0.32)
                let shoulder = CGPoint(x: cx, y: h * 0.42)
                let hip = CGPoint(x: cx, y: h * 0.62)
                let leftFoot = CGPoint(x: cx - w * 0.08, y: h * 0.80)
                let rightFoot = CGPoint(x: cx + w * 0.08, y: h * 0.80)
                let leftHand = CGPoint(x: cx - w * 0.14, y: h * 0.36 + pressOffset)
                let rightHand = CGPoint(x: cx + w * 0.14, y: h * 0.36 + pressOffset)
                figure.move(to: leftFoot); figure.addLine(to: hip); figure.addLine(to: rightFoot)
                figure.move(to: hip); figure.addLine(to: shoulder)
                figure.move(to: leftHand); figure.addLine(to: shoulder); figure.addLine(to: rightHand)

            case .horizontalPull:
                let pull: CGFloat = isEndFrame ? -h * 0.14 : 0
                headCenter = CGPoint(x: w * 0.32, y: h * 0.46 + pull)
                let shoulder = CGPoint(x: w * 0.38, y: h * 0.54 + pull)
                let hip = CGPoint(x: w * 0.58, y: h * 0.66 + pull * 0.4)
                let foot = CGPoint(x: w * 0.78, y: h * 0.80)
                let anchor = CGPoint(x: w * 0.36, y: h * 0.26)
                figure.move(to: foot); figure.addLine(to: hip); figure.addLine(to: shoulder)
                figure.move(to: shoulder); figure.addLine(to: anchor)

            case .verticalPull:
                // Bar at top
                var bar = Path()
                bar.move(to: CGPoint(x: w * 0.25, y: h * 0.20))
                bar.addLine(to: CGPoint(x: w * 0.75, y: h * 0.20))
                context.stroke(bar, with: .color(VulpesTheme.textSecondary), lineWidth: 3)

                let rise: CGFloat = isEndFrame ? -h * 0.14 : 0
                headCenter = CGPoint(x: cx, y: h * 0.36 + rise)
                let shoulder = CGPoint(x: cx, y: h * 0.45 + rise)
                let hip = CGPoint(x: cx, y: h * 0.65 + rise)
                let foot = CGPoint(x: cx, y: h * 0.80 + rise * 0.6)
                let leftHand = CGPoint(x: cx - w * 0.14, y: h * 0.20)
                let rightHand = CGPoint(x: cx + w * 0.14, y: h * 0.20)
                figure.move(to: leftHand); figure.addLine(to: shoulder); figure.addLine(to: rightHand)
                figure.move(to: shoulder); figure.addLine(to: hip); figure.addLine(to: foot)

            case .squat:
                let drop: CGFloat = isEndFrame ? h * 0.16 : 0
                headCenter = CGPoint(x: cx, y: h * 0.26 + drop)
                let shoulder = CGPoint(x: cx - (isEndFrame ? w * 0.04 : 0), y: h * 0.36 + drop)
                let hip = CGPoint(x: cx - (isEndFrame ? w * 0.10 : 0), y: h * 0.56 + drop)
                let knee = CGPoint(x: cx + (isEndFrame ? w * 0.08 : 0), y: h * 0.68 + drop * 0.3)
                let foot = CGPoint(x: cx, y: h * 0.80)
                figure.move(to: foot); figure.addLine(to: knee); figure.addLine(to: hip); figure.addLine(to: shoulder)

            case .hinge:
                let bow: CGFloat = isEndFrame ? w * 0.14 : 0
                headCenter = CGPoint(x: cx + bow, y: isEndFrame ? h * 0.44 : h * 0.26)
                let shoulder = CGPoint(x: cx + bow * 0.8, y: isEndFrame ? h * 0.48 : h * 0.36)
                let hip = CGPoint(x: cx - (isEndFrame ? w * 0.08 : 0), y: h * 0.56)
                let foot = CGPoint(x: cx, y: h * 0.80)
                figure.move(to: foot); figure.addLine(to: hip); figure.addLine(to: shoulder)

            case .core:
                let lift: CGFloat = isEndFrame ? -h * 0.08 : 0
                headCenter = CGPoint(x: w * 0.26, y: h * 0.66 + lift)
                let shoulder = CGPoint(x: w * 0.34, y: h * 0.68 + lift)
                let hip = CGPoint(x: w * 0.54, y: h * 0.72)
                let foot = CGPoint(x: w * 0.76, y: h * 0.68 + lift * 1.4)
                figure.move(to: shoulder); figure.addLine(to: hip); figure.addLine(to: foot)
            }

            context.stroke(figure, with: .color(accentColor), style: strokeStyle)
            let headRect = CGRect(x: headCenter.x - 10, y: headCenter.y - 10, width: 20, height: 20)
            context.fill(Path(ellipseIn: headRect), with: .color(accentColor))
        }
        .frame(height: 150)
        .accessibilityHidden(true)
    }
}
