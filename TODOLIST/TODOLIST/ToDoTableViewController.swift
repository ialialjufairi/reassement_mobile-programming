import UIKit

class ToDoTableViewController: UITableViewController,
                               ToDoCellDelegate,
                               UISearchResultsUpdating {
    
    var toDos = [ToDo]()
    var filteredToDos = [ToDo]()
    let searchController = UISearchController(searchResultsController: nil)
    
    // Filtering
    var selectedCategory: ToDo.Category? = nil
    
    var isSearching: Bool {
        return searchController.isActive && !searchBarIsEmpty
    }
    
    var searchBarIsEmpty: Bool {
        return searchController.searchBar.text?.isEmpty ?? true
    }
    
    var displayedToDos: [ToDo] {
        var todos = isSearching ? filteredToDos : toDos
        
        // Apply category filter
        if let category = selectedCategory {
            todos = todos.filter { $0.category == category }
        }
        
        return todos
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Load saved to-dos or use sample data
        if let savedToDos = ToDo.loadToDos() {
            toDos = savedToDos
        } else {
            toDos = ToDo.loadSampleToDos()
        }
        
        // Set up search controller
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search tasks..."
        
        // Style the search bar for light theme
        searchController.searchBar.barStyle = .default
        searchController.searchBar.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
        searchController.searchBar.searchTextField.backgroundColor = .white
        searchController.searchBar.searchTextField.layer.cornerRadius = 10
        searchController.searchBar.searchTextField.clipsToBounds = true
        
        // Add search bar to navigation
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = true
        definesPresentationContext = true
        
        // Set up category filter chips
        setupCategoryFilter()
        
        // CHANGED: Create custom Delete button instead of editButtonItem
        let deleteButton = UIBarButtonItem(title: "Delete", style: .plain, target: self, action: #selector(toggleEditMode))
        deleteButton.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
        navigationItem.leftBarButtonItem = deleteButton
        
        // CHANGED: Create custom Add button with text instead of + symbol
        let addButton = UIBarButtonItem(title: "Add", style: .plain, target: self, action: #selector(addButtonTapped))
        addButton.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
        navigationItem.rightBarButtonItem = addButton
        
        // Apply light theme
        applyLightTheme()
        
        // Adjust table view
        tableView.separatorStyle = .none
        tableView.rowHeight = 100
    }
    
    // MARK: - Button Actions
    
    @objc func toggleEditMode() {
        // Show action sheet to select task to delete
        showDeleteTaskActionSheet()
    }
    
    @objc func addButtonTapped() {
        // Perform segue to add new task
        performSegue(withIdentifier: "addToDo", sender: nil)
    }
    
    func showDeleteTaskActionSheet() {
        if displayedToDos.isEmpty {
            // Show alert if no tasks
            let alert = UIAlertController(
                title: "No Tasks",
                message: "There are no tasks to delete.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        let alert = UIAlertController(
            title: "Delete Task",
            message: "Select a task to delete",
            preferredStyle: .actionSheet
        )
        
        // Add action for each task
        for (index, toDo) in displayedToDos.enumerated() {
            let action = UIAlertAction(title: toDo.title, style: .default) { [weak self] _ in
                self?.confirmDeleteTask(at: index)
            }
            alert.addAction(action)
        }
        
        // Add cancel button
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = alert.popoverPresentationController {
            popover.barButtonItem = navigationItem.leftBarButtonItem
        }
        
        present(alert, animated: true)
    }
    
    func confirmDeleteTask(at index: Int) {
        let toDo = displayedToDos[index]
        
        let confirmAlert = UIAlertController(
            title: "Delete '\(toDo.title)'?",
            message: "This action cannot be undone.",
            preferredStyle: .alert
        )
        
        let deleteAction = UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.deleteTask(toDo)
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        
        confirmAlert.addAction(deleteAction)
        confirmAlert.addAction(cancelAction)
        
        present(confirmAlert, animated: true)
    }
    
    func deleteTask(_ toDoToDelete: ToDo) {
        // Find the index in displayed todos
        guard let displayedIndex = displayedToDos.firstIndex(of: toDoToDelete) else { return }
        
        // Find and remove from main array
        if let mainIndex = toDos.firstIndex(of: toDoToDelete) {
            toDos.remove(at: mainIndex)
        }
        
        // Animate the deletion
        let indexPath = IndexPath(row: displayedIndex, section: 0)
        tableView.deleteRows(at: [indexPath], with: .fade)
        
        // Save changes
        ToDo.saveToDos(toDos)
        
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    func applyLightTheme() {
        // Background - light gray/blue
        let bgColor = UIColor(red: 0.95, green: 0.96, blue: 0.98, alpha: 1.0)
        view.backgroundColor = bgColor
        tableView.backgroundColor = bgColor
        
        // Navigation bar - white with shadow
        if let navigationBar = navigationController?.navigationBar {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .white
            appearance.shadowColor = UIColor.black.withAlphaComponent(0.1)
            
            appearance.largeTitleTextAttributes = [
                .foregroundColor: UIColor(red: 0.13, green: 0.13, blue: 0.16, alpha: 1.0),
                .font: UIFont.systemFont(ofSize: 34, weight: .bold)
            ]
            appearance.titleTextAttributes = [
                .foregroundColor: UIColor(red: 0.13, green: 0.13, blue: 0.16, alpha: 1.0),
                .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
            ]
            
            navigationBar.standardAppearance = appearance
            navigationBar.scrollEdgeAppearance = appearance
            navigationBar.compactAppearance = appearance
            navigationBar.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
        }
        
        // Status bar
        if #available(iOS 13.0, *) {
            overrideUserInterfaceStyle = .light
        }
    }
    
    // MARK: - Category Filter Setup
    
    var categoryScrollView: UIScrollView!
    var categoryStackView: UIStackView!
    var categoryChips: [UIButton] = []
    
    func setupCategoryFilter() {
        // Create scroll view for horizontal category chips
        categoryScrollView = UIScrollView()
        categoryScrollView.translatesAutoresizingMaskIntoConstraints = false
        categoryScrollView.showsHorizontalScrollIndicator = false
        categoryScrollView.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        // Create stack view for chips
        categoryStackView = UIStackView()
        categoryStackView.translatesAutoresizingMaskIntoConstraints = false
        categoryStackView.axis = .horizontal
        categoryStackView.spacing = 10
        categoryStackView.alignment = .center
        categoryScrollView.addSubview(categoryStackView)
        
        // Add "All" chip
        let allChip = createCategoryChip(title: "All Tasks", category: nil, isSelected: true)
        categoryStackView.addArrangedSubview(allChip)
        categoryChips.append(allChip)
        
        // Add category chips
        for category in ToDo.Category.allCases {
            let chip = createCategoryChip(title: category.displayName, category: category, isSelected: false)
            categoryStackView.addArrangedSubview(chip)
            categoryChips.append(chip)
        }
        
        // Add scroll view to table header
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 60))
        headerView.backgroundColor = UIColor(red: 0.95, green: 0.96, blue: 0.98, alpha: 1.0)
        headerView.addSubview(categoryScrollView)
        
        NSLayoutConstraint.activate([
            categoryScrollView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            categoryScrollView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            categoryScrollView.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 8),
            categoryScrollView.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -8),
            
            categoryStackView.leadingAnchor.constraint(equalTo: categoryScrollView.leadingAnchor),
            categoryStackView.trailingAnchor.constraint(equalTo: categoryScrollView.trailingAnchor),
            categoryStackView.topAnchor.constraint(equalTo: categoryScrollView.topAnchor),
            categoryStackView.bottomAnchor.constraint(equalTo: categoryScrollView.bottomAnchor),
            categoryStackView.heightAnchor.constraint(equalTo: categoryScrollView.heightAnchor)
        ])
        
        tableView.tableHeaderView = headerView
    }
    
    func createCategoryChip(title: String, category: ToDo.Category?, isSelected: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        button.contentEdgeInsets = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
        button.layer.cornerRadius = 20
        button.layer.masksToBounds = true
        
        // Store category as tag (using hash for unique identification)
        if let category = category {
            button.tag = category.hashValue
        } else {
            button.tag = -1 // "All" button
        }
        
        // Style based on selection and category
        updateChipAppearance(button: button, category: category, isSelected: isSelected)
        
        // Add tap action
        button.addTarget(self, action: #selector(categoryChipTapped(_:)), for: .touchUpInside)
        
        return button
    }
    
    func updateChipAppearance(button: UIButton, category: ToDo.Category?, isSelected: Bool) {
        if isSelected {
            // Selected state - filled with color
            if let category = category {
                let color = category.color
                button.backgroundColor = UIColor(
                    red: color.red,
                    green: color.green,
                    blue: color.blue,
                    alpha: 1.0
                )
                button.setTitleColor(.white, for: .normal)
            } else {
                // "All" button - blue
                button.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
                button.setTitleColor(.white, for: .normal)
            }
            
            // Add subtle shadow
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOffset = CGSize(width: 0, height: 2)
            button.layer.shadowRadius = 4
            button.layer.shadowOpacity = 0.15
        } else {
            // Unselected state - outlined
            button.backgroundColor = .white
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOffset = CGSize(width: 0, height: 1)
            button.layer.shadowRadius = 2
            button.layer.shadowOpacity = 0.08
            
            if let category = category {
                let color = category.color
                button.setTitleColor(UIColor(
                    red: color.red,
                    green: color.green,
                    blue: color.blue,
                    alpha: 1.0
                ), for: .normal)
            } else {
                button.setTitleColor(UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0), for: .normal)
            }
        }
    }
    
    @objc func categoryChipTapped(_ sender: UIButton) {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        // Update selected category
        if sender.tag == -1 {
            selectedCategory = nil
            navigationItem.title = "Tasks"
        } else {
            for category in ToDo.Category.allCases {
                if category.hashValue == sender.tag {
                    selectedCategory = category
                    navigationItem.title = "\(category.emoji) \(category.rawValue)"
                    break
                }
            }
        }
        
        // Update all chip appearances
        for (index, chip) in categoryChips.enumerated() {
            let category: ToDo.Category?
            if index == 0 {
                category = nil // "All" chip
            } else {
                category = ToDo.Category.allCases[index - 1]
            }
            
            let isSelected = (selectedCategory == nil && category == nil) || (selectedCategory == category)
            updateChipAppearance(button: chip, category: category, isSelected: isSelected)
        }
        
        // Reload table
        tableView.reloadData()
    }
    
    // MARK: - Table View Data Source
    
    override func tableView(_ tableView: UITableView,
                            numberOfRowsInSection section: Int) -> Int {
        let count = displayedToDos.count
        
        // Show empty state if no tasks
        if count == 0 {
            showEmptyState()
        } else {
            hideEmptyState()
        }
        
        return count
    }
    
    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: "ToDoCellIdentifier",
            for: indexPath) as! ToDoCell
        
        let toDo = displayedToDos[indexPath.row]
        cell.configure(with: toDo)
        cell.delegate = self
        
        return cell
    }
    
    // MARK: - Empty State
    
    var emptyStateView: UIView?
    
    func showEmptyState() {
        if emptyStateView == nil {
            let containerView = UIView()
            containerView.translatesAutoresizingMaskIntoConstraints = false
            
            // Empty icon
            let iconView = UIImageView()
            iconView.translatesAutoresizingMaskIntoConstraints = false
            iconView.image = UIImage(systemName: "checkmark.circle")
            iconView.tintColor = UIColor(red: 0.7, green: 0.7, blue: 0.73, alpha: 1.0)
            iconView.contentMode = .scaleAspectFit
            containerView.addSubview(iconView)
            
            // Empty label
            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            label.textAlignment = .center
            label.numberOfLines = 0
            label.font = UIFont.systemFont(ofSize: 17, weight: .medium)
            label.textColor = UIColor(red: 0.5, green: 0.5, blue: 0.55, alpha: 1.0)
            
            if selectedCategory != nil {
                label.text = "No tasks in this category\nTap Add to create one"
            } else {
                label.text = "No tasks yet\nTap Add to create your first task"
            }
            
            containerView.addSubview(label)
            
            NSLayoutConstraint.activate([
                iconView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
                iconView.topAnchor.constraint(equalTo: containerView.topAnchor),
                iconView.widthAnchor.constraint(equalToConstant: 80),
                iconView.heightAnchor.constraint(equalToConstant: 80),
                
                label.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 16),
                label.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
                label.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
                label.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
            ])
            
            tableView.backgroundView = containerView
            emptyStateView = containerView
        }
        
        emptyStateView?.isHidden = false
    }
    
    func hideEmptyState() {
        emptyStateView?.isHidden = true
        tableView.backgroundView = nil
    }
    
    // MARK: - Table View Delegate
    
    override func tableView(_ tableView: UITableView,
                            heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
    
    // MARK: - ToDoCellDelegate
    
    func checkmarkTapped(sender: ToDoCell) {
        if let indexPath = tableView.indexPath(for: sender) {
            let displayedToDo = displayedToDos[indexPath.row]
            
            // Find in main array and toggle
            if let mainIndex = toDos.firstIndex(of: displayedToDo) {
                toDos[mainIndex].isComplete.toggle()
                tableView.reloadRows(at: [indexPath], with: .automatic)
                ToDo.saveToDos(toDos)
            }
        }
    }
    
    // MARK: - Navigation
    
    @IBAction func unwindToToDoList(segue: UIStoryboardSegue) {
        guard segue.identifier == "saveUnwind" else { return }
        let sourceViewController = segue.source as!
                                   ToDoDetailTableViewController
        
        if let toDo = sourceViewController.toDo {
            if let indexOfExistingToDo = toDos.firstIndex(of: toDo) {
                // Update existing to-do
                toDos[indexOfExistingToDo] = toDo
                tableView.reloadData()
            } else {
                // Add new to-do
                toDos.append(toDo)
                tableView.reloadData()
            }
        }
        
        ToDo.saveToDos(toDos)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "editToDo" {
            let indexPath = tableView.indexPath(for: sender as! UITableViewCell)!
            let selectedToDo = displayedToDos[indexPath.row]
            let navController = segue.destination as! UINavigationController
            let detailController = navController.topViewController as!
                                  ToDoDetailTableViewController
            detailController.toDo = selectedToDo
        }
    }
    
    // MARK: - Search Methods
    
    func updateSearchResults(for searchController: UISearchController) {
        let searchBar = searchController.searchBar
        filterContentForSearchText(searchBar.text!)
    }
    
    func filterContentForSearchText(_ searchText: String) {
        filteredToDos = toDos.filter { (toDo: ToDo) -> Bool in
            return toDo.title.lowercased().contains(searchText.lowercased()) ||
                   (toDo.notes?.lowercased().contains(searchText.lowercased()) ?? false)
        }
        
        tableView.reloadData()
    }
}
