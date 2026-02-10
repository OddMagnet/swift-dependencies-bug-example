import ComposableArchitecture
import SwiftUI
import SQLiteData

@main
struct exampleApp: App {
    let store: StoreOf<ContentFeature>

    init() {
        prepareDependencies {
            try! $0.bootstrapDatabase()
        }

        store = Store(initialState: ContentFeature.State()) {
            ContentFeature()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
    }
}

@Table struct Tag: Identifiable {
    let id: UUID
    var name = ""
}

extension DependencyValues {
    mutating func bootstrapDatabase() throws {
        let configuration = Configuration()
        let database = try SQLiteData.defaultDatabase(configuration: configuration)

        var migrator = DatabaseMigrator()

        migrator.registerMigration("Create 'tags' table") { db in
            try #sql("""
                CREATE TABLE "tags" (
                    "id" TEXT PRIMARY KEY NOT NULL ON CONFLICT REPLACE DEFAULT (uuid()),
                    "name" TEXT NOT NULL DEFAULT '' COLLATE NOCASE
                ) STRICT
                """)
            .execute(db)
        }

        try migrator.migrate(database)

        #if DEBUG
        try database.write { db in
            try Tag.delete().execute(db)
            try db.seed {
                Tag(id: UUID(1), name: "One")
                Tag(id: UUID(2), name: "Two")
                Tag(id: UUID(3), name: "Three")
            }
        }
        #endif

        defaultDatabase = database
    }
}
