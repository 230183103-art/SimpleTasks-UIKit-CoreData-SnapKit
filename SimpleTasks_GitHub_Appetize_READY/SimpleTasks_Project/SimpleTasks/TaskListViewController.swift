import UIKit
import SnapKit

// Screen 1: READ existing tasks, navigate, or DELETE a task.
class TaskListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let tableView = UITableView()
    private var tasks: [TodoItem] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "My Tasks"
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTask)
        )

        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 65
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadTasks()
    }

    private func loadTasks() {
        do {
            tasks = try DataStore.shared.fetchTasks()
            tableView.reloadData()
            let label = UILabel()
            label.text = "No tasks yet. Tap + to add one."
            label.textColor = .secondaryLabel
            label.textAlignment = .center
            tableView.backgroundView = tasks.isEmpty ? label : nil
        } catch {
            showMessage("Error", error.localizedDescription)
        }
    }

    @objc private func addTask() {
        navigationController?.pushViewController(TaskFormViewController(), animated: true)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tasks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TaskCell")
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: "TaskCell")
        let task = tasks[indexPath.row]
        cell.textLabel?.text = (task.isDone ? "✓  " : "") + task.title
        let priorities = ["Low", "Medium", "High"]
        let priority = priorities[Int(task.priority)]
        cell.detailTextLabel?.text = "\(priority)  •  Due: \(task.dueDate.formatted(date: .abbreviated, time: .omitted))"
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let detail = TaskDetailViewController(task: tasks[indexPath.row])
        navigationController?.pushViewController(detail, animated: true)
    }

    // Swipe left on a row to DELETE.
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        let task = tasks[indexPath.row]
        let alert = UIAlertController(title: "Delete task?", message: task.title, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            DataStore.shared.context.delete(task)
            do {
                try DataStore.shared.save()
                self?.loadTasks()
                self?.showMessage("Deleted", "Task deleted successfully.")
            } catch {
                DataStore.shared.context.rollback()
                self?.showMessage("Error", error.localizedDescription)
            }
        })
        present(alert, animated: true)
    }

    private func showMessage(_ title: String, _ message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
