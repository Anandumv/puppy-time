import Foundation
import Combine

/// Global app state manager
@MainActor
class AppState: ObservableObject {
    @Published var isLoading = true
    @Published var needsOnboarding = false
    @Published var isAuthenticated = false
    @Published var hasScreenTimePermission = false
    @Published var hasNotificationPermission = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupSubscriptions()
    }
    
    /// Initialize app state
    func initialize() async {
        isLoading = true
        
        // Check authentication status
        await checkAuthenticationStatus()
        
        // Check permissions
        await checkPermissions()
        
        // Check if onboarding is needed
        await checkOnboardingStatus()
        
        isLoading = false
    }
    
    /// Complete onboarding process
    func completeOnboarding() async {
        // Request necessary permissions
        await requestPermissions()
        
        // Authenticate user
        await authenticateUser()
        
        // Mark onboarding as complete
        UserDefaults.standard.set(true, forKey: "onboarding_completed")
        needsOnboarding = false
    }
    
    // MARK: - Private Methods
    
    private func setupSubscriptions() {
        // Monitor Firebase authentication state
        FirebaseService.shared.$isAuthenticated
            .receive(on: DispatchQueue.main)
            .assign(to: \.isAuthenticated, on: self)
            .store(in: &cancellables)
        
        // Monitor screen time permission
        ScreenTimeService.shared.$isAuthorized
            .receive(on: DispatchQueue.main)
            .assign(to: \.hasScreenTimePermission, on: self)
            .store(in: &cancellables)
        
        // Monitor notification permission
        NotificationService.shared.$isAuthorized
            .receive(on: DispatchQueue.main)
            .assign(to: \.hasNotificationPermission, on: self)
            .store(in: &cancellables)
    }
    
    private func checkOnboardingStatus() async {
        let hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "onboarding_completed")
        needsOnboarding = !hasCompletedOnboarding
    }
    
    private func checkAuthenticationStatus() async {
        // Check if user is already authenticated
        if FirebaseService.shared.currentUser != nil {
            isAuthenticated = true
        }
    }
    
    private func checkPermissions() async {
        await ScreenTimeService.shared.checkAuthorizationStatus()
        await NotificationService.shared.checkAuthorizationStatus()
    }
    
    private func requestPermissions() async {
        do {
            // Request screen time permission
            try await ScreenTimeService.shared.requestAuthorization()
        } catch {
            print("Failed to get screen time permission: \(error)")
        }
        
        do {
            // Request notification permission
            try await NotificationService.shared.requestAuthorization()
        } catch {
            print("Failed to get notification permission: \(error)")
        }
    }
    
    private func authenticateUser() async {
        do {
            try await FirebaseService.shared.signInAnonymously()
        } catch {
            errorMessage = "Failed to authenticate user: \(error.localizedDescription)"
        }
    }
}