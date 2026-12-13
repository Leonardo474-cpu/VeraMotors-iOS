import UIKit

enum VeraMotorsTheme {

    // MARK: - Colores

    static let primary = UIColor(
        red: 0,
        green: 55.0 / 255,
        blue: 111.0 / 255,
        alpha: 1
    )

    static let secondary = UIColor(
        red: 44.0 / 255,
        green: 96.0 / 255,
        blue: 154.0 / 255,
        alpha: 1
    )

    static let background = UIColor(
        red: 248.0 / 255,
        green: 249.0 / 255,
        blue: 1,
        alpha: 1
    )

    static let surface = UIColor.white

    static let softBlue = UIColor(
        red: 229.0 / 255,
        green: 238.0 / 255,
        blue: 1,
        alpha: 1
    )

    static let textPrimary = UIColor(
        red: 20.0 / 255,
        green: 35.0 / 255,
        blue: 52.0 / 255,
        alpha: 1
    )

    static let textSecondary = UIColor(
        red: 92.0 / 255,
        green: 102.0 / 255,
        blue: 117.0 / 255,
        alpha: 1
    )

    static let border = UIColor(
        red: 224.0 / 255,
        green: 229.0 / 255,
        blue: 237.0 / 255,
        alpha: 1
    )

    static let success = UIColor(
        red: 0,
        green: 109.0 / 255,
        blue: 63.0 / 255,
        alpha: 1
    )

    static let warning = UIColor(
        red: 155.0 / 255,
        green: 69.0 / 255,
        blue: 0,
        alpha: 1
    )

    static let error = UIColor(
        red: 181.0 / 255,
        green: 36.0 / 255,
        blue: 38.0 / 255,
        alpha: 1
    )

    // MARK: - Espaciado

    static let margin: CGFloat = 20
    static let spacing: CGFloat = 16
    static let smallSpacing: CGFloat = 8
    static let radius: CGFloat = 14
    static let buttonHeight: CGFloat = 48

    // MARK: - Tipografía

    static func titleFont() -> UIFont {
        .systemFont(ofSize: 28, weight: .semibold)
    }

    static func sectionFont() -> UIFont {
        .systemFont(ofSize: 18, weight: .semibold)
    }

    static func bodyFont() -> UIFont {
        .systemFont(ofSize: 15, weight: .regular)
    }

    static func captionFont() -> UIFont {
        .systemFont(ofSize: 13, weight: .regular)
    }

    // MARK: - Pantallas

    static func styleScreen(_ view: UIView) {
        view.backgroundColor = background
        view.tintColor = primary
    }

    static func styleCard(_ view: UIView) {
        view.backgroundColor = surface
        view.layer.cornerRadius = radius
        view.layer.borderWidth = 1
        view.layer.borderColor = border.cgColor
        view.layer.shadowOpacity = 0
    }

    // MARK: - Etiquetas

    static func styleTitle(_ label: UILabel) {
        label.font = titleFont()
        label.textColor = textPrimary
        label.textAlignment = .left
        label.numberOfLines = 0
    }

    static func styleBody(_ label: UILabel) {
        label.font = bodyFont()
        label.textColor = textPrimary
        label.textAlignment = .left
        label.numberOfLines = 0
    }

    static func styleCaption(_ label: UILabel) {
        label.font = captionFont()
        label.textColor = textSecondary
        label.textAlignment = .left
        label.numberOfLines = 0
    }

    // MARK: - Botones

    static func stylePrimaryButton(_ button: UIButton) {
        var config = button.configuration ?? .filled()

        config.baseBackgroundColor = primary
        config.baseForegroundColor = .white
        config.cornerStyle = .fixed
        config.background.cornerRadius = 12
        config.contentInsets = NSDirectionalEdgeInsets(
            top: 12,
            leading: 16,
            bottom: 12,
            trailing: 16
        )

        button.configuration = config
    }

    static func styleSecondaryButton(_ button: UIButton) {
        var config = button.configuration ?? .plain()

        config.baseBackgroundColor = softBlue
        config.baseForegroundColor = primary
        config.cornerStyle = .fixed
        config.background.cornerRadius = 12
        config.contentInsets = NSDirectionalEdgeInsets(
            top: 12,
            leading: 16,
            bottom: 12,
            trailing: 16
        )

        button.configuration = config
    }

    // MARK: - Tablas

    static func styleTable(_ table: UITableView) {
        table.backgroundColor = background
        table.separatorColor = border
        table.separatorStyle = .singleLine
        table.rowHeight = UITableView.automaticDimension
        table.estimatedRowHeight = 72
        table.sectionHeaderTopPadding = 12
        table.showsVerticalScrollIndicator = false
        table.tableFooterView = UIView()
    }

    static func styleCell(_ cell: UITableViewCell) {
        cell.backgroundColor = surface
        cell.textLabel?.font = .systemFont(
            ofSize: 16,
            weight: .semibold
        )
        cell.textLabel?.textColor = textPrimary
        cell.textLabel?.numberOfLines = 0

        cell.detailTextLabel?.font = captionFont()
        cell.detailTextLabel?.textColor = textSecondary
        cell.detailTextLabel?.numberOfLines = 0

        cell.imageView?.tintColor = secondary
    }

    // MARK: - Progreso

    static func styleProgress(_ progress: UIProgressView) {
        progress.progressTintColor = primary
        progress.trackTintColor = softBlue
    }
}
