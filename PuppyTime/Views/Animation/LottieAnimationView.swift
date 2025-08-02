import SwiftUI
import Lottie

/// Enhanced Lottie animation view for the puppy with bone-based rigging
struct LottieAnimationView: UIViewRepresentable {
    let animationName: String
    let loopMode: LottieLoopMode
    let speed: CGFloat
    let contentMode: UIView.ContentMode
    @Binding var isPlaying: Bool
    
    private let animationView = LottieAnimationView()
    
    init(
        animationName: String,
        loopMode: LottieLoopMode = .loop,
        speed: CGFloat = 1.0,
        contentMode: UIView.ContentMode = .scaleAspectFit,
        isPlaying: Binding<Bool> = .constant(true)
    ) {
        self.animationName = animationName
        self.loopMode = loopMode
        self.speed = speed
        self.contentMode = contentMode
        self._isPlaying = isPlaying
    }
    
    func makeUIView(context: Context) -> UIView {
        let containerView = UIView()
        
        // Configure animation view
        animationView.animation = LottieAnimation.named(animationName)
        animationView.loopMode = loopMode
        animationView.animationSpeed = speed
        animationView.contentMode = contentMode
        animationView.backgroundBehavior = .pauseAndRestore
        
        // Add to container
        containerView.addSubview(animationView)
        animationView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            animationView.topAnchor.constraint(equalTo: containerView.topAnchor),
            animationView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            animationView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            animationView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
        
        return containerView
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        // Update animation if name changed
        if animationView.animation?.name != animationName {
            animationView.animation = LottieAnimation.named(animationName)
        }
        
        // Update loop mode and speed
        animationView.loopMode = loopMode
        animationView.animationSpeed = speed
        
        // Control playback
        if isPlaying && !animationView.isAnimationPlaying {
            animationView.play()
        } else if !isPlaying && animationView.isAnimationPlaying {
            animationView.pause()
        }
    }
}

/// Enhanced puppy animation view with state-based animations
struct EnhancedPuppyAnimationView: View {
    let emotion: PuppyEmotion
    let animationType: PuppyAnimationType
    let tempo: AnimationTempo
    @Binding var isPlaying: Bool
    
    // Animation states for smooth transitions
    @State private var currentAnimationName: String = ""
    @State private var animationSpeed: CGFloat = 1.0
    @State private var shouldLoop: Bool = true
    
    var body: some View {
        ZStack {
            // Main puppy animation
            LottieAnimationView(
                animationName: currentAnimationName,
                loopMode: shouldLoop ? .loop : .playOnce,
                speed: animationSpeed,
                isPlaying: $isPlaying
            )
            .onAppear {
                updateAnimation()
            }
            .onChange(of: emotion) { _, _ in
                updateAnimation()
            }
            .onChange(of: animationType) { _, _ in
                updateAnimation()
            }
            .onChange(of: tempo) { _, _ in
                updateAnimationSpeed()
            }
        }
    }
    
    private func updateAnimation() {
        let newAnimationName = getAnimationName()
        if newAnimationName != currentAnimationName {
            currentAnimationName = newAnimationName
        }
        updateAnimationSpeed()
        updateLoopMode()
    }
    
    private func getAnimationName() -> String {
        switch animationType {
        case .idle:
            return "puppy_idle_\(emotion.rawValue)"
        case .happy:
            return "puppy_happy_\(emotion.rawValue)"
        case .eating:
            return "puppy_eating_\(emotion.rawValue)"
        case .playing:
            return "puppy_playing_\(emotion.rawValue)"
        case .sleeping:
            return "puppy_sleeping_\(emotion.rawValue)"
        case .tailWag:
            return "puppy_tail_wag_\(emotion.rawValue)"
        case .transition(let fromEmotion, let toEmotion):
            return "puppy_transition_\(fromEmotion.rawValue)_to_\(toEmotion.rawValue)"
        case .trick(let trickType):
            return "puppy_trick_\(trickType.rawValue)"
        case .reaction(let reactionType):
            return "puppy_reaction_\(reactionType.rawValue)"
        }
    }
    
    private func updateAnimationSpeed() {
        switch tempo {
        case .idle:
            animationSpeed = 0.5 // 1 Hz equivalent (slow breathing)
        case .normal:
            animationSpeed = 1.0
        case .victory:
            animationSpeed = 1.5 // 2 Hz equivalent
        case .negative:
            animationSpeed = 0.25 // Half-speed for sadness
        case .excited:
            animationSpeed = 2.0
        }
    }
    
    private func updateLoopMode() {
        switch animationType {
        case .idle, .sleeping, .tailWag:
            shouldLoop = true
        case .transition, .trick, .reaction:
            shouldLoop = false
        case .eating, .playing, .happy:
            shouldLoop = true
        }
    }
}

/// Animation types for different puppy behaviors
enum PuppyAnimationType: Equatable {
    case idle
    case happy
    case eating
    case playing
    case sleeping
    case tailWag
    case transition(from: PuppyEmotion, to: PuppyEmotion)
    case trick(TrickType)
    case reaction(ReactionType)
}

/// Animation tempo for different states
enum AnimationTempo {
    case idle       // 1 Hz (slow breathing)
    case normal     // Standard speed
    case victory    // 2 Hz
    case negative   // Half-speed for sadness
    case excited    // Fast movements
}

/// Trick types for streak rewards
enum TrickType: String, CaseIterable {
    case spin = "spin"
    case highFive = "high_five"
    case roll = "roll"
    case jump = "jump"
    case dance = "dance"
    case bow = "bow"
}

/// Reaction types for real-time feedback
enum ReactionType: String, CaseIterable {
    case kibbleDrop = "kibble_drop"
    case toyShatter = "toy_shatter"
    case celebration = "celebration"
    case disappointment = "disappointment"
    case surprise = "surprise"
    case contentment = "contentment"
}

/// Animation configuration for different scenarios
struct AnimationConfig {
    let animationType: PuppyAnimationType
    let tempo: AnimationTempo
    let duration: TimeInterval?
    let completion: (() -> Void)?
    
    init(
        animationType: PuppyAnimationType,
        tempo: AnimationTempo = .normal,
        duration: TimeInterval? = nil,
        completion: (() -> Void)? = nil
    ) {
        self.animationType = animationType
        self.tempo = tempo
        self.duration = duration
        self.completion = completion
    }
}

// MARK: - Preview

#Preview {
    EnhancedPuppyAnimationView(
        emotion: .happy,
        animationType: .idle,
        tempo: .normal,
        isPlaying: .constant(true)
    )
    .frame(width: 200, height: 200)
}