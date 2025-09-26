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
                        
                        Text(isEditing ? "Modify your category details" : "Build a personalized habit category that fits your unique goals")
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
            }

            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    Circle()
                        .fill(.white.opacity(0.3))
                        .frame(width: 24, height: 24)

                    Text("Add tasks to this category")
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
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
    
    
    private var isValidCategory: Bool {
        !categoryName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func setupInitialValues() {
        if let category = existingCategory {
            categoryName = category.name
            selectedColor = category.color
            selectedIcon = category.icon
        }
    }
    
    private func saveCategory() {
        let trimmedName = categoryName.trimmingCharacters(in: .whitespacesAndNewlines)

        if isEditing, let category = existingCategory {
            habitManager.updateCustomCategory(
                category.id,
                name: trimmedName,
                color: selectedColor,
                icon: selectedIcon,
                targetCount: category.targetCount, // Keep existing target count
                habits: category.habits // Keep existing habits
            )
        } else {
            habitManager.createCustomCategory(
                name: trimmedName,
                color: selectedColor,
                icon: selectedIcon,
                targetCount: 1, // Default target count
                habits: [] // No habits initially
            )
        }

        presentationMode.wrappedValue.dismiss()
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
