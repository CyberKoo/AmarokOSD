import Foundation

struct FeatureSection: Identifiable, Equatable {
    let id: String
    let title: String?
    let features: [AgonFeature]

    static func sections(
        for features: [AgonFeature],
        category: FeatureCategory,
        isSearching: Bool
    ) -> [FeatureSection] {
        guard !features.isEmpty else { return [] }

        if isSearching {
            return FeatureCategory.allCases.compactMap { group in
                let matched = features.filter { $0.category == group }
                guard !matched.isEmpty else { return nil }
                return FeatureSection(id: "search-\(group.rawValue)", title: group.title, features: matched)
            }
        }

        switch category {
        case .color:
            return colorSections(for: features)
        case .inputAndAudio:
            return inputAndAudioSections(for: features)
        default:
            return [FeatureSection(id: category.rawValue, title: nil, features: features)]
        }
    }

    private static func colorSections(for features: [AgonFeature]) -> [FeatureSection] {
        let gamut = features.filter { $0.name == "color-gamut" }
        let saturation = features.filter { $0.name.hasPrefix("saturation-") }
        let hue = features.filter { $0.name.hasPrefix("hue-") }
        let other = features.filter {
            $0.name != "color-gamut"
                && !$0.name.hasPrefix("saturation-")
                && !$0.name.hasPrefix("hue-")
        }

        let groups: [(String, String, [AgonFeature])] = [
            ("color-gamut", "色域", gamut),
            ("color-saturation", "六轴饱和度", saturation),
            ("color-hue", "六轴色相", hue),
            ("color-other", "其他色彩设置", other)
        ]
        let nonEmpty = groups.filter { !$0.2.isEmpty }
        guard nonEmpty.count > 1 else {
            return [FeatureSection(id: "color", title: nil, features: features)]
        }
        return nonEmpty.map { FeatureSection(id: $0.0, title: $0.1, features: $0.2) }
    }

    private static func inputAndAudioSections(for features: [AgonFeature]) -> [FeatureSection] {
        let inputNames: Set<String> = ["input-source", "daisy-chain"]
        let video = features.filter { inputNames.contains($0.name) }
        let audio = features.filter { !inputNames.contains($0.name) }
        guard !video.isEmpty && !audio.isEmpty else {
            return [FeatureSection(id: "inputAndAudio", title: nil, features: features)]
        }
        return [
            FeatureSection(id: "input-video", title: "视频输入", features: video),
            FeatureSection(id: "input-audio", title: "音频控制", features: audio)
        ]
    }
}
