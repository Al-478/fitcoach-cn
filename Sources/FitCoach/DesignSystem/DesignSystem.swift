import SwiftUI

enum FCColor {
    static let primary = Color(hex: 0x087F8C)
    static let primarySoft = Color(hex: 0xE7F2F1)
    static let accent = Color(hex: 0xA66CFF)
    static let warning = Color(hex: 0xE6A23C)
    static let danger = Color(hex: 0xE85D5D)
    static let pageBackground = Color(hex: 0xF7F8FA)
    static let cardBackground = Color(.systemBackground)
    static let textPrimary = Color(hex: 0x17202A)
    static let textSecondary = Color(hex: 0x667085)
    static let divider = Color(hex: 0xE5E7EB)
}

enum FCSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255,
            opacity: alpha
        )
    }
}

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(FCSpacing.md)
            .background(FCColor.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(FCColor.divider, lineWidth: 1)
            )
    }
}

extension View {
    func fcCard() -> some View {
        modifier(CardModifier())
    }
}

struct PrimaryButton: View {
    let title: String
    var systemImage: String?
    var isLoading = false
    var isDisabled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity, minHeight: 50)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .background(isDisabled ? Color.gray : FCColor.primary)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .disabled(isDisabled || isLoading)
        .accessibilityLabel(title)
    }
}

struct SecondaryButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
        .foregroundStyle(FCColor.textPrimary)
        .background(FCColor.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(FCColor.divider, lineWidth: 1)
        )
    }
}

struct MetricTile: View {
    let title: String
    let value: String
    let unit: String
    let hint: String
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: FCSpacing.xs) {
            Image(systemName: systemImage)
                .foregroundStyle(FCColor.primary)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title3.monospacedDigit().bold())
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(FCColor.textSecondary)
            }
            Text(title)
                .font(.caption.weight(.semibold))
            Text(hint)
                .font(.caption2)
                .foregroundStyle(FCColor.textSecondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fcCard()
    }
}

struct WorkoutCard: View {
    let title: String
    let minutes: Int
    let focus: [MuscleGroup]
    let exerciseCount: Int
    let aiAdvice: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FCSpacing.sm) {
            HStack {
                Text("AI 今日建议")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(FCColor.primary)
                Spacer()
                Text("\(minutes) 分钟")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(FCColor.textSecondary)
            }
            Text(title)
                .font(.title2.bold())
                .lineLimit(2)
            Text(aiAdvice)
                .font(.subheadline)
                .foregroundStyle(FCColor.textSecondary)
            FlowTags(items: focus.map(\.title) + ["\(exerciseCount) 个动作"])
            PrimaryButton(title: actionTitle, systemImage: "play.fill", action: action)
        }
        .fcCard()
    }
}

struct EmptyStateView: View {
    let title: String
    let message: String
    var buttonTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: FCSpacing.sm) {
            Image(systemName: "figure.cooldown")
                .font(.largeTitle)
                .foregroundStyle(FCColor.primary)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.footnote)
                .foregroundStyle(FCColor.textSecondary)
                .multilineTextAlignment(.center)
            if let buttonTitle, let action {
                PrimaryButton(title: buttonTitle, action: action)
            }
        }
        .frame(maxWidth: .infinity)
        .fcCard()
    }
}

struct FlowTags: View {
    let items: [String]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(FCColor.primary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(FCColor.primarySoft)
                    .clipShape(Capsule())
            }
        }
    }
}
