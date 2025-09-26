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
