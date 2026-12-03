import SwiftUI
import UIKit

@main
struct CyberLabApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .preferredColorScheme(.dark)
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            ShaderWallpaperView()
                .tabItem {
                    Label("3D Плазма", systemImage: "sparkles")
                }
            
            NeonGameView()
                .tabItem {
                    Label("Аркада", systemImage: "gamecontroller.fill")
                }
        }
        .accentColor(.cyan)
    }
}

struct ShaderWallpaperView: View {
    @State private var touchPoint: CGPoint = CGPoint(x: 200, y: 400)
    @State private var paletteIndex = 0
    @State private var savedAlert = false
    
    let palettes: [[Color]] = [
        [.cyan, .purple, .blue, .pink],
        [.green, .mint, .teal, .yellow],
        [.orange, .red, .pink, .purple]
    ]
    let paletteNames = ["Киберпанк", "Матрица", "Лава"]
    
    var body: some View {
        ZStack {
            TimelineView(.animation) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate
                Canvas { context, size in
                    drawPlasma(context: context, size: size, time: time, touch: touchPoint, colors: palettes[paletteIndex])
                }
            }
            .ignoresSafeArea()
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        touchPoint = value.location
                    }
            )
            
            VStack {
                HStack {
                    Text("🌌 PLASMA LAB")
                        .font(.system(.headline, design: .monospaced))
                        .padding(8)
                        .background(Color.black.opacity(0.6))
                        .cornerRadius(10)
                    
                    Spacer()
                    
                    Button(action: {
                        paletteIndex = (paletteIndex + 1) % palettes.count
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }) {
                        Text(paletteNames[paletteIndex])
                            .font(.system(.caption, design: .monospaced))
                            .bold()
                            .padding(10)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 50)
                
                Spacer()
                
                Button(action: saveWallpaper) {
                    HStack {
                        Image(systemName: "arrow.down.to.line")
                        Text("СОХРАНИТЬ В ФОТО")
                    }
                    .font(.system(.subheadline, design: .monospaced))
                    .bold()
                    .foregroundColor(.black)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.cyan)
                    .cornerRadius(14)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }
        }
        .alert("Готово!", isPresented: $savedAlert) {
            Button("Ок", role: .cancel) {}
        } message: {
            Text("Обои успешно сохранены в галерею Фото!")
        }
    }
    func drawPlasma(context: GraphicsContext, size: CGSize, time: Double, touch: CGPoint, colors: [Color]) {
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.black))
        
        for i in 0..<12 {
            let progress = Double(i) / 12.0
            let angle = time * 1.4 + progress * .pi * 2
            let radius = 70.0 + sin(time * 2 + Double(i)) * 35.0
            
            let centerX = size.width / 2 + cos(angle) * (size.width * 0.25) + (touch.x - size.width / 2) * 0.3
            let centerY = size.height / 2 + sin(angle * 1.3) * (size.height * 0.22) + (touch.y - size.height / 2) * 0.3
            
            let rect = CGRect(x: centerX - radius, y: centerY - radius, width: radius * 2, height: radius * 2)
            let gradient = Gradient(colors: [colors[i % colors.count].opacity(0.55), .clear])
            
            context.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(gradient, center: CGPoint(x: centerX, y: centerY), startRadius: 5, endRadius: radius)
            )
        }
    }
    
    func saveWallpaper() {
        let size = UIScreen.main.bounds.size
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            UIColor.black.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            let colors = palettes[paletteIndex].map { UIColor($0) }
            let time = Date().timeIntervalSinceReferenceDate
            
            for i in 0..<12 {
                let progress = Double(i) / 12.0
                let angle = time * 1.4 + progress * .pi * 2
                let radius = CGFloat(70.0 + sin(time * 2 + Double(i)) * 35.0)
                let centerX = size.width / 2 + CGFloat(cos(angle)) * (size.width * 0.25) + (touchPoint.x - size.width / 2) * 0.3
                let centerY = size.height / 2 + CGFloat(sin(angle * 1.3)) * (size.height * 0.22) + (touchPoint.y - size.height / 2) * 0.3
                
                colors[i % colors.count].withAlphaComponent(0.35).setFill()
                ctx.cgContext.fillEllipse(in: CGRect(x: centerX - radius, y: centerY - radius, width: radius * 2, height: radius * 2))
            }
        }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        savedAlert = true
    }
}

struct Enemy: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speed: CGFloat
}

struct Laser: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
}

struct NeonGameView: View {
    @State private var playerX: CGFloat = 180
    @State private var enemies: [Enemy] = []
    @State private var lasers: [Laser] = []
    @State private var score = 0
    @State private var highScore = 0
    @State private var isPlaying = false
    @State private var isGameOver = false
    @State private var tickCount = 0
    
    let timer = Timer.publish(every: 0.02, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()
                
                ForEach(lasers) { laser in
                    Capsule()
                        .fill(Color.cyan)
                        .frame(width: 4, height: 18)
                        .position(x: laser.x, y: laser.y)
                }
                
                ForEach(enemies) { enemy in
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.pink, lineWidth: 3)
                        .background(Color.pink.opacity(0.25))
                        .frame(width: enemy.size, height: enemy.size)
                        .rotationEffect(.degrees(Double(enemy.y)))
                        .position(x: enemy.x, y: enemy.y)
                }
                
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.green)
                    .rotationEffect(.degrees(-45))
                    .position(x: playerX, y: max(100, geo.size.height - 90))
                
                VStack {
                    HStack {
                        Text("SCORE: \(score)")
                        Spacer()
                        Text("BEST: \(highScore)")
                    }
                    .font(.system(.headline, design: .monospaced))
                    .foregroundColor(.cyan)
                    .padding(.horizontal, 24)
                    .padding(.top, 55)
                    Spacer()
                }
                if !isPlaying {
                    VStack(spacing: 16) {
                        Text(isGameOver ? "💥 GAME OVER" : "🚀 NEON BLASTER")
                            .font(.system(.title, design: .monospaced))
                            .bold()
                            .foregroundColor(isGameOver ? .pink : .cyan)
                        
                        if isGameOver {
                            Text("Счет: \(score)")
                                .font(.system(.title3, design: .monospaced))
                                .foregroundColor(.white)
                        }
                        
                        Button(action: { startGame(width: geo.size.width) }) {
                            Text(isGameOver ? "ИГРАТЬ СНОВА" : "СТАРТ")
                                .font(.system(.headline, design: .monospaced))
                                .bold()
                                .foregroundColor(.black)
                                .padding(.horizontal, 36)
                                .padding(.vertical, 14)
                                .background(Color.green)
                                .cornerRadius(12)
                        }
                    }
                    .padding(30)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(20)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if isPlaying {
                            playerX = min(max(value.location.x, 30), max(60, geo.size.width - 30))
                        }
                    }
            )
            .onReceive(timer) { _ in
                if isPlaying {
                    updateGame(size: geo.size)
                }
            }
        }
    }
    
    func startGame(width: CGFloat) {
        playerX = width / 2
        enemies.removeAll()
        lasers.removeAll()
        score = 0
        isGameOver = false
        isPlaying = true
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }
    
    func updateGame(size: CGSize) {
        tickCount += 1
        let safeWidth = max(100, size.width)
        
        if tickCount % 10 == 0 {
            lasers.append(Laser(x: playerX, y: size.height - 115))
        }
        
        let spawnRate = max(12, 32 - score / 5)
        if tickCount % spawnRate == 0 {
            let randomX = CGFloat.random(in: 30...(safeWidth - 30))
            let enemySize = CGFloat.random(in: 28...48)
            let speed = CGFloat.random(in: 3.5...6.5) + CGFloat(score) * 0.04
            enemies.append(Enemy(x: randomX, y: -30, size: enemySize, speed: speed))
        }
        
        for i in lasers.indices {
            lasers[i].y -= 12
        }
        lasers.removeAll { $0.y < -20 }
        
        for i in enemies.indices {
            enemies[i].y += enemies[i].speed
        }
        
        var hitLasers: Set<UUID> = []
        var destroyedEnemies: Set<UUID> = []
        
        for laser in lasers {
            for enemy in enemies {
                if abs(laser.x - enemy.x) < enemy.size / 2 + 6 && abs(laser.y - enemy.y) < enemy.size / 2 + 10 {
                    hitLasers.insert(laser.id)
                    destroyedEnemies.insert(enemy.id)
                    score += 1
                    if score > highScore { highScore = score }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
            }
        }
        
        lasers.removeAll { hitLasers.contains($0.id) }
        enemies.removeAll { destroyedEnemies.contains($0.id) }
        
        let playerY = max(100, size.height - 90)
        for enemy in enemies {
            if abs(playerX - enemy.x) < enemy.size / 2 + 14 && abs(playerY - enemy.y) < enemy.size / 2 + 14 {
                isPlaying = false
                isGameOver = true
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                return
            }
        }
        
        enemies.removeAll { $0.y > size.height + 40 }
    }
}
