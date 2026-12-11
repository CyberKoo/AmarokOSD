import SwiftUI

extension AgonFeature {
    var colorAxisTint: Color? {
        switch name {
        case "saturation-red", "hue-red": .red
        case "saturation-yellow", "hue-yellow": .yellow
        case "saturation-green", "hue-green": .green
        case "saturation-cyan", "hue-cyan": .cyan
        case "saturation-blue", "hue-blue": .blue
        case "saturation-magenta", "hue-magenta": Color(red: 0.88, green: 0.28, blue: 0.72)
        default: nil
        }
    }
}
