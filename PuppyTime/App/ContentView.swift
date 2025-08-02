import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0
    
    var body: some View {
        Group {
            if appState.isLoading {
                LoadingView()
            } else if appState.needsOnboarding {
                OnboardingView()
            } else {
                MainTabView(selectedTab: $selectedTab)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: appState.isLoading)
        .animation(.easeInOut(duration: 0.3), value: appState.needsOnboarding)
    }
}

struct MainTabView: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var puppyViewModel: PuppyViewModel
    @EnvironmentObject var rewardsViewModel: RewardsViewModel
    @EnvironmentObject var profileViewModel: ProfileViewModel
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                    Text("Home")
                }
                .tag(0)
            
            RewardsView()
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "gift.fill" : "gift")
                    Text("Rewards")
                }
                .tag(1)
            
            ProfileView()
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "person.fill" : "person")
                    Text("Profile")
                }
                .tag(2)
        }
        .accentColor(Color.primaryBlue)
        .onAppear {
            startPeriodicUpdates()
        }
    }
    
    private func startPeriodicUpdates() {
        // Start background sync and puppy state updates
        Task {
            await puppyViewModel.startPeriodicUpdates()
        }
    }
}

struct LoadingView: View {
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            Color.backgroundLight
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.primaryBlue)
                    .scaleEffect(isAnimating ? 1.2 : 0.8)
                    .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isAnimating)
                
                Text("PuppyTime")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Text("Loading your virtual companion...")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
        }
        .onAppear {
            isAnimating = true
        }
    }
}

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0
    
    private let onboardingPages = [
        OnboardingPage(
            title: "Meet Your Virtual Puppy",
            description: "Your digital companion responds to your screen time habits",
            imageName: "pawprint.circle.fill",
            color: .primaryBlue
        ),
        OnboardingPage(
            title: "Build Better Habits",
            description: "Earn Kibble by maintaining healthy screen time",
            imageName: "heart.fill",
            color: .primaryGreen
        ),
        OnboardingPage(
            title: "Unlock Rewards",
            description: "Complete missions and unlock new items for your puppy",
            imageName: "gift.fill",
            color: .primaryOrange
        )
    ]
    
    var body: some View {
        VStack {
            TabView(selection: $currentPage) {
                ForEach(0..<onboardingPages.count, id: \.self) { index in
                    OnboardingPageView(page: onboardingPages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
            
            Button(action: {
                if currentPage < onboardingPages.count - 1 {
                    withAnimation {
                        currentPage += 1
                    }
                } else {
                    completeOnboarding()
                }
            }) {
                Text(currentPage < onboardingPages.count - 1 ? "Next" : "Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.primaryBlue)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
        .background(Color.backgroundLight.ignoresSafeArea())
    }
    
    private func completeOnboarding() {
        Task {
            await appState.completeOnboarding()
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let imageName: String
    let color: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Image(systemName: page.imageName)
                .font(.system(size: 120))
                .foregroundColor(page.color)
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.body)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            
            Spacer()
        }
        .padding()
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .environmentObject(PuppyViewModel())
        .environmentObject(RewardsViewModel())
        .environmentObject(ProfileViewModel())
}