import UIKit
import SnapKit

// Screen 2: CREATE a new task or UPDATE an existing one.
class TaskFormViewController: UIViewController {
    private let editingTask: TodoItem?

    private let titleField = UITextField()
    private let notesView = UITextView()
    private let datePicker = UIDatePicker()
    private let priorityControl = UISegmentedControl(items: ["Low", "Medium", "High"])
    private let doneSwitch = UISwitch()

    init(task: TodoItem? = nil) {
        editingTask = task
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Storyboards are not used")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = editingTask == nil ? "Add Task" : "Edit Task"
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Save", style: .done, target: self, action: #selector(saveTapped)
        )
        setupForm()
        fillExistingValues()
    }

    private func setupForm() {
        titleField.placeholder = "Example: Read chapter 3"
        titleField.borderStyle = .roundedRect

        notesView.font = .systemFont(ofSize: 16)
        notesView.layer.borderWidth = 1
        notesView.layer.borderColor = UIColor.systemGray4.cgColor
        notesView.layer.cornerRadius = 8

        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        priorityControl.selectedSegmentIndex = 1

        let dateRow = UIStackView(arrangedSubviews: [makeLabel("Due date"), datePicker])
        dateRow.axis = .horizontal
        dateRow.distribution = .equalSpacing
        dateRow.alignment = .center

        let doneRow = UIStackView(arrangedSubviews: [makeLabel("Completed"), doneSwitch])
        doneRow.axis = .horizontal
        doneRow.distribution = .equalSpacing
        doneRow.alignment = .center

        let form = UIStackView(arrangedSubviews: [
            makeLabel("Title *"), titleField,
            makeLabel("Notes"), notesView,
            dateRow,
            makeLabel("Priority"), priorityControl,
            doneRow
        ])
        form.axis = .vertical
        form.spacing = 14

        let scrollView = UIScrollView()
        scrollView.keyboardDismissMode = .onDrag
        view.addSubview(scrollView)
        scrollView.addSubview(form)

        // SnapKit handles EVERY layout constraint in this app.
        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
        form.snp.makeConstraints { make in
            make.top.equalTo(scrollView.contentLayoutGuide).offset(24)
            make.leading.equalTo(scrollView.contentLayoutGuide).offset(20)
            make.trailing.equalTo(scrollView.contentLayoutGuide).offset(-20)
            make.bottom.equalTo(scrollView.contentLayoutGuide).offset(-24)
            make.width.equalTo(scrollView.frameLayoutGuide).offset(-40)
        }
        titleField.snp.makeConstraints { $0.height.equalTo(44) }
        notesView.snp.makeConstraints { $0.height.equalTo(110) }
    }

    private func makeLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 16, weight: .medium)
        return label
    }

    private func fillExistingValues() {
        guard let task = editingTask else { return }
        titleField.text = task.title
        notesView.text = task.notes
        datePicker.date = task.dueDate
        priorityControl.selectedSegmentIndex = Int(task.priority)
        doneSwitch.isOn = task.isDone
    }

    @objc private func saveTapped() {
        let cleanTitle = (titleField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else {
            showMessage("Validation", "Title cannot be empty.")
            return
        }

        let task = editingTask ?? TodoItem(context: DataStore.shared.context)
        task.title = cleanTitle
        task.notes = notesView.text ?? ""
        task.dueDate = datePicker.date
        task.priority = Int16(priorityControl.selectedSegmentIndex)
        task.isDone = doneSwitch.isOn
        if editingTask == nil {
            task.createdAt = Date()
        }

        do {
            try DataStore.shared.save() // Saves to disk, not just RAM.
            let message = editingTask == nil ? "Task created successfully." : "Task updated successfully."
            let alert = UIAlertController(title: "Success", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                self?.navigationController?.popViewController(animated: true)
            })
            present(alert, animated: true)
        } catch {
            DataStore.shared.context.rollback()
            showMessage("Error", error.localizedDescription)
        }
    }

    private func showMessage(_ title: String, _ message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
