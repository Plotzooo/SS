import SwiftUI
import SpriteKit

// MARK: - Game Scene
class LetterCannonScene: SKScene, SKPhysicsContactDelegate {
    
    // Game elements
    var cannon: SKSpriteNode!
    var cannonDirection: CGFloat = 1
    var cannonSpeed: CGFloat = 100
    
    var letters: [LetterNode] = []
    var scoreLabel: SKLabelNode!
    var wordLabel: SKLabelNode!
    var imageLabel: SKLabelNode!
    var shootButton: SKSpriteNode!
    
    var score: Int = 0 {
        didSet {
            scoreLabel.text = "⭐ \(score)"
        }
    }
    
    // Game data
    struct Level {
        let image: String
        let word: String
        let missing: Character
        let missingIndex: Int
    }
    
    let levels: [Level] = [
        Level(image: "🍎", word: "APPLE", missing: "P", missingIndex: 1),
        Level(image: "🐱", word: "CAT", missing: "A", missingIndex: 1),
        Level(image: "🌞", word: "SUN", missing: "U", missingIndex: 1),
        Level(image: "🚗", word: "CAR", missing: "R", missingIndex: 2),
        Level(image: "🏠", word: "HOME", missing: "O", missingIndex: 1)
    ]
    
    var currentLevel: Int = 0
    
    // Physics categories
    let projectileCategory: UInt32 = 0x1 << 0
    let letterCategory: UInt32 = 0x1 << 1
    
    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.53, green: 0.81, blue: 0.92, alpha: 1.0)
        physicsWorld.contactDelegate = self
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8)
        
        setupGame()
    }
    
    func setupGame() {
        removeAllChildren()
        letters.removeAll()
        
        // Ground
        let ground = SKSpriteNode(color: .green, size: CGSize(width: size.width, height: 100))
        ground.position = CGPoint(x: size.width / 2, y: 50)
        addChild(ground)
        
        // Score label
        scoreLabel = SKLabelNode(fontNamed: "Arial-BoldMT")
        scoreLabel.fontSize = 40
        scoreLabel.position = CGPoint(x: size.width - 100, y: size.height - 60)
        scoreLabel.text = "⭐ \(score)"
        addChild(scoreLabel)
        
        // Image and word
        let level = levels[currentLevel]
        
        imageLabel = SKLabelNode(text: level.image)
        imageLabel.fontSize = 100
        imageLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.6)
        addChild(imageLabel)
        
        let displayWord = createDisplayWord(level)
        wordLabel = SKLabelNode(fontNamed: "Arial-BoldMT")
        wordLabel.fontSize = 60
        wordLabel.text = displayWord
        wordLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.5)
        addChild(wordLabel)
        
        // Setup letters
        setupLetters(correctLetter: level.missing)
        
        // Cannon
        setupCannon()
        
        // Shoot button
        setupShootButton()
    }
    
    func createDisplayWord(_ level: Level) -> String {
        var chars = Array(level.word)
        chars[level.missingIndex] = "_"
        return String(chars)
    }
    
    func setupLetters(correctLetter: Character) {
        let wrongLetters = ["B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"]
            .filter { $0.first != correctLetter }
            .shuffled()
            .prefix(5)
        
        var allLetters = Array(wrongLetters) + [String(correctLetter)]
        allLetters.shuffle()
        
        let spacing = size.width / CGFloat(allLetters.count + 1)
        
        for (index, letter) in allLetters.enumerated() {
            let letterNode = LetterNode(letter: letter, isCorrect: letter == String(correctLetter))
            letterNode.position = CGPoint(x: spacing * CGFloat(index + 1), y: size.height - 150)
            addChild(letterNode)
            letters.append(letterNode)
        }
    }
    
    func setupCannon() {
        cannon = SKSpriteNode(color: .darkGray, size: CGSize(width: 60, height: 30))
        cannon.position = CGPoint(x: size.width / 2, y: 120)
        
        // Cannon barrel
        let barrel = SKSpriteNode(color: .gray, size: CGSize(width: 80, height: 20))
        barrel.position = CGPoint(x: 20, y: 10)
        barrel.zRotation = -.pi / 3
        barrel.name = "barrel"
        cannon.addChild(barrel)
        
        addChild(cannon)
    }
    
    func setupShootButton() {
        shootButton = SKSpriteNode(color: .red, size: CGSize(width: 120, height: 120))
        shootButton.position = CGPoint(x: size.width - 100, y: 150)
        shootButton.name = "shootButton"
        
        let fireLabel = SKLabelNode(text: "🔥")
        fireLabel.fontSize = 60
        fireLabel.verticalAlignmentMode = .center
        fireLabel.position = CGPoint(x: 0, y: 0)
        shootButton.addChild(fireLabel)
        
        addChild(shootButton)
    }
    
    override func update(_ currentTime: TimeInterval) {
        // Move cannon
        cannon.position.x += cannonDirection * cannonSpeed * 0.016
        
        if cannon.position.x > size.width - 50 || cannon.position.x < 50 {
            cannonDirection *= -1
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)
        
        if touchedNodes.contains(where: { $0.name == "shootButton" }) {
            shoot()
        }
    }
    
    func shoot() {
        let projectile = SKSpriteNode(color: .red, size: CGSize(width: 15, height: 15))
        projectile.position = cannon.position
        
        let angle: CGFloat = -.pi / 3
        let velocity: CGFloat = 800
        
        let vx = cos(angle) * velocity * cannonDirection
        let vy = sin(angle) * velocity
        
        projectile.physicsBody = SKPhysicsBody(circleOfRadius: 7.5)
        projectile.physicsBody?.categoryBitMask = projectileCategory
        projectile.physicsBody?.contactTestBitMask = letterCategory
        projectile.physicsBody?.collisionBitMask = 0
        projectile.physicsBody?.velocity = CGVector(dx: vx, dy: vy)
        projectile.physicsBody?.affectedByGravity = true
        projectile.physicsBody?.linearDamping = 0
        
        addChild(projectile)
        
        // Remove projectile after 5 seconds
        let removeAction = SKAction.sequence([
            SKAction.wait(forDuration: 5),
            SKAction.removeFromParent()
        ])
        projectile.run(removeAction)
    }
    
    func didBegin(_ contact: SKPhysicsContact) {
        let bodyA = contact.bodyA
        let bodyB = contact.bodyB
        
        if bodyA.categoryBitMask == projectileCategory || bodyB.categoryBitMask == projectileCategory {
            let projectile = bodyA.categoryBitMask == projectileCategory ? bodyA.node : bodyB.node
            let letter = bodyA.categoryBitMask == letterCategory ? bodyA.node : bodyB.node
            
            if let letterNode = letter as? LetterNode, let proj = projectile {
                projectile?.removeFromParent()
                handleLetterHit(letterNode)
            }
        }
    }
    
    func handleLetterHit(_ letterNode: LetterNode) {
        if letterNode.isCorrect {
            // Correct letter
            score += 10
            
            let scaleUp = SKAction.scale(to: 2.0, duration: 0.3)
            let fadeOut = SKAction.fadeOut(withDuration: 0.3)
            let remove = SKAction.removeFromParent()
            let sequence = SKAction.sequence([SKAction.group([scaleUp, fadeOut]), remove])
            
            letterNode.label.fontColor = .green
            letterNode.run(sequence)
            
            // Next level
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.nextLevel()
            }
        } else {
            // Wrong letter
            let fadeOut = SKAction.fadeOut(withDuration: 0.3)
            let remove = SKAction.removeFromParent()
            let sequence = SKAction.sequence([fadeOut, remove])
            
            letterNode.label.fontColor = .red
            letterNode.run(sequence)
        }
    }
    
    func nextLevel() {
        currentLevel += 1
        if currentLevel >= levels.count {
            showGameOver()
        } else {
            setupGame()
        }
    }
    
    func showGameOver() {
        removeAllChildren()
        
        let gameOverLabel = SKLabelNode(fontNamed: "Arial-BoldMT")
        gameOverLabel.fontSize = 80
        gameOverLabel.text = "🎉 You Won! 🎉"
        gameOverLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 + 100)
        addChild(gameOverLabel)
        
        let finalScoreLabel = SKLabelNode(fontNamed: "Arial-BoldMT")
        finalScoreLabel.fontSize = 50
        finalScoreLabel.text = "Score: \(score)"
        finalScoreLabel.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(finalScoreLabel)
        
        let playAgainButton = SKSpriteNode(color: .blue, size: CGSize(width: 300, height: 80))
        playAgainButton.position = CGPoint(x: size.width / 2, y: size.height / 2 - 100)
        playAgainButton.name = "playAgain"
        
        let buttonLabel = SKLabelNode(fontNamed: "Arial-BoldMT")
        buttonLabel.fontSize = 40
        buttonLabel.text = "Play Again"
        buttonLabel.fontColor = .white
        buttonLabel.verticalAlignmentMode = .center
        addChild(playAgainButton)
        playAgainButton.addChild(buttonLabel)
    }
}

// MARK: - Letter Node
class LetterNode: SKNode {
    let letter: String
    let isCorrect: Bool
    let label: SKLabelNode
    
    init(letter: String, isCorrect: Bool) {
        self.letter = letter
        self.isCorrect = isCorrect
        self.label = SKLabelNode(fontNamed: "Arial-BoldMT")
        
        super.init()
        
        // Background circle
        let circle = SKShapeNode(circleOfRadius: 40)
        circle.fillColor = .white
        circle.strokeColor = .blue
        circle.lineWidth = 4
        addChild(circle)
        
        // Letter label
        label.fontSize = 50
        label.text = letter
        label.fontColor = .blue
        label.verticalAlignmentMode = .center
        addChild(label)
        
        // Physics body
        physicsBody = SKPhysicsBody(circleOfRadius: 40)
        physicsBody?.categoryBitMask = 0x1 << 1
        physicsBody?.contactTestBitMask = 0x1 << 0
        physicsBody?.collisionBitMask = 0
        physicsBody?.isDynamic = false
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - SwiftUI View
struct LetterCannonGameView: View {
    var scene: SKScene {
        let scene = LetterCannonScene()
        scene.scaleMode = .aspectFill
        return scene
    }
    
    var body: some View {
        ZStack {
            SpriteView(scene: scene)
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                Text("Tap 🔥 to shoot when the cannon is lined up!")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .padding()
                    .background(Color.white.opacity(0.8))
                    .cornerRadius(15)
                    .padding(.bottom, 20)
            }
        }
    }
}

// MARK: - Preview
struct LetterCannonGameView_Previews: PreviewProvider {
    static var previews: some View {
        LetterCannonGameView()
    }
}
