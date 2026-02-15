import Foundation

struct ToDo: Equatable, Codable {
    let id: UUID
    var title: String
    var isComplete: Bool
    var dueDate: Date
    var notes: String?
    var category: Category
    
    init(title: String, isComplete: Bool, dueDate: Date, notes: String?, category: Category = .personal) {
        self.id = UUID()
        self.title = title
        self.isComplete = isComplete
        self.dueDate = dueDate
        self.notes = notes
        self.category = category
    }
    
    static func ==(lhs: ToDo, rhs: ToDo) -> Bool {
        return lhs.id == rhs.id
    }
    
    // MARK: - Category Enum
    
    enum Category: String, Codable, CaseIterable {
        case work = "Work"
        case personal = "Personal"
        case shopping = "Shopping"
        case health = "Health"
        case study = "Study"
        case home = "Home"
        
        var emoji: String {
            switch self {
            case .work: return "💼"
            case .personal: return "👤"
            case .shopping: return "🛒"
            case .health: return "❤️"
            case .study: return "📚"
            case .home: return "🏠"
            }
        }
        
        var color: (red: Double, green: Double, blue: Double) {
            switch self {
            case .work: return (0.2, 0.4, 0.95)       // Bright Blue
            case .personal: return (0.6, 0.3, 0.9)    // Purple
            case .shopping: return (1.0, 0.45, 0.2)   // Coral
            case .health: return (1.0, 0.23, 0.35)    // Red-Pink
            case .study: return (0.2, 0.8, 0.5)       // Mint Green
            case .home: return (1.0, 0.75, 0.0)       // Gold
            }
        }
        
        var displayName: String {
            return "\(emoji) \(rawValue)"
        }
    }
    
    // MARK: - Date Status
    
    enum DateStatus {
        case overdue
        case today
        case tomorrow
        case upcoming
        case future
        
        var highlightColor: (red: Double, green: Double, blue: Double)? {
            switch self {
            case .overdue:
                return (1.0, 0.23, 0.35) // Red-Pink
            case .today:
                return (1.0, 0.6, 0.0)   // Orange
            case .tomorrow:
                return (1.0, 0.75, 0.0)  // Gold
            case .upcoming:
                return (0.2, 0.4, 0.95)  // Blue
            case .future:
                return nil // No highlight
            }
        }
        
        var label: String? {
            switch self {
            case .overdue: return "OVERDUE"
            case .today: return "TODAY"
            case .tomorrow: return "TOMORROW"
            case .upcoming: return nil
            case .future: return nil
            }
        }
    }
    
    var dateStatus: DateStatus {
        let calendar = Calendar.current
        let now = Date()
        
        // Remove time components for date comparison
        let todoDate = calendar.startOfDay(for: dueDate)
        let todayDate = calendar.startOfDay(for: now)
        
        if todoDate < todayDate && !isComplete {
            return .overdue
        } else if calendar.isDateInToday(dueDate) {
            return .today
        } else if calendar.isDateInTomorrow(dueDate) {
            return .tomorrow
        } else if let daysDiff = calendar.dateComponents([.day], from: todayDate, to: todoDate).day,
                  daysDiff <= 7 && daysDiff > 1 {
            return .upcoming
        } else {
            return .future
        }
    }
    
    // MARK: - File Management
    
    static let documentsDirectory =
        FileManager.default.urls(for: .documentDirectory,
                                in: .userDomainMask).first!
    
    static let archiveURL =
        documentsDirectory.appendingPathComponent("toDos")
                          .appendingPathExtension("plist")
    
    // MARK: - Load from Disk
    
    static func loadToDos() -> [ToDo]? {
        guard let codedToDos = try? Data(contentsOf: archiveURL) else {
            return nil
        }
        
        let propertyListDecoder = PropertyListDecoder()
        return try? propertyListDecoder.decode(Array<ToDo>.self,
                                               from: codedToDos)
    }
    
    // MARK: - Save to Disk
    
    static func saveToDos(_ toDos: [ToDo]) {
        let propertyListEncoder = PropertyListEncoder()
        let codedToDos = try? propertyListEncoder.encode(toDos)
        try? codedToDos?.write(to: archiveURL,
                               options: .noFileProtection)
    }
    
    // MARK: - Sample Data
    
    static func loadSampleToDos() -> [ToDo] {
        let calendar = Calendar.current
        let today = Date()
        
        let toDo1 = ToDo(
            title: "Finish project proposal",
            isComplete: false,
            dueDate: calendar.date(byAdding: .day, value: -2, to: today)!, // Overdue
            notes: "Need to submit by end of week",
            category: .work
        )
        
        let toDo2 = ToDo(
            title: "Buy groceries",
            isComplete: false,
            dueDate: today, // Today
            notes: "Milk, eggs, bread, vegetables",
            category: .shopping
        )
        
        let toDo3 = ToDo(
            title: "Doctor appointment",
            isComplete: false,
            dueDate: calendar.date(byAdding: .day, value: 1, to: today)!, // Tomorrow
            notes: "Annual checkup at 2 PM",
            category: .health
        )
        
        let toDo4 = ToDo(
            title: "Study for exam",
            isComplete: false,
            dueDate: calendar.date(byAdding: .day, value: 5, to: today)!, // Upcoming
            notes: "Chapter 5-8",
            category: .study
        )
        
        let toDo5 = ToDo(
            title: "Call mom",
            isComplete: true,
            dueDate: calendar.date(byAdding: .day, value: -1, to: today)!,
            notes: "Check how she's doing",
            category: .personal
        )
        
        return [toDo1, toDo2, toDo3, toDo4, toDo5]
    }
}
