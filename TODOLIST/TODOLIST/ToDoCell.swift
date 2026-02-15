import UIKit

protocol ToDoCellDelegate: AnyObject {
    func checkmarkTapped(sender: ToDoCell)
}

class ToDoCell: UITableViewCell {
    
    @IBOutlet var isCompleteButton: UIButton!
    @IBOutlet var titleLabel: UILabel!
    @IBOutlet var cardContainer: UIView!
    
    var dateLabel: UILabel!
    var categoryBadge: UIView!
    var categoryLabel: UILabel!
    var statusLabel: UILabel!  // CHANGED: Now just text, no circular background
    var priorityIndicator: UIView!
    
    weak var delegate: ToDoCellDelegate?
    
    private var gradientLayer: CAGradientLayer?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        setupCardContainer()
        setupPriorityIndicator()
        setupStatusLabel()
        setupCategoryBadge()
        setupDateLabel()
        setupConstraints()
        setupLightModernStyle()
    }
    
    func setupCardContainer() {
        // Card with shadow and rounded corners
        cardContainer.layer.cornerRadius = 16
        cardContainer.layer.shadowColor = UIColor.black.cgColor
        cardContainer.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardContainer.layer.shadowRadius = 8
        cardContainer.layer.shadowOpacity = 0.08
        cardContainer.clipsToBounds = false
    }
    
    func setupPriorityIndicator() {
        // Circular priority indicator (top right)
        priorityIndicator = UIView()
        priorityIndicator.translatesAutoresizingMaskIntoConstraints = false
        priorityIndicator.layer.cornerRadius = 6
        priorityIndicator.layer.masksToBounds = true
        cardContainer.addSubview(priorityIndicator)
    }
    
    func setupStatusLabel() {
        // CHANGED: Status text only (no rounded background)
        statusLabel = UILabel()
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.textAlignment = .right
        statusLabel.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        statusLabel.isHidden = true
        cardContainer.addSubview(statusLabel)
    }
    
    func setupCategoryBadge() {
        // Category badge container
        categoryBadge = UIView()
        categoryBadge.translatesAutoresizingMaskIntoConstraints = false
        categoryBadge.layer.cornerRadius = 12
        categoryBadge.layer.masksToBounds = true
        cardContainer.addSubview(categoryBadge)
        
        // Category emoji label
        categoryLabel = UILabel()
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        categoryLabel.textAlignment = .center
        categoryLabel.font = UIFont.systemFont(ofSize: 16)
        categoryBadge.addSubview(categoryLabel)
    }
    
    func setupDateLabel() {
        dateLabel = UILabel()
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.textAlignment = .right
        dateLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        dateLabel.textColor = UIColor(red: 0.5, green: 0.5, blue: 0.55, alpha: 1.0)
        cardContainer.addSubview(dateLabel)
    }
    
    func setupConstraints() {
        NSLayoutConstraint.activate([
            // Priority indicator (small dot - kept for reference, will be hidden when status shown)
            priorityIndicator.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 12),
            priorityIndicator.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -12),
            priorityIndicator.widthAnchor.constraint(equalToConstant: 12),
            priorityIndicator.heightAnchor.constraint(equalToConstant: 12),
            
            // CHANGED: Status label (top-right corner, text only)
            statusLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -12),
            statusLabel.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 12),
            
            // Category badge (bottom-left)
            categoryBadge.leadingAnchor.constraint(equalTo: isCompleteButton.trailingAnchor, constant: 8),
            categoryBadge.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -12),
            categoryBadge.widthAnchor.constraint(equalToConstant: 32),
            categoryBadge.heightAnchor.constraint(equalToConstant: 32),
            
            // Category emoji
            categoryLabel.centerXAnchor.constraint(equalTo: categoryBadge.centerXAnchor),
            categoryLabel.centerYAnchor.constraint(equalTo: categoryBadge.centerYAnchor),
            
            // Date label (bottom-right)
            dateLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -40),
            dateLabel.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -14),
            dateLabel.leadingAnchor.constraint(greaterThanOrEqualTo: categoryBadge.trailingAnchor, constant: 8)
        ])
    }
    
    func setupLightModernStyle() {
        // Cell background - light gray
        backgroundColor = UIColor(red: 0.95, green: 0.96, blue: 0.98, alpha: 1.0)
        contentView.backgroundColor = UIColor(red: 0.95, green: 0.96, blue: 0.98, alpha: 1.0)
        
        // Remove selection style
        selectionStyle = .none
        
        // Card background
        cardContainer.backgroundColor = .white
        
        // Title label styling
        titleLabel?.textColor = UIColor(red: 0.13, green: 0.13, blue: 0.16, alpha: 1.0)
        titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        titleLabel?.numberOfLines = 2
        titleLabel?.lineBreakMode = .byTruncatingTail
        
        // Checkmark button styling
        let config = UIImage.SymbolConfiguration(pointSize: 26, weight: .regular)
        let normalImage = UIImage(systemName: "circle", withConfiguration: config)
        let selectedImage = UIImage(systemName: "checkmark.circle.fill", withConfiguration: config)
        isCompleteButton?.setImage(normalImage, for: .normal)
        isCompleteButton?.setImage(selectedImage, for: .selected)
    }
    
    func configure(with toDo: ToDo) {
        titleLabel?.text = toDo.title
        isCompleteButton?.isSelected = toDo.isComplete
        
        // Format and display the due date
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        dateLabel?.text = formatter.string(from: toDo.dueDate)
        
        // Configure category
        categoryLabel.text = toDo.category.emoji
        let categoryColor = toDo.category.color
        categoryBadge.backgroundColor = UIColor(
            red: categoryColor.red,
            green: categoryColor.green,
            blue: categoryColor.blue,
            alpha: 0.15
        )
        
        // Button tint color from category
        isCompleteButton?.tintColor = UIColor(
            red: categoryColor.red,
            green: categoryColor.green,
            blue: categoryColor.blue,
            alpha: 1.0
        )
        
        // CHANGED: Configure status text only (no circular background)
        let dateStatus = toDo.dateStatus
        if let statusText = dateStatus.label, !toDo.isComplete {
            statusLabel.text = statusText
            statusLabel.isHidden = false
            
            if let highlightColor = dateStatus.highlightColor {
                // Just set the text color, no background
                statusLabel.textColor = UIColor(
                    red: highlightColor.red,
                    green: highlightColor.green,
                    blue: highlightColor.blue,
                    alpha: 1.0
                )
                
                // Hide priority indicator when status is shown (to avoid clutter)
                priorityIndicator.isHidden = true
            }
        } else {
            statusLabel.isHidden = true
            
            // Show subtle priority indicator for non-urgent tasks
            if !toDo.isComplete && dateStatus.highlightColor != nil {
                if let highlightColor = dateStatus.highlightColor {
                    priorityIndicator.backgroundColor = UIColor(
                        red: highlightColor.red,
                        green: highlightColor.green,
                        blue: highlightColor.blue,
                        alpha: 1.0
                    )
                    priorityIndicator.isHidden = false
                }
            } else {
                priorityIndicator.isHidden = true
            }
        }
        
        // Completed styling
        if toDo.isComplete {
            titleLabel?.alpha = 0.5
            dateLabel?.alpha = 0.5
            categoryBadge?.alpha = 0.5
            
            // Add subtle green tint to card
            addCompletedGradient()
        } else {
            titleLabel?.alpha = 1.0
            dateLabel?.alpha = 1.0
            categoryBadge?.alpha = 1.0
            
            // Add colorful gradient based on category
            addCategoryGradient(color: categoryColor)
        }
    }
    
    func addCategoryGradient(color: (red: Double, green: Double, blue: Double)) {
        // Remove existing gradient
        gradientLayer?.removeFromSuperlayer()
        
        // Create subtle gradient overlay
        let gradient = CAGradientLayer()
        gradient.frame = cardContainer.bounds
        
        let startColor = UIColor(
            red: color.red,
            green: color.green,
            blue: color.blue,
            alpha: 0.08
        ).cgColor
        
        let endColor = UIColor.white.cgColor
        
        gradient.colors = [startColor, endColor]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.cornerRadius = 16
        
        cardContainer.layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient
    }
    
    func addCompletedGradient() {
        // Remove existing gradient
        gradientLayer?.removeFromSuperlayer()
        
        // Create green completion gradient
        let gradient = CAGradientLayer()
        gradient.frame = cardContainer.bounds
        
        let startColor = UIColor(red: 0.2, green: 0.8, blue: 0.5, alpha: 0.1).cgColor
        let endColor = UIColor.white.cgColor
        
        gradient.colors = [startColor, endColor]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.cornerRadius = 16
        
        cardContainer.layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // Update gradient frame when cell size changes
        gradientLayer?.frame = cardContainer.bounds
    }
    
    @IBAction func completeButtonTapped(_ sender: UIButton) {
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Animate button with bounce
        UIView.animate(withDuration: 0.15, delay: 0, options: .curveEaseOut) {
            sender.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
        } completion: { _ in
            UIView.animate(withDuration: 0.15, delay: 0, options: .curveEaseIn) {
                sender.transform = .identity
            }
        }
        
        delegate?.checkmarkTapped(sender: self)
    }
}
