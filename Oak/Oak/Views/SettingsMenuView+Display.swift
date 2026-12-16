import AppKit
import SwiftUI

/// Shared settings row layout and the window placement controls of the General page.
internal extension SettingsMenuView {
    func settingRow(
        _ title: String,
        description: String? = nil,
        @ViewBuilder control: () -> some View
    ) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 16) {
                settingLabel(title, description: description)
                    .frame(minWidth: 180, maxWidth: .infinity, alignment: .leading)

                control()
                    .frame(width: 210, alignment: .trailing)
            }

            VStack(alignment: .leading, spacing: 10) {
                settingLabel(title, description: description)

                control()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    func settingLabel(_ title: String, description: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.body)

            if let description {
                Text(description)
                    .font(.caption)
                    .foregroundColor(palette.secondaryForeground)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    var hasNotchedScreen: Bool {
        NSScreen.screens.contains { $0.hasNotch }
    }

    var alwaysOnTopToggle: some View {
        settingRow("Always on top", description: "Keep the companion above other windows.") {
            Toggle(
                "Always on top",
                isOn: Binding(
                    get: { presetSettings.alwaysOnTop },
                    set: { presetSettings.setAlwaysOnTop($0) }
                )
            )
            .labelsHidden()
            .toggleStyle(.switch)
        }
    }

    var windowPositionPicker: some View {
        settingRow("Position", description: "Show the companion at the notch or in a top corner.") {
            Picker(
                "Position",
                selection: Binding(
                    get: { presetSettings.windowPosition },
                    set: { newValue in
                        DispatchQueue.main.async { presetSettings.setWindowPosition(newValue) }
                    }
                )
            ) {
                ForEach(WindowPosition.allCases) { position in
                    Text(position.displayName)
                        .tag(position)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 210)
        }
        .accessibilityIdentifier("windowPositionPicker")
    }

    var showBelowNotchToggle: some View {
        settingRow("Below notch", description: "Place the companion below the physical notch.") {
            Toggle(
                "Show below notch",
                isOn: Binding(
                    get: { presetSettings.showBelowNotch },
                    set: { presetSettings.setShowBelowNotch($0) }
                )
            )
            .labelsHidden()
            .toggleStyle(.switch)
        }
    }
}
