import UIKit
import SnapKit

// Screen 3: VIEW a saved task, then open the form to EDIT it.
class TaskDetailViewController: UIViewController {
    private let task: TodoItem
    private let nameLabel = UILabel()
    private let notesLabel = UILabel()
    private let dateLabel = UILabel()
    private let priorityLabel = UILabel()
    private let doneLabel = UILabel()
    private let createdLabel = UILabel()

    init(task: TodoItem) {
        self.task = task
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Storyboards are not used")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Task Details"
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Edit", style: .plain, target: self, action: #selector(editTask)
        )

        nameLabel.font = .boldSystemFont(ofSize: 25)
        let labels = [nameLabel, notesLabel, dateLabel, priorityLabel, doneLabel, createdLabel]
        labels.forEach { $0.numberOfLines = 0 }
        let stack = UIStackView(arrangedSubviews: labels)
        stack.axis = .vertical
        stack.spacing = 20
        stack.alignment = .fill
        view.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(28)
            make.leading.trailing.equalToSuperview().inset(20)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshLabels()
    }

    private func refreshLabels() {
        let priorities = ["Low", "Medium", "High"]
        nameLabel.text = task.title
        notesLabel.text = "Notes: \(task.notes.isEmpty ? "None" : task.notes)"
        dateLabel.text = "Due date: \(task.dueDate.formatted(date: .long, time: .omitted))"
        priorityLabel.text = "Priority: \(priorities[Int(task.priority)])"
        doneLabel.text = "Completed: \(task.isDone ? "Yes" : "No")"
        createdLabel.text = "Created: \(task.createdAt.formatted(date: .abbreviated, time: .shortened))"
    }

    @objc private func editTask() {
        navigationController?.pushViewController(TaskFormViewController(task: task), animated: true)
    }
}
