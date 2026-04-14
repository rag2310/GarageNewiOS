import Foundation
import SwiftData

@MainActor
final class AppContainer {
    static let shared = AppContainer()
    
    let modelContainer: ModelContainer
    let repository: InspectionRepositoryProtocol
    
    private init() {
        let schema = Schema([InspectionEntity.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            self.modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
            self.repository = InspectionRepositoryImpl(modelContext: modelContainer.mainContext)
        } catch {
            // Development recovery: If schema changes cause a crash, reset the store
            print("SwiftData Error: \(error). Attempting to reset database...")
            
            // Try to delete the persistent store file
            if let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
                let dbUrl = url.appendingPathComponent("default.store")
                try? FileManager.default.removeItem(at: dbUrl)
            }
            
            // Try one more time
            do {
                self.modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
                self.repository = InspectionRepositoryImpl(modelContext: modelContainer.mainContext)
            } catch {
                fatalError("Critical: Could not create ModelContainer even after reset: \(error)")
            }
        }
    }
    
    var saveInspectionUseCase: SaveInspectionUseCase {
        SaveInspectionUseCase(repository: repository)
    }
    
    var getInspectionsUseCase: GetInspectionsUseCase {
        GetInspectionsUseCase(repository: repository)
    }
    
    var getInspectionDetailsUseCase: GetInspectionDetailsUseCase {
        GetInspectionDetailsUseCase(repository: repository)
    }
}
