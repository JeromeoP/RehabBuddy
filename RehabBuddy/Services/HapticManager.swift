import UIKit

enum HapticManager {
    static func setCompleted() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func exerciseCompleted() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func dayCompleted() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
    }

    static func setUnchecked() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
    }
}
