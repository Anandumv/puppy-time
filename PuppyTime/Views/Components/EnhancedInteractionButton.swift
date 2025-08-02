import SwiftUI

/// Enhanced interaction button with haptic feedback and micro-animations
struct EnhancedInteractionButton: View {
    let icon: String
    let label: String
    let color: Color
    let isEnabled: Bool
    let feedbackType: FeedbackEventType?
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var isAnimating = false
    @State private var pulseScale: CGFloat = 1.0
    @State private var rotationAngle: Double = 0.0
    @State private var showingFeedback = false
    
    var body: some View {
        Button(action: {
            handleButtonPress()
        }) {
            VStack(spacing: 8) {
                // Icon with enhanced animations
                ZStack {
                    // Background glow
                    Circle()
                        .fill(color.opacity(0.3))
                        .frame(width: 50, height: 50)
                        .scaleEffect(pulseScale)
                        .opacity(isAnimating ? 0.5 : 0.0)
                    
                    // Main icon
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(isEnabled ? .white : .gray)
                        .scaleEffect(isPressed ? 0.9 : 1.0)
                        .rotationEffect(.degrees(rotationAngle))
                }
                
                // Label
                Text(label)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isEnabled ? .white : .gray)
                    .scaleEffect(isPressed ? 0.95 : 1.0)
            }
            .frame(width: 70, height: 70)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isEnabled ? color : Color.gray.opacity(0.3))
                    .scaleEffect(isPressed ? 0.95 : 1.0)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
            .shadow(
                color: isEnabled ? color.opacity(0.5) : .clear,
                radius: isAnimating ? 8 : 4,
                x: 0,
                y: 2
            )
        }
        .disabled(!isEnabled)
        .scaleEffect(isEnabled ? 1.0 : 0.9)
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
        .onAppear {
            startIdleAnimation()
        }
        .overlay(
            // Feedback indicator
            if showingFeedback {
                FeedbackIndicator(feedbackType: feedbackType)
                    .position(x: 35, y: -10)
                    .transition(.scale.combined(with: .opacity))
            }
        )
    }
    
    // MARK: - Button Interactions
    
    private func handleButtonPress() {
        guard isEnabled else { return }
        
        // Visual feedback
        withAnimation(.easeInOut(duration: 0.1)) {
            isPressed = true
        }
        
        // Haptic feedback
        if let feedbackType = feedbackType {
            HapticManager.shared.provideFeedback(for: feedbackType, intensity: 2)
        } else {
            HapticManager.shared.provideFeedback(for: .celebration, intensity: 1)
        }
        
        // Trigger action
        action()
        
        // Show feedback indicator
        if feedbackType != nil {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                showingFeedback = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation(.easeOut(duration: 0.3)) {
                    showingFeedback = false
                }
            }
        }
        
        // Reset press state
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = false
            }
        }
        
        // Trigger success animation
        triggerSuccessAnimation()
    }
    
    private func triggerSuccessAnimation() {
        // Pulse animation
        withAnimation(.easeInOut(duration: 0.3)) {
            pulseScale = 1.3
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeInOut(duration: 0.3)) {
                pulseScale = 1.0
            }
        }
        
        // Rotation animation
        withAnimation(.easeInOut(duration: 0.2)) {
            rotationAngle = 10
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeInOut(duration: 0.2)) {
                rotationAngle = -10
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeInOut(duration: 0.2)) {
                rotationAngle = 0
            }
        }
    }
    
    // MARK: - Idle Animations
    
    private func startIdleAnimation() {
        guard isEnabled else { return }
        
        // Gentle breathing animation
        Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 1.5)) {
                isAnimating = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeInOut(duration: 1.5)) {
                    isAnimating = false
                }
            }
        }
    }
}

// MARK: - Feedback Indicator

struct FeedbackIndicator: View {
    let feedbackType: FeedbackEventType?
    
    @State private var isAnimating = false
    
    var body: some View {
        Group {
            switch feedbackType {
            case .kibbleDrop:
                KibbleDropIndicator()
            case .celebration:
                CelebrationIndicator()
            case .toyShatter:
                ToyShatterIndicator()
            case .disappointment:
                DisappointmentIndicator()
            case .streakReward:
                StreakRewardIndicator()
            case .none:
                EmptyView()
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            isAnimating = true
        }
    }
}

struct KibbleDropIndicator: View {
    @State private var kibbles: [FallingKibble] = []
    
    var body: some View {
        ZStack {
            ForEach(kibbles, id: \.id) { kibble in
                KibbleView(kibble: kibble)
                    .position(kibble.position)
                    .opacity(kibble.opacity)
                    .scaleEffect(kibble.scale)
            }
        }
        .onAppear {
            createKibbles()
        }
    }
    
    private func createKibbles() {
        for i in 0..<3 {
            let kibble = FallingKibble(
                startPosition: CGPoint(x: 0, y: 0),
                color: KibbleColor.allCases.randomElement() ?? .brown
            )
            kibbles.append(kibble)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.1) {
                animateKibble(kibble)
            }
        }
    }
    
    private func animateKibble(_ kibble: FallingKibble) {
        guard let index = kibbles.firstIndex(where: { $0.id == kibble.id }) else { return }
        
        withAnimation(.easeIn(duration: 0.8)) {
            kibbles[index].position.y += 40
            kibbles[index].position.x += CGFloat.random(in: -10...10)
            kibbles[index].rotation += 360
        }
        
        withAnimation(.easeOut(duration: 0.8).delay(0.4)) {
            kibbles[index].opacity = 0.0
            kibbles[index].scale = 0.5
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            kibbles.removeAll { $0.id == kibble.id }
        }
    }
}

struct CelebrationIndicator: View {
    @State private var particles: [CelebrationParticle] = []
    
    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { particle in
                CelebrationParticleView(particle: particle)
                    .position(particle.position)
                    .opacity(particle.opacity)
                    .scaleEffect(particle.scale)
            }
        }
        .onAppear {
            createParticles()
        }
    }
    
    private func createParticles() {
        for i in 0..<5 {
            let particle = CelebrationParticle(
                startPosition: CGPoint(x: 0, y: 0),
                color: CelebrationParticle.celebrationColors.randomElement() ?? .yellow,
                type: CelebrationParticle.ParticleType.allCases.randomElement() ?? .star
            )
            particles.append(particle)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.05) {
                animateParticle(particle)
            }
        }
    }
    
    private func animateParticle(_ particle: CelebrationParticle) {
        guard let index = particles.firstIndex(where: { $0.id == particle.id }) else { return }
        
        let angle = Double(index) * (2 * .pi / 5.0)
        let distance: CGFloat = 30
        
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            particles[index].position.x += cos(angle) * distance
            particles[index].position.y += sin(angle) * distance
            particles[index].scale = 1.5
        }
        
        withAnimation(.easeOut(duration: 0.8).delay(0.4)) {
            particles[index].opacity = 0.0
            particles[index].scale = 0.5
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            particles.removeAll { $0.id == particle.id }
        }
    }
}

struct ToyShatterIndicator: View {
    @State private var fragments: [ShatteredToy] = []
    
    var body: some View {
        ZStack {
            ForEach(fragments, id: \.id) { fragment in
                ShatteredToyView(toy: fragment)
                    .position(fragment.position)
                    .opacity(fragment.opacity)
                    .scaleEffect(fragment.scale)
                    .rotationEffect(.degrees(fragment.rotation))
            }
        }
        .onAppear {
            createFragments()
        }
    }
    
    private func createFragments() {
        for i in 0..<4 {
            let fragment = ShatteredToy(
                startPosition: CGPoint(x: 0, y: 0),
                fragmentType: ShatteredToy.FragmentType.allCases.randomElement() ?? .triangle,
                color: [Color.red, Color.blue, Color.green].randomElement() ?? .gray
            )
            fragments.append(fragment)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.05) {
                animateFragment(fragment, index: i)
            }
        }
    }
    
    private func animateFragment(_ fragment: ShatteredToy, index: Int) {
        guard let arrayIndex = fragments.firstIndex(where: { $0.id == fragment.id }) else { return }
        
        let angle = Double(index) * (2 * .pi / 4.0)
        let distance: CGFloat = 25
        
        withAnimation(.easeOut(duration: 0.6)) {
            fragments[arrayIndex].position.x += cos(angle) * distance
            fragments[arrayIndex].position.y += sin(angle) * distance
            fragments[arrayIndex].rotation += Double.random(in: 180...360)
            fragments[arrayIndex].scale = 0.6
        }
        
        withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
            fragments[arrayIndex].opacity = 0.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            fragments.removeAll { $0.id == fragment.id }
        }
    }
}

struct DisappointmentIndicator: View {
    @State private var isVisible = false
    
    var body: some View {
        Image(systemName: "cloud.rain")
            .font(.caption)
            .foregroundColor(.gray)
            .opacity(isVisible ? 1.0 : 0.0)
            .scaleEffect(isVisible ? 1.2 : 0.8)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.5)) {
                    isVisible = true
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        isVisible = false
                    }
                }
            }
    }
}

struct StreakRewardIndicator: View {
    @State private var isVisible = false
    @State private var rotation: Double = 0
    
    var body: some View {
        Image(systemName: "flame.fill")
            .font(.caption)
            .foregroundColor(.orange)
            .opacity(isVisible ? 1.0 : 0.0)
            .scaleEffect(isVisible ? 1.3 : 0.8)
            .rotationEffect(.degrees(rotation))
            .onAppear {
                withAnimation(.easeInOut(duration: 0.6)) {
                    isVisible = true
                }
                
                withAnimation(.linear(duration: 0.6).repeatCount(2)) {
                    rotation = 360
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isVisible = false
                    }
                }
            }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        HStack(spacing: 20) {
            EnhancedInteractionButton(
                icon: "heart.fill",
                label: "Feed",
                color: .green,
                isEnabled: true,
                feedbackType: .kibbleDrop
            ) {
                print("Feed tapped")
            }
            
            EnhancedInteractionButton(
                icon: "tennisball.fill",
                label: "Play",
                color: .blue,
                isEnabled: true,
                feedbackType: .celebration
            ) {
                print("Play tapped")
            }
            
            EnhancedInteractionButton(
                icon: "star.fill",
                label: "Trick",
                color: .purple,
                isEnabled: false,
                feedbackType: nil
            ) {
                print("Trick tapped")
            }
        }
        
        HStack(spacing: 20) {
            EnhancedInteractionButton(
                icon: "chart.bar.fill",
                label: "Stats",
                color: .orange,
                isEnabled: true,
                feedbackType: nil
            ) {
                print("Stats tapped")
            }
            
            EnhancedInteractionButton(
                icon: "exclamationmark.triangle.fill",
                label: "Warning",
                color: .red,
                isEnabled: true,
                feedbackType: .toyShatter
            ) {
                print("Warning tapped")
            }
        }
    }
    .padding()
    .background(Color.black)
} 