//
//  WishMakerViewController.swift
//  dprakhovPW3
//
//  Created by Данил Прахов on 11.11.2025.
//

import UIKit

final class WishMakerViewController: UIViewController {
    
    // MARK: - Constants
    private enum Constants {
        // Начальные значения для RGB-компонентов цвета.
        static let initialRed: CGFloat = 0.196
        static let initialGreen: CGFloat = 0.678
        static let initialBlue: CGFloat = 0.8
        
        // Текстовые выражения для descriptionLabel
        static let descriptionText = "This wonderful app can make your wishes come true!\nLet's start with the first wish: may it change its background color according to your desire!"
        static let descriptionBoldPart = "This wonderful app can make your wishes come true!"
        static let descriptionRegularFont = UIFont.systemFont(ofSize: 24, weight: .regular)
        static let descriptionBoldFont = UIFont.systemFont(ofSize: 26, weight: .bold)
        
        // Текстовые выражения и настройки для tadahLabel
        static let tadahText = "Ta-Dah!"
        static let tadahFont = UIFont.systemFont(ofSize: 36, weight: .heavy)
        
        // Текстовые выражения и настройки для addWishButton
        static let wishesButtonTitle = "My Wishes"
        static let wishesButtonFont = UIFont.systemFont(ofSize: 22, weight: .bold)
        static let wishesButtonCornerRadius: CGFloat = 16
        
        // Настройки для slidersStackView
        static let slidersStackViewSpacing: CGFloat = 16
        static let slidersStackViewCornerRadius: CGFloat = 24
        static let slidersStackViewMargins = UIEdgeInsets(top: 24, left: 24, bottom: 24, right: 24)
        
        // Длительности анимаций
        static let fadeInDuration: TimeInterval = 0.3
        static let displayDuration: TimeInterval = 1.0
        static let fadeOutDuration: TimeInterval = 0.5
        
        // Значения для верстки - (констрейнтов)
        static let logoTopOffset: CGFloat = -310
        static let logoWidthMultiplier: CGFloat = 0.95
        static let logoHeightMultiplier: CGFloat = 0.95
        static let descriptionTopOffset: CGFloat = -340
        static let horizontalPadding: CGFloat = 20
        static let buttonHeight: CGFloat = 50
        static let bottomPadding: CGFloat = -20
        static let spacingBetweenElements: CGFloat = -20
        static let tadahBottomOffset: CGFloat = -10
    }
    
    // MARK: - State Properties
    private var redComponent: CGFloat = Constants.initialRed
    private var greenComponent: CGFloat = Constants.initialGreen
    private var blueComponent: CGFloat = Constants.initialBlue

    // MARK: - UI Elements
    private lazy var logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "WishMakerLogo")
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        let attributedString = NSMutableAttributedString(string: Constants.descriptionText, attributes: [.font: Constants.descriptionRegularFont])
        let boldRange = (Constants.descriptionText as NSString).range(of: Constants.descriptionBoldPart)
        attributedString.addAttribute(.font, value: Constants.descriptionBoldFont, range: boldRange)
        
        label.attributedText = attributedString
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var tadahLabel: UILabel = {
        let label = UILabel()
        label.text = Constants.tadahText
        label.font = Constants.tadahFont
        label.textColor = .white
        label.textAlignment = .center
        label.alpha = 0.0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let redSlider = CustomSlider(title: "Red", min: 0, max: 1)
    private let greenSlider = CustomSlider(title: "Green", min: 0, max: 1)
    private let blueSlider = CustomSlider(title: "Blue", min: 0, max: 1)

    private lazy var slidersStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [redSlider, greenSlider, blueSlider])
        stackView.axis = .vertical
        stackView.spacing = Constants.slidersStackViewSpacing
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.backgroundColor = .white
        stackView.layer.cornerRadius = Constants.slidersStackViewCornerRadius
        stackView.clipsToBounds = true
        stackView.isLayoutMarginsRelativeArrangement = true
        stackView.layoutMargins = Constants.slidersStackViewMargins
        return stackView
    }()
    
    private lazy var addWishButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.wishesButtonTitle, for: .normal)
        button.titleLabel?.font = Constants.wishesButtonFont
        button.backgroundColor = .white
        button.layer.cornerRadius = Constants.wishesButtonCornerRadius
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
     // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        setupSliderActions()
        setupButtonActions()
        setupInitialValues()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Прячем navigation bar на этом экране, дабы сохранить исходную верстку.
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // Показываем обратно, когда уходим с этого экрана.
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    // MARK: - Private Methods
    private func setupInitialValues() {
        redSlider.slider.value = Float(redComponent)
        greenSlider.slider.value = Float(greenComponent)
        blueSlider.slider.value = Float(blueComponent)
        updateBackgroundColor()
    }
    
    private func setupSliderActions() {
        redSlider.valueChanged = { [weak self] value in self?.redComponent = CGFloat(value); self?.updateBackgroundColor() }
        greenSlider.valueChanged = { [weak self] value in self?.greenComponent = CGFloat(value); self?.updateBackgroundColor() }
        blueSlider.valueChanged = { [weak self] value in self?.blueComponent = CGFloat(value); self?.updateBackgroundColor() }
        
        [redSlider, greenSlider, blueSlider].forEach {
            $0.slider.addTarget(self, action: #selector(showTadahAnimation), for: [.touchUpInside, .touchUpOutside])
        }
    }
    
    private func setupButtonActions() {
        addWishButton.addTarget(self, action: #selector(addWishButtonPressed), for: .touchUpInside)
    }
    
    @objc private func addWishButtonPressed() {
        let wishStoringVC = WishStoringViewController()
        wishStoringVC.themeColor = view.backgroundColor ?? .systemGray6
        navigationController?.pushViewController(wishStoringVC, animated: true)
    }
    
    private func updateBackgroundColor() {
        let newColor = UIColor(red: redComponent, green: greenComponent, blue: blueComponent, alpha: 1.0)
        view.backgroundColor = newColor
        [redSlider, greenSlider, blueSlider].forEach { $0.setSliderColor(color: newColor) }
        addWishButton.setTitleColor(newColor, for: .normal)
    }
    
    @objc private func showTadahAnimation() {
        guard tadahLabel.alpha == 0.0 else { return }
        // Анимация появления и исчезновения с использованием констант.
        UIView.animate(withDuration: Constants.fadeInDuration, animations: { self.tadahLabel.alpha = 1.0 }) { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + Constants.displayDuration) {
                UIView.animate(withDuration: Constants.fadeOutDuration) { self.tadahLabel.alpha = 0.0 }
            }
        }
    }

    private func configureUI() {
        // Добавляем все элементы на view перед настройкой констрейнтов.
        view.addSubview(logoImageView)
        view.addSubview(descriptionLabel)
        view.addSubview(tadahLabel)
        view.addSubview(slidersStackView)
        view.addSubview(addWishButton)
        
        NSLayoutConstraint.activate([
            logoImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Constants.logoTopOffset),
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: Constants.logoWidthMultiplier),
            logoImageView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: Constants.logoHeightMultiplier),
            
            descriptionLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: Constants.descriptionTopOffset),
            descriptionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.horizontalPadding),
            descriptionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.horizontalPadding),
            
            addWishButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.horizontalPadding),
            addWishButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.horizontalPadding),
            addWishButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: Constants.bottomPadding),
            addWishButton.heightAnchor.constraint(equalToConstant: Constants.buttonHeight),
            
            slidersStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.horizontalPadding),
            slidersStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.horizontalPadding),
            slidersStackView.bottomAnchor.constraint(equalTo: addWishButton.topAnchor, constant: Constants.spacingBetweenElements),
            
            tadahLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tadahLabel.bottomAnchor.constraint(equalTo: slidersStackView.topAnchor, constant: Constants.tadahBottomOffset)
        ])
    }
}
