import UIKit

class ToDoDetailTableViewController: UITableViewController {
    
    // MARK: - Outlets
    
    @IBOutlet var titleTextField: UITextField!
    @IBOutlet var isCompleteButton: UIButton!
    @IBOutlet var dueDateLabel: UILabel!
    @IBOutlet var dueDateDatePicker: UIDatePicker!
    @IBOutlet var notesTextView: UITextView!
    @IBOutlet var saveButton: UIBarButtonItem!
    
    // MARK: - Properties
    
    var toDo: ToDo?
    var isDatePickerHidden = true
    var selectedCategory: ToDo.Category = .personal
    
    // Index paths
    let dateLabelIndexPath = IndexPath(row: 0, section: 1)
    let datePickerIndexPath = IndexPath(row: 1, section: 1)
    let categoryIndexPath = IndexPath(row: 2, section: 1)
    let notesIndexPath = IndexPath(row: 0, section: 2)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Apply Light Modern theme
        setupLightModernTheme()
        
        let currentDueDate: Date
        if let toDo = toDo {
            navigationItem.title = "Edit Task"
            titleTextField.text = toDo.title
            isCompleteButton.isSelected = toDo.isComplete
            currentDueDate = toDo.dueDate
            notesTextView.text = toDo.notes
            selectedCategory = toDo.category
        } else {
            navigationItem.title = "New Task"
            currentDueDate = Date().addingTimeInterval(24*60*60)
            notesTextView.text = ""
        }
        
        dueDateDatePicker.date = currentDueDate
        updateDueDateLabel(date: dueDateDatePicker.date)
        updateSaveButtonState()
    }
    
    // MARK: - Light Modern Theme Setup
    
    func setupLightModernTheme() {
        // Background - light gray/blue
        let bgColor = UIColor(red: 0.95, green: 0.96, blue: 0.98, alpha: 1.0)
        view.backgroundColor = bgColor
        tableView.backgroundColor = bgColor
        
        // Table view styling
        tableView.separatorColor = UIColor(red: 0.85, green: 0.85, blue: 0.88, alpha: 1.0)
        
        // Navigation bar - white with shadow
        if let navigationBar = navigationController?.navigationBar {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .white
            appearance.shadowColor = UIColor.black.withAlphaComponent(0.1)
            
            appearance.titleTextAttributes = [
                .foregroundColor: UIColor(red: 0.13, green: 0.13, blue: 0.16, alpha: 1.0),
                .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
            ]
            
            navigationBar.standardAppearance = appearance
            navigationBar.scrollEdgeAppearance = appearance
            navigationBar.compactAppearance = appearance
            navigationBar.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
        }
        
        // Text field styling
        titleTextField.textColor = UIColor(red: 0.13, green: 0.13, blue: 0.16, alpha: 1.0)
        titleTextField.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
        titleTextField.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        titleTextField.attributedPlaceholder = NSAttributedString(
            string: "Task title",
            attributes: [.foregroundColor: UIColor.lightGray]
        )
        
        // Complete button styling with colorful look
        let config = UIImage.SymbolConfiguration(pointSize: 30, weight: .regular)
        let normalImage = UIImage(systemName: "circle", withConfiguration: config)
        let selectedImage = UIImage(systemName: "checkmark.circle.fill", withConfiguration: config)
        isCompleteButton.setImage(normalImage, for: .normal)
        isCompleteButton.setImage(selectedImage, for: .selected)
        isCompleteButton.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
        
        // Date label styling
        dueDateLabel.textColor = UIColor(red: 0.13, green: 0.13, blue: 0.16, alpha: 1.0)
        dueDateLabel.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        
        // Date picker styling
        dueDateDatePicker.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
        if #available(iOS 14.0, *) {
            dueDateDatePicker.preferredDatePickerStyle = .wheels
        }
        
        // Notes text view styling
        notesTextView.textColor = UIColor(red: 0.13, green: 0.13, blue: 0.16, alpha: 1.0)
        notesTextView.backgroundColor = .white
        notesTextView.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
        notesTextView.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        notesTextView.layer.cornerRadius = 12
        notesTextView.clipsToBounds = true
        notesTextView.layer.borderWidth = 1
        notesTextView.layer.borderColor = UIColor(red: 0.9, green: 0.9, blue: 0.92, alpha: 1.0).cgColor
        notesTextView.textContainerInset = UIEdgeInsets(top: 12, left: 8, bottom: 12, right: 8)
        
        // Save button styling
        saveButton.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0)
        
        // Status bar
        if #available(iOS 13.0, *) {
            overrideUserInterfaceStyle = .light
        }
    }
    
    // MARK: - Helper Methods
    
    func updateDueDateLabel(date: Date) {
        dueDateLabel.text =
            date.formatted(.dateTime.month(.defaultDigits).day()
                          .year(.twoDigits).hour().minute())
    }
    
    func updateSaveButtonState() {
        let shouldEnableSaveButton =
            titleTextField.text?.isEmpty == false
        saveButton.isEnabled = shouldEnableSaveButton
        
        // Visual feedback for enabled/disabled state
        saveButton.tintColor = shouldEnableSaveButton ?
            UIColor(red: 0.2, green: 0.4, blue: 0.95, alpha: 1.0) :
            UIColor.lightGray
    }
    
    // MARK: - Table View Delegate
    
    override func tableView(_ tableView: UITableView,
                            heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch indexPath {
        case datePickerIndexPath where isDatePickerHidden == true:
            return 0
        case notesIndexPath:
            return 200
        default:
            return UITableView.automaticDimension
        }
    }
    
    override func tableView(_ tableView: UITableView,
                            estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        switch indexPath {
        case datePickerIndexPath:
            return 216
        case notesIndexPath:
            return 200
        default:
            return UITableView.automaticDimension
        }
    }
    
    override func tableView(_ tableView: UITableView,
                            didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath == dateLabelIndexPath {
            // Toggle date picker
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            
            isDatePickerHidden.toggle()
            updateDueDateLabel(date: dueDateDatePicker.date)
            tableView.beginUpdates()
            tableView.endUpdates()
        } else if indexPath == categoryIndexPath {
            // Show category picker
            showCategoryPicker()
        }
    }
    
    override func tableView(_ tableView: UITableView,
                            willDisplay cell: UITableViewCell,
                            forRowAt indexPath: IndexPath) {
        // Apply white background to cells (light mode)
        cell.backgroundColor = .white
        
        // Configure category cell dynamically
        if indexPath == categoryIndexPath {
            cell.textLabel?.text = "Category"
            cell.textLabel?.textColor = UIColor(red: 0.13, green: 0.13, blue: 0.16, alpha: 1.0)
            cell.textLabel?.font = UIFont.systemFont(ofSize: 17, weight: .regular)
            
            cell.detailTextLabel?.text = selectedCategory.displayName
            cell.detailTextLabel?.textColor = UIColor(red: 0.5, green: 0.5, blue: 0.55, alpha: 1.0)
            cell.detailTextLabel?.font = UIFont.systemFont(ofSize: 17, weight: .regular)
            
            cell.accessoryType = .disclosureIndicator
        }
        
        // Style text labels for all cells
        cell.textLabel?.textColor = UIColor(red: 0.13, green: 0.13, blue: 0.16, alpha: 1.0)
        cell.detailTextLabel?.textColor = UIColor(red: 0.5, green: 0.5, blue: 0.55, alpha: 1.0)
    }
    
    override func tableView(_ tableView: UITableView,
                            willDisplayHeaderView view: UIView,
                            forSection section: Int) {
        // Style section headers
        if let header = view as? UITableViewHeaderFooterView {
            header.textLabel?.textColor = UIColor(red: 0.5, green: 0.5, blue: 0.55, alpha: 1.0)
            header.textLabel?.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        }
    }
    
    // MARK: - Category Picker
    
    func showCategoryPicker() {
        // Create custom view controller for grid
        let pickerVC = CategoryGridViewController()
        pickerVC.selectedCategory = selectedCategory
        
        // Create alert controller
        let alertController = UIAlertController(
            title: "Select Category",
            message: nil,
            preferredStyle: .actionSheet
        )
        
        alertController.setValue(pickerVC, forKey: "contentViewController")
        
        // Add done button - only update when Done is tapped
        let doneAction = UIAlertAction(title: "Done", style: .default) { [weak self] _ in
            guard let self = self else { return }
            
            // Get the selected category from the picker
            self.selectedCategory = pickerVC.selectedCategory
            
            // Update the category cell immediately
            if let cell = self.tableView.cellForRow(at: self.categoryIndexPath) {
                cell.detailTextLabel?.text = self.selectedCategory.displayName
            }
            
            // Also reload to ensure it's properly updated
            self.tableView.reloadRows(at: [self.categoryIndexPath], with: .none)
            
            // Update button color to match category
            let categoryColor = pickerVC.selectedCategory.color
            self.isCompleteButton.tintColor = UIColor(
                red: categoryColor.red,
                green: categoryColor.green,
                blue: categoryColor.blue,
                alpha: 1.0
            )
            
            // Haptic feedback
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }
        
        alertController.addAction(doneAction)
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = alertController.popoverPresentationController {
            popover.sourceView = tableView
            popover.sourceRect = tableView.rectForRow(at: categoryIndexPath)
        }
        
        present(alertController, animated: true)
    }
    
    // MARK: - Actions
    
    @IBAction func textEditingChanged(_ sender: UITextField) {
        updateSaveButtonState()
    }
    
    @IBAction func returnPressed(_ sender: UITextField) {
        sender.resignFirstResponder()
    }
    
    @IBAction func isCompleteButtonTapped(_ sender: UIButton) {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        isCompleteButton.isSelected.toggle()
        
        // Animate button with spring
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.8, options: .curveEaseInOut) {
            sender.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        } completion: { _ in
            UIView.animate(withDuration: 0.2) {
                sender.transform = .identity
            }
        }
    }
    
    @IBAction func datePickerChanged(_ sender: UIDatePicker) {
        updateDueDateLabel(date: sender.date)
    }
    
    // MARK: - Navigation
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        super.prepare(for: segue, sender: sender)
        
        guard segue.identifier == "saveUnwind" else { return }
        
        let title = titleTextField.text!
        let isComplete = isCompleteButton.isSelected
        let dueDate = dueDateDatePicker.date
        let notes = notesTextView.text
        
        if toDo != nil {
            toDo?.title = title
            toDo?.isComplete = isComplete
            toDo?.dueDate = dueDate
            toDo?.notes = notes
            toDo?.category = selectedCategory
        } else {
            toDo = ToDo(title: title,
                       isComplete: isComplete,
                       dueDate: dueDate,
                       notes: notes,
                       category: selectedCategory)
        }
    }
}

// MARK: - Category Grid View Controller

class CategoryGridViewController: UIViewController {
    
    var selectedCategory: ToDo.Category = .personal
    
    private var categoryButtons: [UIButton] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        preferredContentSize = CGSize(width: 320, height: 280)
        view.backgroundColor = .clear
        
        setupGrid()
    }
    
    func setupGrid() {
        // Create grid layout (3 columns x 2 rows)
        let padding: CGFloat = 16
        let spacing: CGFloat = 12
        let columns: CGFloat = 3
        let rows: CGFloat = 2
        
        let totalWidth: CGFloat = 320 - (padding * 2)
        let totalSpacing = spacing * (columns - 1)
        let cardWidth = (totalWidth - totalSpacing) / columns
        let cardHeight: CGFloat = 90
        
        let categories = ToDo.Category.allCases
        
        for (index, category) in categories.enumerated() {
            let row = CGFloat(index / Int(columns))
            let col = CGFloat(index % Int(columns))
            
            let x = padding + (col * (cardWidth + spacing))
            let y = 20 + (row * (cardHeight + spacing))
            
            let button = createCategoryCard(
                category: category,
                frame: CGRect(x: x, y: y, width: cardWidth, height: cardHeight)
            )
            
            view.addSubview(button)
            categoryButtons.append(button)
        }
    }
    
    func createCategoryCard(category: ToDo.Category, frame: CGRect) -> UIButton {
        let button = UIButton(type: .custom)
        button.frame = frame
        button.tag = category.hashValue
        
        // Background color
        let color = category.color
        let bgColor = UIColor(
            red: color.red,
            green: color.green,
            blue: color.blue,
            alpha: 0.15
        )
        button.backgroundColor = bgColor
        
        // Border and corner radius
        button.layer.cornerRadius = 16
        button.layer.borderWidth = 2
        
        if category == selectedCategory {
            // Selected state
            button.layer.borderColor = UIColor(
                red: color.red,
                green: color.green,
                blue: color.blue,
                alpha: 1.0
            ).cgColor
            button.backgroundColor = UIColor(
                red: color.red,
                green: color.green,
                blue: color.blue,
                alpha: 0.25
            )
        } else {
            // Unselected state
            button.layer.borderColor = UIColor.clear.cgColor
        }
        
        // Create vertical stack for emoji and label
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 4
        stackView.isUserInteractionEnabled = false
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        // Emoji label
        let emojiLabel = UILabel()
        emojiLabel.text = category.emoji
        emojiLabel.font = UIFont.systemFont(ofSize: 32)
        emojiLabel.textAlignment = .center
        
        // Name label
        let nameLabel = UILabel()
        nameLabel.text = category.rawValue
        nameLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        nameLabel.textAlignment = .center
        nameLabel.textColor = UIColor(
            red: color.red,
            green: color.green,
            blue: color.blue,
            alpha: 1.0
        )
        
        stackView.addArrangedSubview(emojiLabel)
        stackView.addArrangedSubview(nameLabel)
        
        button.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: button.centerYAnchor)
        ])
        
        // Add shadow
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowRadius = 4
        button.layer.shadowOpacity = 0.1
        
        // Add tap action
        button.addTarget(self, action: #selector(categoryCardTapped(_:)), for: .touchUpInside)
        
        return button
    }
    
    @objc func categoryCardTapped(_ sender: UIButton) {
        // Find the tapped category
        guard let category = ToDo.Category.allCases.first(where: { $0.hashValue == sender.tag }) else {
            return
        }
        
        // Update selection
        selectedCategory = category
        
        // Update all buttons
        for button in categoryButtons {
            let btnCategory = ToDo.Category.allCases.first(where: { $0.hashValue == button.tag })!
            let color = btnCategory.color
            
            if btnCategory == selectedCategory {
                // Selected state with animation
                UIView.animate(withDuration: 0.2) {
                    button.layer.borderColor = UIColor(
                        red: color.red,
                        green: color.green,
                        blue: color.blue,
                        alpha: 1.0
                    ).cgColor
                    button.backgroundColor = UIColor(
                        red: color.red,
                        green: color.green,
                        blue: color.blue,
                        alpha: 0.25
                    )
                    button.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
                }
                
                UIView.animate(withDuration: 0.15, delay: 0.1, options: .curveEaseOut) {
                    button.transform = .identity
                }
            } else {
                // Unselected state
                UIView.animate(withDuration: 0.2) {
                    button.layer.borderColor = UIColor.clear.cgColor
                    button.backgroundColor = UIColor(
                        red: color.red,
                        green: color.green,
                        blue: color.blue,
                        alpha: 0.15
                    )
                }
            }
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}
