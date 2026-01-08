import Foundation

enum Priority: Int, CaseIterable {
    case low = 1
    case medium
    case high
}

enum Status: String, CaseIterable {
    case todo
    case inProgress
    case done
}

struct Task {
    let id: UUID
    var title: String
    var description: String
    var priority: Priority
    var status: Status
}

protocol TaskManaging {
    func addTask(title: String, description: String, priority: Priority)
    func updateTask(id: UUID, title: String?, description: String?, priority: Priority?, status: Status?)
    func deleteTask(id: UUID)
    func listTasks(filter: ((Task) -> Bool)?)
}

class TaskManager: TaskManaging {
    private var tasks: [Task] = []
    
    func addTask(title: String, description: String, priority: Priority) {
        guard !title.isEmpty else { return }
        let task = Task(id: UUID(), title: title, description: description, priority: priority, status: .todo)
        tasks.append(task)
    }
    
    func updateTask(id: UUID, title: String?, description: String?, priority: Priority?, status: Status?) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        if let title = title { tasks[index].title = title }
        if let description = description { tasks[index].description = description }
        if let priority = priority { tasks[index].priority = priority }
        if let status = status { tasks[index].status = status }
    }
    
    func deleteTask(id: UUID) {
        tasks.removeAll { $0.id == id }
    }
    
    func listTasks(filter: ((Task) -> Bool)? = nil) {
        let result = filter != nil ? tasks.filter(filter!) : tasks
        for task in result {
            print("\(task.id.uuidString) | \(task.title) | \(task.priority) | \(task.status.rawValue)")
        }
    }
    
    func getAllTasks() -> [Task] {
        tasks
    }
}

func readLineTrimmed() -> String {
    readLine()?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
}

let manager = TaskManager()
var isRunning = true

while isRunning {
    print("""
    1. Add Task
    2. Update Task
    3. Delete Task
    4. List Tasks
    5. Filter by Priority
    6. Filter by Status
    0. Exit
    """)
    
    let choice = readLineTrimmed()
    
    switch choice {
    case "1":
        print("Title:")
        let title = readLineTrimmed()
        print("Description:")
        let description = readLineTrimmed()
        print("Priority (1-Low, 2-Medium, 3-High):")
        if let value = Int(readLineTrimmed()), let priority = Priority(rawValue: value) {
            manager.addTask(title: title, description: description, priority: priority)
        }
    case "2":
        manager.listTasks(filter: nil)
        print("Enter Task ID:")
        let idString = readLineTrimmed()
        guard let id = UUID(uuidString: idString) else { break }
        print("New Title (leave empty to skip):")
        let title = readLineTrimmed()
        print("New Description (leave empty to skip):")
        let description = readLineTrimmed()
        print("New Priority (1-3 or empty):")
        let priorityInput = readLineTrimmed()
        print("New Status (todo, inProgress, done or empty):")
        let statusInput = readLineTrimmed()
        
        let priority = Int(priorityInput).flatMap { Priority(rawValue: $0) }
        let status = Status(rawValue: statusInput)
        
        manager.updateTask(
            id: id,
            title: title.isEmpty ? nil : title,
            description: description.isEmpty ? nil : description,
            priority: priority,
            status: status
        )
    case "3":
        manager.listTasks(filter: nil)
        print("Enter Task ID:")
        let idString = readLineTrimmed()
        if let id = UUID(uuidString: idString) {
            manager.deleteTask(id: id)
        }
    case "4":
        manager.listTasks(filter: nil)
    case "5":
        print("Priority (1-Low, 2-Medium, 3-High):")
        if let value = Int(readLineTrimmed()), let priority = Priority(rawValue: value) {
            manager.listTasks { $0.priority == priority }
        }
    case "6":
        print("Status (todo, inProgress, done):")
        let statusInput = readLineTrimmed()
        if let status = Status(rawValue: statusInput) {
            manager.listTasks { $0.status == status }
        }
    case "0":
        isRunning = false
    default:
        break
    }
}
