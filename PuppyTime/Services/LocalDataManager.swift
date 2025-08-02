import Foundation
import SQLite3

/// Local data manager for offline-first architecture using SQLite
actor LocalDataManager {
    static let shared = LocalDataManager()
    
    private var db: OpaquePointer?
    private let dbPath: String
    
    private init() {
        // Get document directory path
        let fileManager = FileManager.default
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        dbPath = documentsPath.appendingPathComponent("PuppyTime.sqlite").path
        
        Task {
            await createDatabase()
        }
    }
    
    deinit {
        closeDatabase()
    }
    
    // MARK: - Database Setup
    
    private func createDatabase() {
        if sqlite3_open(dbPath, &db) == SQLITE_OK {
            createTables()
        } else {
            print("Unable to open database at \(dbPath)")
        }
    }
    
    private func createTables() {
        createUserProfileTable()
        createScreenTimeDataTable()
        createMissionsTable()
        createRewardItemsTable()
    }
    
    private func createUserProfileTable() {
        let createTableSQL = """
            CREATE TABLE IF NOT EXISTS UserProfile (
                id TEXT PRIMARY KEY,
                username TEXT NOT NULL,
                email TEXT,
                avatarURL TEXT,
                createdAt REAL NOT NULL,
                lastActiveDate REAL NOT NULL,
                profileData TEXT NOT NULL,
                updatedAt REAL NOT NULL
            );
        """
        
        if sqlite3_exec(db, createTableSQL, nil, nil, nil) != SQLITE_OK {
            print("Error creating UserProfile table")
        }
    }
    
    private func createScreenTimeDataTable() {
        let createTableSQL = """
            CREATE TABLE IF NOT EXISTS ScreenTimeData (
                id TEXT PRIMARY KEY,
                date REAL NOT NULL,
                totalScreenTime REAL NOT NULL,
                pickupCount INTEGER NOT NULL,
                dataJSON TEXT NOT NULL,
                createdAt REAL NOT NULL
            );
            
            CREATE INDEX IF NOT EXISTS idx_screentime_date ON ScreenTimeData(date);
        """
        
        if sqlite3_exec(db, createTableSQL, nil, nil, nil) != SQLITE_OK {
            print("Error creating ScreenTimeData table")
        }
    }
    
    private func createMissionsTable() {
        let createTableSQL = """
            CREATE TABLE IF NOT EXISTS Missions (
                id TEXT PRIMARY KEY,
                title TEXT NOT NULL,
                type TEXT NOT NULL,
                isCompleted INTEGER NOT NULL DEFAULT 0,
                missionData TEXT NOT NULL,
                createdAt REAL NOT NULL
            );
        """
        
        if sqlite3_exec(db, createTableSQL, nil, nil, nil) != SQLITE_OK {
            print("Error creating Missions table")
        }
    }
    
    private func createRewardItemsTable() {
        let createTableSQL = """
            CREATE TABLE IF NOT EXISTS RewardItems (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                category TEXT NOT NULL,
                cost INTEGER NOT NULL,
                isPurchased INTEGER NOT NULL DEFAULT 0,
                itemData TEXT NOT NULL,
                createdAt REAL NOT NULL
            );
        """
        
        if sqlite3_exec(db, createTableSQL, nil, nil, nil) != SQLITE_OK {
            print("Error creating RewardItems table")
        }
    }
    
    private func closeDatabase() {
        if db != nil {
            sqlite3_close(db)
            db = nil
        }
    }
    
    // MARK: - User Profile
    
    func saveUserProfile(_ profile: UserProfile) {
        let insertSQL = """
            INSERT OR REPLACE INTO UserProfile 
            (id, username, email, avatarURL, createdAt, lastActiveDate, profileData, updatedAt)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?);
        """
        
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, insertSQL, -1, &statement, nil) == SQLITE_OK {
            let encoder = JSONEncoder()
            
            do {
                let profileData = try encoder.encode(profile)
                let profileJSON = String(data: profileData, encoding: .utf8) ?? ""
                
                sqlite3_bind_text(statement, 1, profile.id.uuidString, -1, nil)
                sqlite3_bind_text(statement, 2, profile.username, -1, nil)
                sqlite3_bind_text(statement, 3, profile.email ?? "", -1, nil)
                sqlite3_bind_text(statement, 4, profile.avatarURL ?? "", -1, nil)
                sqlite3_bind_double(statement, 5, profile.createdAt.timeIntervalSince1970)
                sqlite3_bind_double(statement, 6, profile.lastActiveDate.timeIntervalSince1970)
                sqlite3_bind_text(statement, 7, profileJSON, -1, nil)
                sqlite3_bind_double(statement, 8, Date().timeIntervalSince1970)
                
                if sqlite3_step(statement) == SQLITE_DONE {
                    print("User profile saved successfully")
                } else {
                    print("Error saving user profile")
                }
            } catch {
                print("Error encoding user profile: \(error)")
            }
        }
        
        sqlite3_finalize(statement)
    }
    
    func loadUserProfile() -> UserProfile? {
        let querySQL = "SELECT profileData FROM UserProfile ORDER BY updatedAt DESC LIMIT 1;"
        
        var statement: OpaquePointer?
        var profile: UserProfile?
        
        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
            if sqlite3_step(statement) == SQLITE_ROW {
                if let profileJSON = sqlite3_column_text(statement, 0) {
                    let jsonString = String(cString: profileJSON)
                    
                    if let data = jsonString.data(using: .utf8) {
                        let decoder = JSONDecoder()
                        do {
                            profile = try decoder.decode(UserProfile.self, from: data)
                        } catch {
                            print("Error decoding user profile: \(error)")
                        }
                    }
                }
            }
        }
        
        sqlite3_finalize(statement)
        return profile
    }
    
    // MARK: - Screen Time Data
    
    func saveScreenTimeData(_ data: ScreenTimeData) {
        let insertSQL = """
            INSERT OR REPLACE INTO ScreenTimeData 
            (id, date, totalScreenTime, pickupCount, dataJSON, createdAt)
            VALUES (?, ?, ?, ?, ?, ?);
        """
        
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, insertSQL, -1, &statement, nil) == SQLITE_OK {
            let encoder = JSONEncoder()
            
            do {
                let dataJSON = try encoder.encode(data)
                let jsonString = String(data: dataJSON, encoding: .utf8) ?? ""
                
                sqlite3_bind_text(statement, 1, data.id.uuidString, -1, nil)
                sqlite3_bind_double(statement, 2, data.date.timeIntervalSince1970)
                sqlite3_bind_double(statement, 3, data.totalScreenTime)
                sqlite3_bind_int(statement, 4, Int32(data.pickupCount))
                sqlite3_bind_text(statement, 5, jsonString, -1, nil)
                sqlite3_bind_double(statement, 6, Date().timeIntervalSince1970)
                
                if sqlite3_step(statement) == SQLITE_DONE {
                    print("Screen time data saved successfully")
                } else {
                    print("Error saving screen time data")
                }
            } catch {
                print("Error encoding screen time data: \(error)")
            }
        }
        
        sqlite3_finalize(statement)
    }
    
    func loadScreenTimeHistory(days: Int) -> [Date: ScreenTimeData] {
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let querySQL = "SELECT dataJSON FROM ScreenTimeData WHERE date >= ? ORDER BY date DESC;"
        
        var statement: OpaquePointer?
        var history: [Date: ScreenTimeData] = [:]
        
        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_double(statement, 1, startDate.timeIntervalSince1970)
            
            while sqlite3_step(statement) == SQLITE_ROW {
                if let dataJSON = sqlite3_column_text(statement, 0) {
                    let jsonString = String(cString: dataJSON)
                    
                    if let jsonData = jsonString.data(using: .utf8) {
                        let decoder = JSONDecoder()
                        do {
                            let screenTimeData = try decoder.decode(ScreenTimeData.self, from: jsonData)
                            let dateKey = Calendar.current.startOfDay(for: screenTimeData.date)
                            history[dateKey] = screenTimeData
                        } catch {
                            print("Error decoding screen time data: \(error)")
                        }
                    }
                }
            }
        }
        
        sqlite3_finalize(statement)
        return history
    }
    
    func getScreenTimeDataForDate(_ date: Date) -> ScreenTimeData? {
        let startOfDay = Calendar.current.startOfDay(for: date)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay) ?? date
        
        let querySQL = "SELECT dataJSON FROM ScreenTimeData WHERE date >= ? AND date < ? LIMIT 1;"
        
        var statement: OpaquePointer?
        var data: ScreenTimeData?
        
        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_double(statement, 1, startOfDay.timeIntervalSince1970)
            sqlite3_bind_double(statement, 2, endOfDay.timeIntervalSince1970)
            
            if sqlite3_step(statement) == SQLITE_ROW {
                if let dataJSON = sqlite3_column_text(statement, 0) {
                    let jsonString = String(cString: dataJSON)
                    
                    if let jsonData = jsonString.data(using: .utf8) {
                        let decoder = JSONDecoder()
                        do {
                            data = try decoder.decode(ScreenTimeData.self, from: jsonData)
                        } catch {
                            print("Error decoding screen time data: \(error)")
                        }
                    }
                }
            }
        }
        
        sqlite3_finalize(statement)
        return data
    }
    
    // MARK: - Missions
    
    func saveMissions(_ missions: [Mission]) {
        let insertSQL = """
            INSERT OR REPLACE INTO Missions 
            (id, title, type, isCompleted, missionData, createdAt)
            VALUES (?, ?, ?, ?, ?, ?);
        """
        
        var statement: OpaquePointer?
        let encoder = JSONEncoder()
        
        for mission in missions {
            if sqlite3_prepare_v2(db, insertSQL, -1, &statement, nil) == SQLITE_OK {
                do {
                    let missionData = try encoder.encode(mission)
                    let jsonString = String(data: missionData, encoding: .utf8) ?? ""
                    
                    sqlite3_bind_text(statement, 1, mission.id.uuidString, -1, nil)
                    sqlite3_bind_text(statement, 2, mission.title, -1, nil)
                    sqlite3_bind_text(statement, 3, mission.type.rawValue, -1, nil)
                    sqlite3_bind_int(statement, 4, mission.isCompleted ? 1 : 0)
                    sqlite3_bind_text(statement, 5, jsonString, -1, nil)
                    sqlite3_bind_double(statement, 6, Date().timeIntervalSince1970)
                    
                    if sqlite3_step(statement) != SQLITE_DONE {
                        print("Error saving mission: \(mission.title)")
                    }
                } catch {
                    print("Error encoding mission: \(error)")
                }
                
                sqlite3_finalize(statement)
            }
        }
    }
    
    func loadMissions() -> [Mission] {
        let querySQL = "SELECT missionData FROM Missions ORDER BY createdAt DESC;"
        
        var statement: OpaquePointer?
        var missions: [Mission] = []
        
        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
            while sqlite3_step(statement) == SQLITE_ROW {
                if let missionJSON = sqlite3_column_text(statement, 0) {
                    let jsonString = String(cString: missionJSON)
                    
                    if let jsonData = jsonString.data(using: .utf8) {
                        let decoder = JSONDecoder()
                        do {
                            let mission = try decoder.decode(Mission.self, from: jsonData)
                            missions.append(mission)
                        } catch {
                            print("Error decoding mission: \(error)")
                        }
                    }
                }
            }
        }
        
        sqlite3_finalize(statement)
        return missions
    }
    
    // MARK: - Reward Items
    
    func saveRewardItems(_ items: [RewardItem]) {
        let insertSQL = """
            INSERT OR REPLACE INTO RewardItems 
            (id, name, category, cost, isPurchased, itemData, createdAt)
            VALUES (?, ?, ?, ?, ?, ?, ?);
        """
        
        var statement: OpaquePointer?
        let encoder = JSONEncoder()
        
        for item in items {
            if sqlite3_prepare_v2(db, insertSQL, -1, &statement, nil) == SQLITE_OK {
                do {
                    let itemData = try encoder.encode(item)
                    let jsonString = String(data: itemData, encoding: .utf8) ?? ""
                    
                    sqlite3_bind_text(statement, 1, item.id.uuidString, -1, nil)
                    sqlite3_bind_text(statement, 2, item.name, -1, nil)
                    sqlite3_bind_text(statement, 3, item.category.rawValue, -1, nil)
                    sqlite3_bind_int(statement, 4, Int32(item.cost))
                    sqlite3_bind_int(statement, 5, item.isPurchased ? 1 : 0)
                    sqlite3_bind_text(statement, 6, jsonString, -1, nil)
                    sqlite3_bind_double(statement, 7, Date().timeIntervalSince1970)
                    
                    if sqlite3_step(statement) != SQLITE_DONE {
                        print("Error saving reward item: \(item.name)")
                    }
                } catch {
                    print("Error encoding reward item: \(error)")
                }
                
                sqlite3_finalize(statement)
            }
        }
    }
    
    func loadRewardItems() -> [RewardItem] {
        let querySQL = "SELECT itemData FROM RewardItems ORDER BY createdAt DESC;"
        
        var statement: OpaquePointer?
        var items: [RewardItem] = []
        
        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
            while sqlite3_step(statement) == SQLITE_ROW {
                if let itemJSON = sqlite3_column_text(statement, 0) {
                    let jsonString = String(cString: itemJSON)
                    
                    if let jsonData = jsonString.data(using: .utf8) {
                        let decoder = JSONDecoder()
                        do {
                            let item = try decoder.decode(RewardItem.self, from: jsonData)
                            items.append(item)
                        } catch {
                            print("Error decoding reward item: \(error)")
                        }
                    }
                }
            }
        }
        
        sqlite3_finalize(statement)
        return items
    }
    
    // MARK: - Data Management
    
    func clearAllData() {
        let tables = ["UserProfile", "ScreenTimeData", "Missions", "RewardItems"]
        
        for table in tables {
            let deleteSQL = "DELETE FROM \(table);"
            if sqlite3_exec(db, deleteSQL, nil, nil, nil) != SQLITE_OK {
                print("Error clearing table: \(table)")
            }
        }
    }
    
    func getDatabaseSize() -> Int64 {
        let fileManager = FileManager.default
        
        do {
            let attributes = try fileManager.attributesOfItem(atPath: dbPath)
            return attributes[.size] as? Int64 ?? 0
        } catch {
            print("Error getting database size: \(error)")
            return 0
        }
    }
    
    func exportData() -> Data? {
        let fileManager = FileManager.default
        
        do {
            return try Data(contentsOf: URL(fileURLWithPath: dbPath))
        } catch {
            print("Error exporting database: \(error)")
            return nil
        }
    }
    
    func importData(_ data: Data) -> Bool {
        closeDatabase()
        
        do {
            try data.write(to: URL(fileURLWithPath: dbPath))
            createDatabase()
            return true
        } catch {
            print("Error importing database: \(error)")
            createDatabase() // Recreate if import failed
            return false
        }
    }
}