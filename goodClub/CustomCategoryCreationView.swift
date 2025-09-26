//
//  CustomCategoryCreationView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-27.
//

import SwiftUI

struct CustomCategoryCreationView: View {
    @EnvironmentObject var habitManager: HabitManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var categoryName: String = ""
    @State private var selectedColor: Color = .healthGreen
    @State private var selectedIcon: String = "star.fill"
    @State private var targetCount: Int = 1
    @State private var customTasks: [CustomTaskInput] = []
    @State private var showingIconPicker = false
    @State private var showingColorPicker = false
    
    let existingCategory: HabitCategory?
    let isEditing: Bool
    
    init(existingCategory: HabitCategory? = nil) {
        self.existingCategory = existingCategory
        self.isEditing = existingCategory != nil
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text(isEditing ? "Edit Category" : "Create Custom Category")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text(isEditing ? "Modify your category details and tasks" : "Build a personalized habit category that fits your unique goals")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)
                    
                    // Category Preview Card
                    categoryPreviewCard
                    
                    // Category Settings
                    VStack(spacing: 20) {
                        categoryNameSection
                        colorAndIconSection
                        targetCountSection
                        customTasksSection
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
                    Button(isEditing ? "Save" : "Create") {
                        saveCategory()
                    }
                    .disabled(!isValidCategory)
                }
            }
            .sheet(isPresented: $showingIconPicker) {
                IconPickerView(selectedIcon: $selectedIcon)
            }
            .sheet(isPresented: $showingColorPicker) {
                ColorPickerView(selectedColor: $selectedColor)
            }
        }
        .onAppear {
            setupInitialValues()
        }
    }
    
    private var categoryPreviewCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(categoryName.isEmpty ? "Category Name" : categoryName)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
                
                if !customTasks.filter({ $0.isSelected }).isEmpty {
                    Text("\(customTasks.filter({ $0.isSelected }).count)/\(targetCount)")
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))
                        .monospacedDigit()
                }
            }
            
            VStack(spacing: 12) {
                ForEach(Array(customTasks.filter { $0.isSelected }.prefix(3).enumerated()), id: \.element.id) { _, task in
                    HStack(spacing: 16) {
                        Circle()
                            .fill(.white.opacity(0.3))
                            .frame(width: 24, height: 24)
                        
                        Text(task.name)
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                
                if customTasks.filter({ $0.isSelected }).count > 3 {
                    Text("+ \(customTasks.filter({ $0.isSelected }).count - 3) more tasks")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 40)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [selectedColor, selectedColor.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.white.opacity(0.1))
                )
                .shadow(color: selectedColor.opacity(0.3), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal)
    }
    
    private var categoryNameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Category Name")
                .font(.headline)
                .foregroundStyle(.primary)
            
            TextField("Enter category name", text: $categoryName)
                .font(.body)
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    private var colorAndIconSection: some View {
        HStack(spacing: 16) {
            // Icon Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("Icon")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Button(action: { showingIconPicker = true }) {
                    HStack {
                        Image(systemName: selectedIcon)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(selectedColor)
                            .frame(width: 30, height: 30)
                        
                        Text("Choose Icon")
                            .font(.body)
                            .foregroundStyle(.primary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            
            // Color Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("Color")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Button(action: { showingColorPicker = true }) {
                    HStack {
                        Circle()
                            .fill(selectedColor)
                            .frame(width: 30, height: 30)
                        
                        Text("Choose Color")
                            .font(.body)
                            .foregroundStyle(.primary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private var targetCountSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Daily Target")
                .font(.headline)
                .foregroundStyle(.primary)
            
            HStack {
                Text("Complete")
                    .font(.body)
                    .foregroundStyle(.secondary)
                
                Picker("", selection: $targetCount) {
                    ForEach(1...max(1, customTasks.filter({ $0.isSelected }).count), id: \.self) { count in
                        Text("\(count)").tag(count)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 80)
                
                Text("of \(customTasks.filter({ $0.isSelected }).count) tasks per day")
                    .font(.body)
                    .foregroundStyle(.secondary)
                
                Spacer()
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    private var customTasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Tasks")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                Button(action: addNewTask) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 16, weight: .medium))
                        Text("Add Task")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .foregroundStyle(selectedColor)
                }
            }
            
            if customTasks.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "list.bullet")
                        .font(.system(size: 32, weight: .light))
                        .foregroundStyle(.secondary)
                    
                    Text("No tasks yet")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    
                    Text("Add custom tasks that fit your specific goals")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                VStack(spacing: 8) {
                    ForEach($customTasks) { $task in
                        CustomTaskRow(task: $task, color: selectedColor, onDelete: {
                            deleteTask(task)
                        })
                    }
                }
            }
        }
    }
    
    private var isValidCategory: Bool {
        !categoryName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !customTasks.filter({ $0.isSelected }).isEmpty
    }
    
    private func setupInitialValues() {
        if let category = existingCategory {
            categoryName = category.name
            selectedColor = category.color
            selectedIcon = category.icon
            targetCount = category.targetCount
            customTasks = category.habits.map { habit in
                CustomTaskInput(
                    name: habit.name,
                    description: habit.description,
                    isSelected: true
                )
            }
        }
    }
    
    private func addNewTask() {
        let newTask = CustomTaskInput(
            name: "",
            description: "",
            isSelected: true
        )
        customTasks.append(newTask)
    }
    
    private func deleteTask(_ task: CustomTaskInput) {
        customTasks.removeAll { $0.id == task.id }
        // Adjust target count if needed
        let selectedTasksCount = customTasks.filter({ $0.isSelected }).count
        if targetCount > selectedTasksCount && selectedTasksCount > 0 {
            targetCount = selectedTasksCount
        }
    }
    
    private func saveCategory() {
        let trimmedName = categoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        let selectedTasks = customTasks.filter { $0.isSelected && !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        
        let habits = selectedTasks.map { task in
            Habit(
                name: task.name.trimmingCharacters(in: .whitespacesAndNewlines),
                description: task.description.trimmingCharacters(in: .whitespacesAndNewlines),
                isCustom: true
            )
        }
        
        if isEditing, let category = existingCategory {
            habitManager.updateCustomCategory(
                category.id,
                name: trimmedName,
                color: selectedColor,
                icon: selectedIcon,
                targetCount: min(targetCount, habits.count),
                habits: habits
            )
        } else {
            habitManager.createCustomCategory(
                name: trimmedName,
                color: selectedColor,
                icon: selectedIcon,
                targetCount: min(targetCount, habits.count),
                habits: habits
            )
        }
        
        presentationMode.wrappedValue.dismiss()
    }
}

struct CustomTaskInput: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var description: String
    var isSelected: Bool
    
    static func == (lhs: CustomTaskInput, rhs: CustomTaskInput) -> Bool {
        lhs.id == rhs.id
    }
}

struct CustomTaskRow: View {
    @Binding var task: CustomTaskInput
    let color: Color
    let onDelete: () -> Void
    
    @State private var isEditing = false
    @FocusState private var nameFieldFocused: Bool
    @FocusState private var descriptionFieldFocused: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Toggle("", isOn: $task.isSelected)
                .labelsHidden()
                .tint(color)
                .padding(.top, 8)
            
            VStack(alignment: .leading, spacing: 8) {
                if isEditing || task.name.isEmpty {
                    TextField("Task name", text: $task.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .focused($nameFieldFocused)
                        .onSubmit {
                            if task.description.isEmpty {
                                descriptionFieldFocused = true
                            } else {
                                isEditing = false
                            }
                        }
                } else {
                    Text(task.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .onTapGesture {
                            isEditing = true
                            nameFieldFocused = true
                        }
                }
                
                if isEditing || task.description.isEmpty {
                    TextField("Description (optional)", text: $task.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .focused($descriptionFieldFocused)
                        .onSubmit {
                            isEditing = false
                        }
                } else if !task.description.isEmpty {
                    Text(task.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .onTapGesture {
                            isEditing = true
                            descriptionFieldFocused = true
                        }
                }
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .onAppear {
            if task.name.isEmpty {
                isEditing = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    nameFieldFocused = true
                }
            }
        }
    }
}

struct IconPickerView: View {
    @Binding var selectedIcon: String
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var habitManager: HabitManager
    
    private let columns = [
        GridItem(.adaptive(minimum: 60))
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(habitManager.getAvailableIcons(), id: \.self) { icon in
                        Button(action: {
                            selectedIcon = icon
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            VStack(spacing: 8) {
                                Image(systemName: icon)
                                    .font(.system(size: 24, weight: .medium))
                                    .foregroundStyle(selectedIcon == icon ? .white : .primary)
                                    .frame(width: 50, height: 50)
                                    .background(
                                        Circle()
                                            .fill(selectedIcon == icon ? Color.accentColor : Color(.secondarySystemGroupedBackground))
                                    )
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .navigationTitle("Choose Icon")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

struct ColorPickerView: View {
    @Binding var selectedColor: Color
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var habitManager: HabitManager
    
    private let columns = [
        GridItem(.adaptive(minimum: 60))
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(Array(habitManager.getAvailableColors().enumerated()), id: \.offset) { index, color in
                        Button(action: {
                            selectedColor = color
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Circle()
                                .fill(color)
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Circle()
                                        .stroke(.white, lineWidth: selectedColor.description == color.description ? 4 : 0)
                                )
                                .shadow(color: color.opacity(0.3), radius: selectedColor.description == color.description ? 8 : 2)
                                .scaleEffect(selectedColor.description == color.description ? 1.1 : 1.0)
                                .animation(.spring(response: 0.3), value: selectedColor.description == color.description)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .navigationTitle("Choose Color")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

struct CustomCategoryCreationView_Previews: PreviewProvider {
    static var previews: some View {
        CustomCategoryCreationView()
            .environmentObject(HabitManager())
    }
}
