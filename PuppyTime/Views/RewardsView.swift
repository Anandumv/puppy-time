import SwiftUI

struct RewardsView: View {
    @EnvironmentObject var rewardsViewModel: RewardsViewModel
    @State private var selectedTab = 0
    @State private var showingPurchaseConfirmation = false
    @State private var selectedItem: RewardItem?
    
    private let tabs = ["Missions", "Shop", "Inventory"]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with Kibble balance
                headerSection
                
                // Tab selector
                tabSelector
                
                // Content based on selected tab
                TabView(selection: $selectedTab) {
                    // Missions tab
                    missionsTab
                        .tag(0)
                    
                    // Shop tab
                    shopTab
                        .tag(1)
                    
                    // Inventory tab
                    inventoryTab
                        .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
            .background(Color.backgroundLight.ignoresSafeArea())
            .navigationTitle("Rewards")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await rewardsViewModel.refreshData()
            }
            .alert("Purchase Item", isPresented: $showingPurchaseConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Purchase") {
                    if let item = selectedItem {
                        Task {
                            await rewardsViewModel.purchaseItem(item)
                        }
                    }
                }
            } message: {
                if let item = selectedItem {
                    Text("Purchase \(item.name) for \(item.cost) Kibble?")
                }
            }
            .overlay(
                // Purchase success toast
                purchaseSuccessToast,
                alignment: .top
            )
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack {
            // Kibble balance
            HStack(spacing: 8) {
                Image(systemName: "heart.fill")
                    .foregroundColor(.primaryOrange)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(rewardsViewModel.kibbleBalance.currentBalance)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.textPrimary)
                    
                    Text("Kibble Available")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }
            
            Spacer()
            
            // Weekly earnings
            VStack(alignment: .trailing, spacing: 2) {
                Text("+\(rewardsViewModel.kibbleBalance.weeklyEarnings)")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.success)
                
                Text("This Week")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color.backgroundCard)
        .cardShadow()
    }
    
    // MARK: - Tab Selector
    
    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { index, tab in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedTab = index
                    }
                }) {
                    VStack(spacing: 8) {
                        Text(tab)
                            .font(.subheadline)
                            .fontWeight(selectedTab == index ? .semibold : .medium)
                            .foregroundColor(selectedTab == index ? .primaryBlue : .textSecondary)
                        
                        Rectangle()
                            .fill(selectedTab == index ? Color.primaryBlue : Color.clear)
                            .frame(height: 2)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }
    
    // MARK: - Missions Tab
    
    private var missionsTab: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(rewardsViewModel.activeMissions) { mission in
                    MissionCard(mission: mission)
                        .environmentObject(rewardsViewModel)
                }
                
                if rewardsViewModel.activeMissions.isEmpty {
                    EmptyStateView(
                        icon: "target",
                        title: "No Active Missions",
                        description: "New missions will appear daily. Check back tomorrow!"
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
    }
    
    // MARK: - Shop Tab
    
    private var shopTab: some View {
        VStack(spacing: 0) {
            // Category selector
            categorySelector
            
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 16) {
                    ForEach(rewardsViewModel.getItemsForCategory(rewardsViewModel.selectedCategory)) { item in
                        RewardItemCard(item: item) {
                            selectedItem = item
                            showingPurchaseConfirmation = true
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
        }
    }
    
    // MARK: - Category Selector
    
    private var categorySelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(RewardCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        category: category,
                        isSelected: rewardsViewModel.selectedCategory == category
                    ) {
                        rewardsViewModel.selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 16)
    }
    
    // MARK: - Inventory Tab
    
    private var inventoryTab: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 16) {
                ForEach(rewardsViewModel.purchasedItems) { item in
                    PurchasedItemCard(item: item)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            if rewardsViewModel.purchasedItems.isEmpty {
                EmptyStateView(
                    icon: "bag",
                    title: "No Items Yet",
                    description: "Purchase items from the shop to see them here!"
                )
            }
        }
    }
    
    // MARK: - Purchase Success Toast
    
    private var purchaseSuccessToast: some View {
        Group {
            if rewardsViewModel.showingPurchaseSuccess {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.success)
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Purchase Successful!")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.textPrimary)
                        
                        if let item = rewardsViewModel.lastPurchasedItem {
                            Text("You purchased \(item.name)")
                                .font(.caption)
                                .foregroundColor(.textSecondary)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.backgroundCard)
                .cornerRadius(12)
                .cardShadow()
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

// MARK: - Supporting Views

struct MissionCard: View {
    let mission: Mission
    @EnvironmentObject var rewardsViewModel: RewardsViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: mission.type.iconName)
                    .font(.title2)
                    .foregroundColor(.primaryBlue)
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(mission.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)
                    
                    Text(mission.description)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Kibble reward
                VStack(spacing: 2) {
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.primaryOrange)
                        
                        Text("\(mission.kibbleReward)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.textPrimary)
                    }
                    
                    Text("Reward")
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                }
            }
            
            // Progress bar
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Progress")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    
                    Spacer()
                    
                    Text("\(mission.currentProgress)/\(mission.targetValue)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)
                }
                
                ProgressView(value: mission.progressPercentage)
                    .progressViewStyle(LinearProgressViewStyle(tint: .primaryBlue))
                    .scaleEffect(x: 1, y: 1.5)
            }
            
            // Action button
            if mission.isCompleted {
                Button(action: {
                    Task {
                        await rewardsViewModel.completeMission(mission)
                    }
                }) {
                    Text("Claim Reward")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.success)
                        .cornerRadius(8)
                }
            } else if mission.isExpired {
                Text("Expired")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
            }
        }
        .padding(16)
        .background(Color.backgroundCard)
        .cornerRadius(16)
        .cardShadow()
    }
}

struct RewardItemCard: View {
    let item: RewardItem
    let onPurchase: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            // Item image placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.rarityColor(for: item.rarity).opacity(0.1))
                    .frame(height: 120)
                
                // Placeholder for actual item image
                Image(systemName: categoryIcon(for: item.category))
                    .font(.system(size: 40))
                    .foregroundColor(Color.categoryColor(for: item.category))
                
                // Rarity indicator
                VStack {
                    HStack {
                        Spacer()
                        Text(item.rarity.displayName)
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.rarityColor(for: item.rarity))
                            .cornerRadius(8)
                    }
                    Spacer()
                }
                .padding(8)
            }
            
            // Item info
            VStack(spacing: 4) {
                Text(item.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                
                Text(item.description)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            
            // Purchase button
            Button(action: onPurchase) {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundColor(.white)
                    
                    Text("\(item.cost)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Color.primaryBlue)
                .cornerRadius(8)
            }
        }
        .padding(12)
        .background(Color.backgroundCard)
        .cornerRadius(16)
        .cardShadow()
    }
    
    private func categoryIcon(for category: RewardCategory) -> String {
        switch category {
        case .accessories: return "crown.fill"
        case .toys: return "tennisball.fill"
        case .treats: return "heart.fill"
        case .backgrounds: return "photo.fill"
        case .customization: return "paintpalette.fill"
        case .upgrades: return "star.fill"
        }
    }
}

struct PurchasedItemCard: View {
    let item: RewardItem
    
    var body: some View {
        VStack(spacing: 12) {
            // Item image placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.rarityColor(for: item.rarity).opacity(0.1))
                    .frame(height: 120)
                
                Image(systemName: categoryIcon(for: item.category))
                    .font(.system(size: 40))
                    .foregroundColor(Color.categoryColor(for: item.category))
                
                // Purchased indicator
                VStack {
                    HStack {
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.success)
                    }
                    Spacer()
                }
                .padding(8)
            }
            
            // Item info
            VStack(spacing: 4) {
                Text(item.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                
                if let purchaseDate = item.purchaseDate {
                    Text("Purchased \(purchaseDate, style: .date)")
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                }
            }
            
            // Use button (placeholder)
            Button(action: {
                // Apply item effects
            }) {
                Text("Use")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.primaryBlue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.primaryBlue.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding(12)
        .background(Color.backgroundCard)
        .cornerRadius(16)
        .cardShadow()
    }
    
    private func categoryIcon(for category: RewardCategory) -> String {
        switch category {
        case .accessories: return "crown.fill"
        case .toys: return "tennisball.fill"
        case .treats: return "heart.fill"
        case .backgrounds: return "photo.fill"
        case .customization: return "paintpalette.fill"
        case .upgrades: return "star.fill"
        }
    }
}

struct CategoryChip: View {
    let category: RewardCategory
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Image(systemName: category.iconName)
                    .font(.caption)
                
                Text(category.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : .textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.primaryBlue : Color.backgroundCard)
            .cornerRadius(20)
            .cardShadow()
        }
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.textSecondary)
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.textPrimary)
                
                Text(description)
                    .font(.body)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.vertical, 40)
    }
}

#Preview {
    RewardsView()
        .environmentObject(RewardsViewModel())
}