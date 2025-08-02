import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth
import Combine

/// Service for Firebase integration with offline-first architecture
@MainActor
class FirebaseService: ObservableObject {
    static let shared = FirebaseService()
    
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isOnline = true
    @Published var syncStatus: SyncStatus = .idle
    @Published var error: FirebaseError?
    
    private let db = Firestore.firestore()
    private let auth = Auth.auth()
    private var authStateListener: AuthStateDidChangeListenerHandle?
    private var cancellables = Set<AnyCancellable>()
    
    // Offline storage
    private let localDataManager = LocalDataManager.shared
    private var pendingSyncs: [PendingSyncOperation] = []
    
    private init() {
        configureFirestore()
        setupAuthListener()
        setupConnectivityMonitoring()
    }
    
    deinit {
        if let listener = authStateListener {
            auth.removeStateDidChangeListener(listener)
        }
        cancellables.removeAll()
    }
    
    // MARK: - Configuration
    
    private func configureFirestore() {
        // Enable offline persistence
        let settings = FirestoreSettings()
        settings.isPersistenceEnabled = true
        settings.cacheSizeBytes = 100 * 1024 * 1024 // 100MB cache
        db.settings = settings
    }
    
    private func setupAuthListener() {
        authStateListener = auth.addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.currentUser = user
                self?.isAuthenticated = user != nil
                
                if user != nil {
                    await self?.syncPendingData()
                }
            }
        }
    }
    
    private func setupConnectivityMonitoring() {
        // Monitor Firestore connection state
        let connectedRef = Database.database().reference(withPath: ".info/connected")
        connectedRef.observe(.value) { [weak self] snapshot in
            Task { @MainActor in
                self?.isOnline = snapshot.value as? Bool ?? false
                
                if self?.isOnline == true {
                    await self?.syncPendingData()
                }
            }
        }
    }
    
    // MARK: - Authentication
    
    /// Sign in anonymously
    func signInAnonymously() async throws {
        syncStatus = .syncing
        error = nil
        
        do {
            let result = try await auth.signInAnonymously()
            currentUser = result.user
            isAuthenticated = true
            
            // Create user profile if it doesn't exist
            await createUserProfileIfNeeded()
            
        } catch {
            self.error = .authenticationFailed(error)
            throw error
        }
        
        syncStatus = .idle
    }
    
    /// Sign out current user
    func signOut() throws {
        try auth.signOut()
        currentUser = nil
        isAuthenticated = false
        
        // Clear local data
        localDataManager.clearAllData()
        pendingSyncs.removeAll()
    }
    
    // MARK: - User Profile Management
    
    /// Save user profile to Firebase
    func saveUserProfile(_ profile: UserProfile) async throws {
        guard let userId = currentUser?.uid else {
            throw FirebaseError.notAuthenticated
        }
        
        syncStatus = .syncing
        
        do {
            let profileData = try profile.toDictionary()
            
            if isOnline {
                try await db.collection("users").document(userId).setData(profileData, merge: true)
            } else {
                // Store locally for later sync
                await localDataManager.saveUserProfile(profile)
                addPendingSync(.saveProfile(profile))
            }
            
        } catch {
            self.error = .syncFailed(error)
            
            // Always save locally as backup
            await localDataManager.saveUserProfile(profile)
            addPendingSync(.saveProfile(profile))
            
            throw error
        }
        
        syncStatus = .idle
    }
    
    /// Load user profile from Firebase or local storage
    func loadUserProfile() async throws -> UserProfile? {
        guard let userId = currentUser?.uid else {
            // Try to load from local storage
            return await localDataManager.loadUserProfile()
        }
        
        syncStatus = .syncing
        
        do {
            if isOnline {
                let document = try await db.collection("users").document(userId).getDocument()
                
                if document.exists, let data = document.data() {
                    let profile = try UserProfile.fromDictionary(data)
                    
                    // Cache locally
                    await localDataManager.saveUserProfile(profile)
                    
                    syncStatus = .idle
                    return profile
                } else {
                    // No remote profile, try local
                    syncStatus = .idle
                    return await localDataManager.loadUserProfile()
                }
            } else {
                // Offline, load from local storage
                syncStatus = .idle
                return await localDataManager.loadUserProfile()
            }
        } catch {
            self.error = .syncFailed(error)
            syncStatus = .idle
            
            // Fallback to local data
            return await localDataManager.loadUserProfile()
        }
    }
    
    // MARK: - Screen Time Data
    
    /// Save screen time data
    func saveScreenTimeData(_ data: ScreenTimeData) async throws {
        guard let userId = currentUser?.uid else {
            // Save locally only
            await localDataManager.saveScreenTimeData(data)
            return
        }
        
        let dateKey = DateFormatter.yyyyMMdd.string(from: data.date)
        
        do {
            let dataDict = try data.toDictionary()
            
            if isOnline {
                try await db.collection("users")
                    .document(userId)
                    .collection("screenTimeData")
                    .document(dateKey)
                    .setData(dataDict, merge: true)
            } else {
                addPendingSync(.saveScreenTime(data))
            }
            
        } catch {
            self.error = .syncFailed(error)
            addPendingSync(.saveScreenTime(data))
            throw error
        }
        
        // Always save locally
        await localDataManager.saveScreenTimeData(data)
    }
    
    /// Load screen time history
    func loadScreenTimeHistory(days: Int = 30) async throws -> [Date: ScreenTimeData] {
        guard let userId = currentUser?.uid else {
            return await localDataManager.loadScreenTimeHistory(days: days)
        }
        
        do {
            if isOnline {
                let endDate = Date()
                let startDate = Calendar.current.date(byAdding: .day, value: -days, to: endDate) ?? endDate
                
                let snapshot = try await db.collection("users")
                    .document(userId)
                    .collection("screenTimeData")
                    .whereField("date", isGreaterThanOrEqualTo: Timestamp(date: startDate))
                    .whereField("date", isLessThanOrEqualTo: Timestamp(date: endDate))
                    .getDocuments()
                
                var history: [Date: ScreenTimeData] = [:]
                
                for document in snapshot.documents {
                    if let data = try? ScreenTimeData.fromDictionary(document.data()) {
                        let dateKey = Calendar.current.startOfDay(for: data.date)
                        history[dateKey] = data
                        
                        // Cache locally
                        await localDataManager.saveScreenTimeData(data)
                    }
                }
                
                return history
            } else {
                return await localDataManager.loadScreenTimeHistory(days: days)
            }
        } catch {
            self.error = .syncFailed(error)
            
            // Fallback to local data
            return await localDataManager.loadScreenTimeHistory(days: days)
        }
    }
    
    // MARK: - Backup and Restore
    
    /// Create full backup of user data
    func createBackup() async throws -> UserBackup {
        guard let profile = try await loadUserProfile() else {
            throw FirebaseError.noUserData
        }
        
        let screenTimeHistory = await localDataManager.loadScreenTimeHistory(days: 365)
        
        let backup = UserBackup(
            profile: profile,
            screenTimeHistory: Array(screenTimeHistory.values),
            createdAt: Date(),
            version: "1.0"
        )
        
        // Save backup to Firebase
        if let userId = currentUser?.uid, isOnline {
            let backupData = try backup.toDictionary()
            try await db.collection("users")
                .document(userId)
                .collection("backups")
                .document("latest")
                .setData(backupData)
        }
        
        return backup
    }
    
    /// Restore from backup
    func restoreFromBackup(_ backup: UserBackup) async throws {
        // Restore profile
        await localDataManager.saveUserProfile(backup.profile)
        
        // Restore screen time data
        for data in backup.screenTimeHistory {
            await localDataManager.saveScreenTimeData(data)
        }
        
        // Sync to Firebase if online
        if isOnline {
            try await saveUserProfile(backup.profile)
            
            for data in backup.screenTimeHistory {
                try await saveScreenTimeData(data)
            }
        }
    }
    
    // MARK: - Sync Management
    
    private func createUserProfileIfNeeded() async {
        guard let userId = currentUser?.uid else { return }
        
        do {
            let document = try await db.collection("users").document(userId).getDocument()
            
            if !document.exists {
                let defaultProfile = UserProfile(
                    username: "User\(String(userId.prefix(6)))",
                    email: currentUser?.email
                )
                
                try await saveUserProfile(defaultProfile)
            }
        } catch {
            self.error = .syncFailed(error)
        }
    }
    
    private func addPendingSync(_ operation: PendingSyncOperation) {
        pendingSyncs.append(operation)
    }
    
    private func syncPendingData() async {
        guard isOnline, isAuthenticated, !pendingSyncs.isEmpty else { return }
        
        syncStatus = .syncing
        
        let operations = pendingSyncs
        pendingSyncs.removeAll()
        
        for operation in operations {
            do {
                switch operation {
                case .saveProfile(let profile):
                    try await saveUserProfile(profile)
                case .saveScreenTime(let data):
                    try await saveScreenTimeData(data)
                }
            } catch {
                // Re-add failed operations
                addPendingSync(operation)
            }
        }
        
        syncStatus = .idle
    }
}

// MARK: - Supporting Types

enum SyncStatus {
    case idle
    case syncing
    case failed
}

enum FirebaseError: LocalizedError {
    case notAuthenticated
    case authenticationFailed(Error)
    case syncFailed(Error)
    case noUserData
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "User not authenticated"
        case .authenticationFailed:
            return "Authentication failed"
        case .syncFailed:
            return "Failed to sync data"
        case .noUserData:
            return "No user data found"
        case .networkError:
            return "Network connection error"
        }
    }
}

enum PendingSyncOperation {
    case saveProfile(UserProfile)
    case saveScreenTime(ScreenTimeData)
}

struct UserBackup: Codable {
    let profile: UserProfile
    let screenTimeHistory: [ScreenTimeData]
    let createdAt: Date
    let version: String
}

// MARK: - Extensions

extension DateFormatter {
    static let yyyyMMdd: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

// MARK: - Codable Extensions

extension UserProfile {
    func toDictionary() throws -> [String: Any] {
        let data = try JSONEncoder().encode(self)
        return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
    }
    
    static func fromDictionary(_ dict: [String: Any]) throws -> UserProfile {
        let data = try JSONSerialization.data(withJSONObject: dict)
        return try JSONDecoder().decode(UserProfile.self, from: data)
    }
}

extension ScreenTimeData {
    func toDictionary() throws -> [String: Any] {
        let data = try JSONEncoder().encode(self)
        return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
    }
    
    static func fromDictionary(_ dict: [String: Any]) throws -> ScreenTimeData {
        let data = try JSONSerialization.data(withJSONObject: dict)
        return try JSONDecoder().decode(ScreenTimeData.self, from: data)
    }
}

extension UserBackup {
    func toDictionary() throws -> [String: Any] {
        let data = try JSONEncoder().encode(self)
        return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
    }
    
    static func fromDictionary(_ dict: [String: Any]) throws -> UserBackup {
        let data = try JSONSerialization.data(withJSONObject: dict)
        return try JSONDecoder().decode(UserBackup.self, from: data)
    }
}