import SwiftUI

/// Immutable floating toast payload with optional action (e.g. `Undo`) and auto-dismiss duration.
public struct ToastMessage: Sendable, Equatable, Identifiable {
    public let id: UUID
    public let message: String
    public let actionLabel: String?
    public let duration: Duration

    public init(
        id: UUID = UUID(),
        message: String,
        actionLabel: String? = nil,
        duration: Duration = .milliseconds(3500)
    ) {
        self.id = id
        self.message = message
        self.actionLabel = actionLabel
        self.duration = duration
    }
}

/// Floating bottom toast with inverse Zinc colors, optional bold underlined action,
/// smooth slide/fade transition, and automatic dismissal.
public struct ToastOverlayView: View {
    @Environment(\.appTheme) private var theme

    private let toast: ToastMessage?
    private let onAction: (() -> Void)?
    private let onDismiss: (() -> Void)?

    public init(
        toast: ToastMessage?,
        onAction: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) {
        self.toast = toast
        self.onAction = onAction
        self.onDismiss = onDismiss
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            if let toast {
                toastBanner(toast)
                    .padding(.horizontal, theme.listHorizontalPadding)
                    .padding(.bottom, 20)
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .opacity
                        )
                    )
                    .task(id: toast.id) {
                        guard onDismiss != nil else { return }
                        do {
                            try await Task.sleep(for: toast.duration)
                            onDismiss?()
                        } catch {
                            // Cancelled when toast changes or view disappears.
                        }
                    }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .animation(.spring(duration: 0.28, bounce: 0.15), value: toast)
    }

    private func toastBanner(_ toast: ToastMessage) -> some View {
        let shape = RoundedRectangle(cornerRadius: theme.toastRadius, style: .continuous)

        return HStack(spacing: 12) {
            Text(toast.message)
                .font(theme.font(size: 14, weight: .medium))
                .foregroundStyle(theme.colors.inverseOnSurface)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let actionLabel = toast.actionLabel, !actionLabel.isEmpty {
                Button {
                    onAction?()
                    onDismiss?()
                } label: {
                    Text(actionLabel)
                        .font(theme.font(size: 14, weight: .bold))
                        .underline()
                        .foregroundStyle(theme.colors.inverseOnSurface)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background(theme.colors.inverseSurface, in: shape)
        .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 4)
        .accessibilityElement(children: .combine)
    }
}

extension View {
    public func toastOverlay(
        _ toast: ToastMessage?,
        onAction: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        overlay(alignment: .bottom) {
            ToastOverlayView(
                toast: toast,
                onAction: onAction,
                onDismiss: onDismiss
            )
        }
    }
}
