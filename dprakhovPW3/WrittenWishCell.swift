//
//  WrittenWishCell.swift
//  dprakhovPW3
//
//  Created by Данил Прахов on 11.11.2025.
//

import UIKit

final class WrittenWishCell: UITableViewCell {
    
    // Идентификатор для переиспользования ячейки.
    static let reuseId = "WrittenWishCell"
    
    // MARK: - Constants
    private enum Constants {
        static let containerCornerRadius: CGFloat = 16
        static let wishLabelFont = UIFont.systemFont(ofSize: 18, weight: .medium)
        
        // Константы для верстки.
        static let containerVerticalPadding: CGFloat = 5
        static let containerHorizontalPadding: CGFloat = 20
        static let labelInternalPadding: CGFloat = 16
    }
    
    // MARK: - UI Elements
    
    // Контейнер для создания эффекта "карточки".
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = Constants.containerCornerRadius
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // Лейбл для текста желания с новым шрифтом.
    private let wishLabel: UILabel = {
        let label = UILabel()
        label.font = Constants.wishLabelFont
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Initializers
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
        setupLayout()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Public Methods
    
    // Метод для настройки ячейки извне (из контроллера).
    public func configure(with wishText: String, themeColor: UIColor) {
        wishLabel.text = wishText
        wishLabel.textColor = themeColor
    }
    
    // MARK: - Private Methods
    
    private func setupCell() {
        // Убираем серое выделение при нажатии.
        selectionStyle = .none
        // Фон самой ячейки должен быть прозрачным, чтобы был виден фон таблицы.
        backgroundColor = .clear
    }
    
    private func setupLayout() {
        contentView.addSubview(containerView)
        containerView.addSubview(wishLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: Constants.containerVerticalPadding),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.containerHorizontalPadding),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.containerHorizontalPadding),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -Constants.containerVerticalPadding),
            
            wishLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: Constants.labelInternalPadding),
            wishLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: Constants.labelInternalPadding),
            wishLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -Constants.labelInternalPadding),
            wishLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -Constants.labelInternalPadding)
        ])
    }
}
