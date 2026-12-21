import ManagedSettings
import ManagedSettingsUI
import UIKit

final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    private let backgroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.045, alpha: 1)
    private let accentColor = UIColor(red: 0.80, green: 1.0, blue: 0.0, alpha: 1)

    private func configuration() -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemMaterialDark,
            backgroundColor: backgroundColor,
            icon: UIImage(systemName: "circle.circle")?.withTintColor(accentColor, renderingMode: .alwaysOriginal),
            title: ShieldConfiguration.Label(text: "This waits for later", color: .white),
            subtitle: ShieldConfiguration.Label(
                text: "Put your phone back on the dish and type the phrase in Dock.",
                color: UIColor.white.withAlphaComponent(0.8)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(text: "OK", color: .black),
            primaryButtonBackgroundColor: accentColor
        )
    }

    override func configuration(shielding application: Application) -> ShieldConfiguration {
        configuration()
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        configuration()
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        configuration()
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        configuration()
    }
}
