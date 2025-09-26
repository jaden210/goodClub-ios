//
//  CustomTaskCreationView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-27.
//

import SwiftUI

struct CustomTaskCreationView: View {
    @EnvironmentObject var habitManager: HabitManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var taskName: String = ""
    @State private var taskDescription: String = ""
    @FocusState private var nameFieldFocused: Bool
    @FocusState private var descriptionFieldFocused: Bool
    
    let category: HabitCategory
    let existingTask: Habit?
    let isEditing: Bool
    
    init(category: HabitCategory, existingTask: Habit? = nil) {
        self.category = category
        self.existingTask = existingTask
        self.isEditing = existingTask != nil
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text(isEditing ? "Edit Task" : "Add Custom Task")
                            .font(.largeTitle)
                            .fontWeight(.bold)
        
                        Text("to \(category.name)")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundStyle(category.color)
                        
                        Text(isEditing ? "Modify your task details" : "Create a personalized task that helps you achieve your goals in this category")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)
                    
                    // Task Preview Card
                    taskPreviewCard
                    
                    // Task Form
                    VStack(spacing: 20) {
                        taskNameSection
                        taskDescriptionSection
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 100)
                }
            }
            .background(DynamicBackgroundView())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Save" : "Add") {
                        saveTask()
                    }
                    .disabled(!isValidTask)
                }
            }
        }
        .onAppear {
            setupInitialValues()
        }
    }
    
    private var taskPreviewCard: some View {
        HStack(spacing: 16) {
            // Checkbox preview
            Circle()
                .fill(category.color.opacity(0.3))
                .frame(width: 32, height: 32)
                .overlay(
                    Circle()
                        .stroke(category.color, lineWidth: 2)
                )
            
            // Task content
            VStack(alignment: .leading, spacing: 4) {
                Text(taskName.isEmpty ? "Task Name" : taskName)
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                if !taskDescription.isEmpty {
                    Text(taskDescription)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                }
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(category.color.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal)
    }
    
    private var taskNameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Task Name")
                .font(.headline)
                .foregroundStyle(.primary)
            
            TextField("Enter task name", text: $taskName)
                .font(.body)
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .focused($nameFieldFocused)
                .onSubmit {
                    descriptionFieldFocused = true
                }
            
            Text("What specific action do you want to track?")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
    
    private var taskDescriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Description (Optional)")
                .font(.headline)
                .foregroundStyle(.primary)
            
            TextField("Enter task description", text: $taskDescription, axis: .vertical)
                .font(.body)
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .focused($descriptionFieldFocused)
                .lineLimit(3...6)
            
            Text("Add context or motivation for this task")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
    
    private var isValidTask: Bool {
        !taskName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func setupInitialValues() {
        if let task = existingTask {
            taskName = task.name
            taskDescription = task.description
        } else {
            // Focus on name field for new tasks
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                nameFieldFocused = true
            }
        }
    }
    
    private func saveTask() {
        let trimmedName = taskName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = taskDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if isEditing, let task = existingTask {
            habitManager.updateCustomTask(
                category.id,
                taskId: task.id,
                newName: trimmedName,
                newDescription: trimmedDescription
            )
        } else {
            habitManager.addCustomTaskToCategory(
                category.id,
                taskName: trimmedName,
                taskDescription: trimmedDescription
            )
        }
        
        presentationMode.wrappedValue.dismiss()
    }
}

struct TaskManagementView: View {
    @EnvironmentObject var habitManager: HabitManager
    @State private var showingTaskCreation = false
    @State private var taskToEdit: Habit?
    @State private var showingDeleteAlert = false
    @State private var taskToDelete: Habit?
    
    let category: HabitCategory
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Manage Tasks")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("for \(category.name)")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundStyle(category.color)
                        
                        Text("Add, edit, or remove tasks from this category")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)
                    
                    // Add Task Button
                    Button(action: { showingTaskCreation = true }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 20, weight: .medium))
                            
                            Text("Add New Task")
                                .font(.headline)
                                .fontWeight(.medium)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(category.color)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)
                    
                    // Existing Tasks
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Current Tasks")
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .padding(.horizontal)
                        
                        if category.habits.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "list.bullet")
                                    .font(.system(size: 32, weight: .light))
                                    .foregroundStyle(.secondary)
                                
                                Text("No tasks yet")
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                                
                                Text("Add your first task to get started")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .padding(.horizontal)
                        } else {
                            VStack(spacing: 8) {
                                ForEach(category.habits) { task in
                                    TaskManagementRow(
                                        task: task,
                                        category: category,
                                        onEdit: { taskToEdit = task },
                                        onDelete: {
                                            taskToDelete = task
                                            showingDeleteAlert = true
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    Spacer(minLength: 100)
                }
            }
            .background(DynamicBackgroundView())
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingTaskCreation) {
                CustomTaskCreationView(category: category)
            }
            .sheet(item: $taskToEdit) { task in
                CustomTaskCreationView(category: category, existingTask: task)
            }
            .alert("Delete Task", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    if let task = taskToDelete {
                        habitManager.deleteCustomTask(category.id, taskId: task.id)
                    }
                }
            } message: {
                if let task = taskToDelete {
                    Text("Are you sure you want to delete '\(task.name)'? This will also remove all completion history for this task.")
                }
            }
        }
    }
}

struct TaskManagementRow: View {
    let task: Habit
    let category: HabitCategory
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Task indicator
            Circle()
                .fill(category.color.opacity(0.3))
                .frame(width: 32, height: 32)
                .overlay(
                    Circle()
                        .stroke(category.color, lineWidth: 2)
                )
            
            // Task content
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(task.name)
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    
                    if task.isCustom {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(category.color)
                    }
                }
                
                if !task.description.isEmpty {
                    Text(task.description)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                }
            }
            
            Spacer()
            
            // Action buttons
            HStack(spacing: 8) {
                if task.isCustom {
                    Button(action: onEdit) {
                        Image(systemName: "pencil")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(category.color)
                            .frame(width: 32, height: 32)
                            .background(
                                Circle()
                                    .fill(category.color.opacity(0.1))
                            )
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.red)
                            .frame(width: 32, height: 32)
                            .background(
                                Circle()
                                    .fill(.red.opacity(0.1))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct CustomTaskCreationView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleCategory = HabitCategory(
            name: "Health",
            color: .healthGreen,
            icon: "apple.logo",
            targetCount: 4,
            habits: []
        )
        
        CustomTaskCreationView(category: sampleCategory)
            .environmentObject(HabitManager())
    }
}
