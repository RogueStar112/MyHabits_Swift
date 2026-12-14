
import SwiftUI
import SwiftData
import Playgrounds

// MARK: - Application Navigation

enum AppRoute {
    case onboarding
    case app
    //    case app_task_creation
    case tasks
    case tasks_create
    //    case app_task_update
    //    case app_task_deletion
    case tasks_edit
    
    case categories
    case categories_view
    
    case subtasks_create
}

// MARK: - Onboarding Data

struct OnboardingPage: Identifiable {
    let id: Int
    let title: String
    let description: String
    let imgUrl: String
}

// MARK: - Individual Onboarding Page

struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 24) {

            Circle()
                .fill(.green)
                .frame(width: 260, height: 260)
                .overlay {
                    Image(page.imgUrl)
                        .resizable()
                        .scaledToFit()
                }

            Text(page.title)
                .font(.largeTitle)
                .bold()
                .multilineTextAlignment(.center)

            Text(page.description)
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

// MARK: - Onboarding View

struct OnboardingView: View {

    let onFinish: () -> Void

    private let pages = [
        OnboardingPage(
            id: 1,
            title: "Create habits that stick",
            description: "Build small routines that make a big difference.",
            imgUrl: "HabitGain_Logo"
        ),
        OnboardingPage(
            id: 2,
            title: "Task creation & customization",
            description: "Take tasks at your own pace, at any time.",
            imgUrl: "MyHabits_Tasks2"
        ),
        OnboardingPage(
            id: 3,
            title: "Track your progress",
            description: "Notice highs and lows.",
            imgUrl: "MyHabits_Progress"
        )
    ]
    
    @Environment(\.modelContext) private var modelContext
    
    
    private func deleteAll<T: PersistentModel>(_ model: T.Type) {
        do {
            try modelContext.delete(model: model)
        } catch {
            print("Failed to delete \(model): \(error)")
        }
    }
    
    private func resetData() {

        deleteAll(SubTaskLog.self)
        deleteAll(TaskLog.self)
        deleteAll(SubTask.self)
        deleteAll(Task.self)
        deleteAll(TaskCategory.self)

        do {
            try modelContext.save()
        } catch {
            print("Failed to save reset: \(error)")
        }
    }
    
    
    @State private var selection = 0

    private func goToPage(_ index: Int) {
        withAnimation(.easeInOut) {
            selection = index
        }
    }

    var body: some View {

        VStack {

            Text("MyHabits")
                .font(.largeTitle)
                .bold()

            // Slideshow
            TabView(selection: $selection) {

                ForEach(pages.indices, id: \.self) { index in
                    OnboardingPageView(page: pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Page Indicators
            HStack(spacing: 10) {

                ForEach(pages.indices, id: \.self) { index in

                    Button {
                        goToPage(index)
                    } label: {
                        Text("\(index + 1)")
                            .font(.caption)
                            .bold()
                            .frame(width: 30, height: 30)
                            .foregroundStyle(.black)
                            .background(
                                selection == index
                                    ? .green
                                    : .gray.opacity(0.4)
                            )
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()

            // Navigation
            HStack {

                Button("Previous") {
                    goToPage(selection - 1)
                }
                .disabled(selection == 0)

                Spacer()

                if selection == pages.count - 1 {

                    Button("Start") {
//                        resetData()
                        onFinish()
                    }
                    .font(.headline)

                } else {

                    Button("Next") {
                        goToPage(selection + 1)
                    }
                    .font(.headline)
                }
            }
            .padding()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            LinearGradient(
                colors: [.green, .white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
    }
}

// MARK: - Root View

struct ContentView: View {
    
    @State private var selectedTask: Task?
    @State private var route: AppRoute = .onboarding
    @Query private var tasks: [Task]

    var body: some View {

        Group {
            
            switch route {
            
            // MARK: - Onboarding Routing
                
            case .onboarding:
                
                OnboardingView {
                    withAnimation(.easeInOut) {
                        route = .app
                    }
                }
                
            // MARK: - App Routing
                
            case .app:
                AppView(
                    onBack: {
                        // Back to onboarding
                        withAnimation(.easeInOut) {
                            route = .onboarding
                        }
                    },
                    onTasks: {
                        // Navigate to tasks
                        withAnimation(.easeInOut) {
                            route = .tasks
                        }
                    },
                    
                    onTasksCreate: {

                        withAnimation(.easeInOut) {
                            route = .tasks_create
                        }
                    },
                    onCategories: {
                        // Navigate to categories
                        withAnimation(.easeInOut) {
                            route = .categories
                        }
                    },
                    
                    onCategoriesView: {
                        withAnimation(.easeInOut) {
                            route = .categories_view
                        }
                    },
                    
                    onEdit: { task in

                        selectedTask = task
                        route = .tasks_edit

                    },
                    
                    onSubTasksCreate: {
                        
                        withAnimation(.easeInOut) {
                            route = .subtasks_create
                        }
                        
                    },
                    
                )
                
            // MARK: - Tasks Routing
                
            case .tasks:

                AppTaskView(
                    onApp: {
                        withAnimation(.easeInOut) {
                            route = .app
                        }
                    },
                    onEdit: { task in
                        withAnimation(.easeInOut) {
                            selectedTask = task
                            route = .tasks_edit
                        }
                    }
                )
                
            // MARK: - Tasks Edit Routing
                
            case .tasks_edit:

                if let selectedTask {

                    TaskEditView(
                        task: selectedTask,
                        onBack: {
                            withAnimation(.easeInOut) {
                                route = .app
                            }
                        }
                    )

                }
                
            case .tasks_create:
                
                TaskCreateView (
                    onApp: {
                        withAnimation(.easeInOut) {
                            route = .app

                        }
                    }
                    
                )
            
            // MARK: - Categories Routing
                
            case .categories:
                
                CategoryView (
                    onApp: {
                        // Navigate back to app
                        withAnimation(.easeInOut) {
                            route = .app
                        }
                    }
                )
                
            case .categories_view:
                CategoryListView (
                    
                    onApp: {
                        withAnimation(.easeInOut) {
                            route = .app
                        }
                    }
                    
                )
                
                
            case .subtasks_create:

                SubTaskView(
                    tasks: tasks,
                    onApp: {
                        withAnimation(.easeInOut) {
                            route = .app
                        }
                    },
                    onSubTasksCreate: {
                        withAnimation(.easeInOut) {
                            route = .app
                        }
                    }
                )
                
            }
                
                
            }
        }
            
        }





// MARK: - Preview

#Preview {
    ContentView()
    
}

#Playground {
}
