//
//  CustomSlider.swift
//  dprakhovPW3
//
//  Created by Данил Прахов on 11.11.2025.
//

import UIKit

final class CustomSlider: UIView {

    // Используем замыкание (closure) — способ "сообщить" наружу, что значение изменилось.
    // ViewController подпишется на это.
    var valueChanged: ((Double) -> Void)?
    
    // Сделаем слайдер public, чтобы из ViewController'а можно было иметь к нему доступ.
    // и добавить addTarget для отслеживания отпускания пальца / курсора.
    public let slider = UISlider()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // Собственный инициализатор.
    init(title: String, min: Double, max: Double) {
        super.init(frame: .zero) // .zero, потому что размер задастся Auto Layout'ом.
        
        titleLabel.text = title
        slider.minimumValue = Float(min)
        slider.maximumValue = Float(max)
        
        // Когда значение слайдера меняется, будет вызываться метод sliderValueChanged.
        slider.addTarget(self, action: #selector(sliderValueChanged), for: .valueChanged)
        
        // Вызывая настройку верстки внутри самого компонента.
        configureUI()
    }
    
    // Обязательный инициализатор, который нужен системе, но я его не использую.
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // Публичный метод, чтобы ViewController мог сменять также и цвет полоски слайдера.
    func setSliderColor(color: UIColor) {
        slider.minimumTrackTintColor = color
    }

    private func configureUI() {
        // Отключаю автоматические констрейнты для самого компонента и слайдера (настроим вручную позднее).
        translatesAutoresizingMaskIntoConstraints = false
        slider.translatesAutoresizingMaskIntoConstraints = false
        
        // Серая часть полоски слайдера.
        slider.maximumTrackTintColor = .lightGray.withAlphaComponent(0.5)
        
        // Добавляю заголовок и слайдер внутрь данного компонента.
        addSubview(titleLabel)
        addSubview(slider)
        
        // Верстка внутри компонента: все элементы привязаны друг к другу и к границам компонента.
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            // Отступ между заголовком и слайдером, чтобы было "пространство".
            slider.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            slider.leadingAnchor.constraint(equalTo: leadingAnchor),
            slider.trailingAnchor.constraint(equalTo: trailingAnchor),
            // Нижний отступ, чтобы сам компонент был повыше.
            slider.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])
    }
    
    // Этот метод вызывается каждый раз при движении ползунка.
    @objc private func sliderValueChanged() {
        // Вызываем "событие" valueChanged и передаём в него новое значение.
        valueChanged?(Double(slider.value))
    }
}
