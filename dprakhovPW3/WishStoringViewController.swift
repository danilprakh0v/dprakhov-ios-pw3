//
//  WishStoringViewController.swift
//  dprakhovPW3
//
//  Created by Данил Прахов on 11.11.2025.
//

import UIKit

final class WishStoringViewController: UIViewController {

    // MARK: - Constants
    private enum Constants {
        // Уникальный ключ для сохранения данных в UserDefaults.
        static let wishesKey = "myWishesArrayKey"
        
        // Заголовки для алертов.
        static let newWishTitle = "Make a Wish!"
        static let editWishTitle = "Edit Wish"
        
        // Настройки для Navigation Bar'а.
        static let navBarTitle = "My Wishlist"
        static let largeTitleFont = UIFont(name: "Georgia-Bold", size: 34) ?? UIFont.boldSystemFont(ofSize: 34)
        static let titleFont = UIFont(name: "Georgia-Bold", size: 18) ?? UIFont.boldSystemFont(ofSize: 18)
    }

    // MARK: - Properties
    public var themeColor: UIColor = .systemGray6
    private var wishArray: [String] = []

    // MARK: - UI Elements
    private let tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .insetGrouped)
        table.separatorStyle = .none
        table.backgroundColor = .clear
        table.translatesAutoresizingMaskIntoConstraints = false
        table.showsVerticalScrollIndicator = false
        return table
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        applyTheme()
        setupNavigationBar()
        setupLayout()
        loadWishes()
    }

    // MARK: - Theme and Style
    private func applyTheme() {
        view.backgroundColor = themeColor
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = themeColor
        
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white, .font: Constants.largeTitleFont]
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white, .font: Constants.titleFont]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = .white
    }

    // MARK: - Setup Methods
    private func setupNavigationBar() {
        title = Constants.navBarTitle
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addButtonTapped))
    }
    
    private func setupLayout() {
        view.addSubview(tableView)
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(WrittenWishCell.self, forCellReuseIdentifier: WrittenWishCell.reuseId)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // MARK: - Actions
    @objc private func addButtonTapped() {
        showWishAlert(isEditing: false, wish: nil, index: nil)
    }

    private func showWishAlert(isEditing: Bool, wish: String?, index: Int?) {
        // Заголовки алертов теперь берутся из констант.
        let title = isEditing ? Constants.editWishTitle : Constants.newWishTitle
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        alert.addTextField { $0.text = wish }
        
        let saveAction = UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let self = self, let textField = alert.textFields?.first, let newWish = textField.text, !newWish.isEmpty else { return }
            if isEditing, let index = index {
                self.wishArray[index] = newWish
                self.tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .fade)
            } else {
                self.wishArray.insert(newWish, at: 0)
                self.tableView.insertRows(at: [IndexPath(row: 0, section: 0)], with: .automatic)
            }
            self.saveWishes()
        }
        
        alert.addAction(saveAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    // MARK: - Data Persistence (UserDefaults)
    private func saveWishes() {
        // Используем константу для ключа, чтобы избежать опечаток.
        UserDefaults.standard.set(wishArray, forKey: Constants.wishesKey)
    }
    
    private func loadWishes() {
        if let loadedWishes = UserDefaults.standard.array(forKey: Constants.wishesKey) as? [String] {
            wishArray = loadedWishes
            tableView.reloadData()
        }
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension WishStoringViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { wishArray.count }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: WrittenWishCell.reuseId, for: indexPath) as? WrittenWishCell else { return UITableViewCell() }
        cell.configure(with: wishArray[indexPath.row], themeColor: themeColor)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        showWishAlert(isEditing: true, wish: wishArray[indexPath.row], index: indexPath.row)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: nil) { [weak self] _, _, completion in
            guard let self = self else { completion(false); return }
            self.tableView.performBatchUpdates({
                self.wishArray.remove(at: indexPath.row)
                self.tableView.deleteRows(at: [indexPath], with: .automatic)
                self.saveWishes()
            })
            completion(true)
        }
        deleteAction.image = UIImage(systemName: "trash")
        
        let shareAction = UIContextualAction(style: .normal, title: nil) { [weak self] _, _, completion in
            guard let self = self else { completion(false); return }
            let activityVC = UIActivityViewController(activityItems: [self.wishArray[indexPath.row]], applicationActivities: nil)
            self.present(activityVC, animated: true)
            completion(true)
        }
        shareAction.image = UIImage(systemName: "square.and.arrow.up")
        shareAction.backgroundColor = UIColor.systemBlue
        
        return UISwipeActionsConfiguration(actions: [deleteAction, shareAction])
    }
}
