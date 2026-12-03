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
