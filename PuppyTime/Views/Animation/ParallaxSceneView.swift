import SwiftUI
import CoreMotion

/// Parallax scene view with layered backgrounds and tilt-responsive elements
struct ParallaxSceneView: View {
    let emotion: PuppyEmotion
    let animationType: PuppyAnimationType
    let tempo: AnimationTempo
    @State private var parallaxOffset: CGPoint = .zero
    @State private var backgroundHue: Double = 0.0
    @State private var isPlaying: Bool = true
    
    // Motion manager for device tilt detection
    @StateObject private var motionManager = MotionManager()
    
    // Time-based background animation
    @State private var timeBasedHueTimer: Timer?
    
    var body: some View {
        ZStack {
            // Background layer (furthest back)
            backgroundLayer
                .offset(x: parallaxOffset.x * 0.1, y: parallaxOffset.y * 0.1)
            
            // Mid-ground layer (toys, food bowl, environment objects)
            midGroundLayer
                .offset(x: parallaxOffset.x * 0.3, y: parallaxOffset.y * 0.3)
            
            // Foreground layer (main puppy)
            foregroundLayer
                .offset(x: parallaxOffset.x * 0.5, y: parallaxOffset.y * 0.5)
            
            // Floating particles and effects
            particleEffectsLayer
                .offset(x: parallaxOffset.x * 0.7, y: parallaxOffset.y * 0.7)
        }
        .onReceive(motionManager.$tiltOffset) { offset in
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                parallaxOffset = CGPoint(
                    x: offset.x * 5, // 5px parallax effect
                    y: offset.y * 5
                )
            }
        }
        .onAppear {
            motionManager.startMotionUpdates()
            startTimeBasedBackgroundAnimation()
        }
        .onDisappear {
            motionManager.stopMotionUpdates()
            timeBasedHueTimer?.invalidate()
        }
    }
    
    // MARK: - Background Layer
    
    private var backgroundLayer: some View {
        ZStack {
            // Base gradient with time-based hue shifting
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.warmPastel(hue: backgroundHue, saturation: 0.3, brightness: 0.95),
                    Color.warmPastel(hue: backgroundHue + 0.1, saturation: 0.2, brightness: 0.85)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Soft blurred background elements
            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .fill(Color.warmPastel(hue: backgroundHue + Double(index) * 0.2, saturation: 0.2, brightness: 0.9))
                    .frame(width: CGFloat(60 + index * 20), height: CGFloat(60 + index * 20))
                    .blur(radius: 10 + CGFloat(index * 5))
                    .offset(
                        x: CGFloat(-150 + index * 80),
                        y: CGFloat(-100 + index * 50)
                    )
                    .opacity(0.3)
            }
        }
    }
    
    // MARK: - Mid-ground Layer
    
    private var midGroundLayer: some View {
        ZStack {
            // Food bowl (positioned based on emotion)
            if shouldShowFoodBowl {
                FoodBowlView(emotion: emotion)
                    .position(x: 100, y: 300)
                    .scaleEffect(0.8)
            }
            
            // Toys scattered around
            ForEach(getVisibleToys(), id: \.id) { toy in
                ToyView(toy: toy, emotion: emotion)
                    .position(toy.position)
                    .scaleEffect(toy.scale)
                    .rotationEffect(.degrees(toy.rotation))
            }
            
            // Environment decorations
            EnvironmentDecorationsView(emotion: emotion, hue: backgroundHue)
        }
    }
    
    // MARK: - Foreground Layer
    
    private var foregroundLayer: some View {
        ZStack {
            // Main puppy animation
            EnhancedPuppyAnimationView(
                emotion: emotion,
                animationType: animationType,
                tempo: tempo,
                isPlaying: $isPlaying
            )
            .scaleEffect(1.2) // Slightly larger for prominence
            
            // Interactive glow effect around puppy
            Circle()
                .stroke(
                    Color.emotionColor(for: emotion).opacity(0.3),
                    lineWidth: 3
                )
                .frame(width: 180, height: 180)
                .scaleEffect(isPlaying ? 1.1 : 1.0)
                .animation(
                    .easeInOut(duration: getGlowAnimationDuration())
                    .repeatForever(autoreverses: true),
                    value: isPlaying
                )
        }
    }
    
    // MARK: - Particle Effects Layer
    
    private var particleEffectsLayer: some View {
        ZStack {
            // Floating hearts when happy
            if emotion == .happy || emotion == .playful {
                FloatingHeartsView()
            }
            
            // Falling leaves when sad
            if emotion == .sad {
                FallingLeavesView()
            }
            
            // Z's when sleepy
            if emotion == .sleepy {
                FloatingSleepParticlesView()
            }
            
            // Sick particles when unwell
            if emotion == .sick {
                SickParticlesView()
            }
        }
    }
    
    // MARK: - Helper Properties
    
    private var shouldShowFoodBowl: Bool {
        return emotion != .sick && animationType != .sleeping
    }
    
    private func getVisibleToys() -> [ToyItem] {
        // Return different toys based on emotion and scene state
        switch emotion {
        case .happy, .playful:
            return ToyItem.happyToys
        case .sad:
            return ToyItem.sadToys
        case .sleepy:
            return ToyItem.sleepyToys
        case .sick:
            return [] // No toys when sick
        }
    }
    
    private func getGlowAnimationDuration() -> Double {
        switch tempo {
        case .idle: return 2.0
        case .normal: return 1.5
        case .victory: return 0.8
        case .negative: return 3.0
        case .excited: return 0.5
        }
    }
    
    // MARK: - Animation Methods
    
    private func startTimeBasedBackgroundAnimation() {
        timeBasedHueTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            withAnimation(.linear(duration: 0.1)) {
                backgroundHue += 0.001 // Slow hue shift
                if backgroundHue > 1.0 {
                    backgroundHue = 0.0
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct FoodBowlView: View {
    let emotion: PuppyEmotion
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // Bowl base
            Circle()
                .fill(Color.gray.opacity(0.8))
                .frame(width: 50, height: 50)
            
            // Food/water inside
            Circle()
                .fill(getFoodColor())
                .frame(width: 40, height: 40)
                .scaleEffect(isAnimating ? 1.1 : 1.0)
                .animation(
                    .easeInOut(duration: 2.0)
                    .repeatForever(autoreverses: true),
                    value: isAnimating
                )
        }
        .onAppear {
            isAnimating = true
        }
    }
    
    private func getFoodColor() -> Color {
        switch emotion {
        case .happy, .playful: return .brown
        case .sad: return .blue.opacity(0.7) // Water
        case .sleepy: return .purple.opacity(0.5)
        case .sick: return .clear
        }
    }
}

struct ToyView: View {
    let toy: ToyItem
    let emotion: PuppyEmotion
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // Toy shape based on type
            switch toy.type {
            case .ball:
                Circle()
                    .fill(toy.color)
                    .frame(width: 25, height: 25)
            case .bone:
                RoundedRectangle(cornerRadius: 8)
                    .fill(toy.color)
                    .frame(width: 30, height: 15)
            case .rope:
                Capsule()
                    .fill(toy.color)
                    .frame(width: 35, height: 8)
            }
        }
        .rotationEffect(.degrees(isAnimating ? 360 : 0))
        .animation(
            .linear(duration: toy.animationDuration)
            .repeatForever(autoreverses: false),
            value: isAnimating
        )
        .onAppear {
            isAnimating = true
        }
    }
}

struct EnvironmentDecorationsView: View {
    let emotion: PuppyEmotion
    let hue: Double
    
    var body: some View {
        ZStack {
            // Grass or ground elements
            ForEach(0..<8, id: \.self) { index in
                Capsule()
                    .fill(Color.warmPastel(hue: hue + 0.3, saturation: 0.6, brightness: 0.7))
                    .frame(width: 3, height: CGFloat(15 + index * 2))
                    .offset(
                        x: CGFloat(-120 + index * 30),
                        y: 150
                    )
                    .opacity(0.6)
            }
            
            // Clouds or sky elements
            ForEach(0..<3, id: \.self) { index in
                Ellipse()
                    .fill(Color.white.opacity(0.7))
                    .frame(width: CGFloat(40 + index * 10), height: CGFloat(20 + index * 5))
                    .offset(
                        x: CGFloat(-100 + index * 80),
                        y: CGFloat(-150 + index * 20)
                    )
            }
        }
    }
}

// MARK: - Particle Effect Views

struct FloatingHeartsView: View {
    @State private var hearts: [FloatingHeart] = []
    
    var body: some View {
        ZStack {
            ForEach(hearts, id: \.id) { heart in
                Image(systemName: "heart.fill")
                    .foregroundColor(.red.opacity(heart.opacity))
                    .font(.system(size: heart.size))
                    .position(heart.position)
                    .scaleEffect(heart.scale)
            }
        }
        .onAppear {
            startHeartAnimation()
        }
    }
    
    private func startHeartAnimation() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            addNewHeart()
        }
    }
    
    private func addNewHeart() {
        let newHeart = FloatingHeart()
        hearts.append(newHeart)
        
        // Animate the heart
        withAnimation(.easeOut(duration: 3.0)) {
            if let index = hearts.firstIndex(where: { $0.id == newHeart.id }) {
                hearts[index].position.y -= 200
                hearts[index].opacity = 0.0
                hearts[index].scale = 1.5
            }
        }
        
        // Remove after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            hearts.removeAll { $0.id == newHeart.id }
        }
    }
}

struct FallingLeavesView: View {
    @State private var leaves: [FallingLeaf] = []
    
    var body: some View {
        ZStack {
            ForEach(leaves, id: \.id) { leaf in
                Image(systemName: "leaf.fill")
                    .foregroundColor(.brown.opacity(leaf.opacity))
                    .font(.system(size: leaf.size))
                    .position(leaf.position)
                    .rotationEffect(.degrees(leaf.rotation))
            }
        }
        .onAppear {
            startLeafAnimation()
        }
    }
    
    private func startLeafAnimation() {
        Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { _ in
            addNewLeaf()
        }
    }
    
    private func addNewLeaf() {
        let newLeaf = FallingLeaf()
        leaves.append(newLeaf)
        
        // Animate the leaf falling
        withAnimation(.easeIn(duration: 4.0)) {
            if let index = leaves.firstIndex(where: { $0.id == newLeaf.id }) {
                leaves[index].position.y += 300
                leaves[index].rotation += 720
                leaves[index].position.x += CGFloat.random(in: -50...50)
            }
        }
        
        // Remove after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            leaves.removeAll { $0.id == newLeaf.id }
        }
    }
}

struct FloatingSleepParticlesView: View {
    @State private var zParticles: [SleepParticle] = []
    
    var body: some View {
        ZStack {
            ForEach(zParticles, id: \.id) { particle in
                Text("Z")
                    .font(.system(size: particle.size, weight: .bold))
                    .foregroundColor(.purple.opacity(particle.opacity))
                    .position(particle.position)
                    .scaleEffect(particle.scale)
            }
        }
        .onAppear {
            startSleepAnimation()
        }
    }
    
    private func startSleepAnimation() {
        Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
            addNewZParticle()
        }
    }
    
    private func addNewZParticle() {
        let newParticle = SleepParticle()
        zParticles.append(newParticle)
        
        // Animate the Z floating up
        withAnimation(.easeOut(duration: 3.0)) {
            if let index = zParticles.firstIndex(where: { $0.id == newParticle.id }) {
                zParticles[index].position.y -= 150
                zParticles[index].position.x += CGFloat.random(in: -30...30)
                zParticles[index].opacity = 0.0
                zParticles[index].scale = 1.5
            }
        }
        
        // Remove after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            zParticles.removeAll { $0.id == newParticle.id }
        }
    }
}

struct SickParticlesView: View {
    @State private var particles: [SickParticle] = []
    
    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { particle in
                Circle()
                    .fill(Color.green.opacity(particle.opacity))
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
                    .scaleEffect(particle.scale)
            }
        }
        .onAppear {
            startSickAnimation()
        }
    }
    
    private func startSickAnimation() {
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            addNewSickParticle()
        }
    }
    
    private func addNewSickParticle() {
        let newParticle = SickParticle()
        particles.append(newParticle)
        
        // Animate the sick particle
        withAnimation(.easeInOut(duration: 2.0)) {
            if let index = particles.firstIndex(where: { $0.id == newParticle.id }) {
                particles[index].position.y -= CGFloat.random(in: 50...100)
                particles[index].position.x += CGFloat.random(in: -40...40)
                particles[index].opacity = 0.0
            }
        }
        
        // Remove after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            particles.removeAll { $0.id == newParticle.id }
        }
    }
}

// MARK: - Motion Manager

class MotionManager: ObservableObject {
    private let motionManager = CMMotionManager()
    @Published var tiltOffset: CGPoint = .zero
    
    func startMotionUpdates() {
        guard motionManager.isDeviceMotionAvailable else { return }
        
        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0 // 60 FPS
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            guard let motion = motion, error == nil else { return }
            
            // Convert device attitude to tilt offset
            let roll = motion.attitude.roll
            let pitch = motion.attitude.pitch
            
            self?.tiltOffset = CGPoint(
                x: CGFloat(roll * 10), // Amplify the effect
                y: CGFloat(pitch * 10)
            )
        }
    }
    
    func stopMotionUpdates() {
        motionManager.stopDeviceMotionUpdates()
    }
}

// MARK: - Supporting Models

struct ToyItem {
    let id = UUID()
    let type: ToyType
    let color: Color
    let position: CGPoint
    let scale: CGFloat
    let rotation: Double
    let animationDuration: Double
    
    enum ToyType {
        case ball, bone, rope
    }
    
    static let happyToys: [ToyItem] = [
        ToyItem(type: .ball, color: .red, position: CGPoint(x: 200, y: 280), scale: 1.0, rotation: 0, animationDuration: 3.0),
        ToyItem(type: .bone, color: .white, position: CGPoint(x: 80, y: 320), scale: 0.8, rotation: 45, animationDuration: 4.0),
        ToyItem(type: .rope, color: .brown, position: CGPoint(x: 250, y: 350), scale: 0.9, rotation: -30, animationDuration: 5.0)
    ]
    
    static let sadToys: [ToyItem] = [
        ToyItem(type: .ball, color: .gray, position: CGPoint(x: 150, y: 300), scale: 0.7, rotation: 0, animationDuration: 8.0)
    ]
    
    static let sleepyToys: [ToyItem] = [
        ToyItem(type: .bone, color: .gray.opacity(0.5), position: CGPoint(x: 120, y: 340), scale: 0.6, rotation: 0, animationDuration: 10.0)
    ]
}

struct FloatingHeart {
    let id = UUID()
    var position: CGPoint = CGPoint(x: CGFloat.random(in: 100...300), y: 200)
    var opacity: Double = 1.0
    var scale: CGFloat = 1.0
    let size: CGFloat = CGFloat.random(in: 12...20)
}

struct FallingLeaf {
    let id = UUID()
    var position: CGPoint = CGPoint(x: CGFloat.random(in: 50...350), y: -50)
    var opacity: Double = 0.8
    var rotation: Double = 0
    let size: CGFloat = CGFloat.random(in: 10...16)
}

struct SleepParticle {
    let id = UUID()
    var position: CGPoint = CGPoint(x: CGFloat.random(in: 150...250), y: 100)
    var opacity: Double = 1.0
    var scale: CGFloat = 1.0
    let size: CGFloat = CGFloat.random(in: 16...24)
}

struct SickParticle {
    let id = UUID()
    var position: CGPoint = CGPoint(x: CGFloat.random(in: 150...250), y: 150)
    var opacity: Double = 0.6
    var scale: CGFloat = 1.0
    let size: CGFloat = CGFloat.random(in: 6...12)
}

// MARK: - Color Extensions

extension Color {
    static func warmPastel(hue: Double, saturation: Double, brightness: Double) -> Color {
        // Ensure hue stays in warm range (0.0-0.3 for warm colors)
        let warmHue = hue.truncatingRemainder(dividingBy: 0.3)
        return Color(hue: warmHue, saturation: saturation, brightness: brightness)
    }
}

// MARK: - Preview

#Preview {
    ParallaxSceneView(
        emotion: .happy,
        animationType: .idle,
        tempo: .normal
    )
    .frame(height: 400)
}