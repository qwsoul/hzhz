import SwiftUI
import UIKit

@main
struct CyberLabApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                PlasmaView().tabItem { Label("3D Плазма", systemImage: "sparkles") }
                GameView().tabItem { Label("Аркада", systemImage: "gamecontroller.fill") }
            }
            .accentColor(.cyan)
            .preferredColorScheme(.dark)
        }
    }
}

struct PlasmaView: View {
    @State private var touch = CGPoint(x: 200, y: 400)
    @State private var pal = 0
    @State private var saved = false
    let pals: [[Color]] = [[.cyan, .purple, .blue, .pink], [.green, .mint, .teal, .yellow], [.orange, .red, .pink, .purple]]
    
    var body: some View {
        GeometryReader { g in
            ZStack {
                TimelineView(.animation) { tl in
                    Canvas { ctx, sz in draw(ctx: ctx, sz: sz, t: tl.date.timeIntervalSinceReferenceDate) }
                }
                .ignoresSafeArea()
                .gesture(DragGesture(minimumDistance: 0).onChanged { touch = $0.location })
                
                VStack {
                    HStack {
                        Text("🌌 PLASMA LAB").font(.system(.headline, design: .monospaced)).padding(8).background(Color.black.opacity(0.6)).cornerRadius(10)
                        Spacer()
                        Button("ЦВЕТ") {
                            pal = (pal + 1) % pals.count
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        }
                        .font(.system(.caption, design: .monospaced)).bold().padding(10).background(Color.black.opacity(0.6)).cornerRadius(10)
                    }
                    .padding(.horizontal).padding(.top, 50)
                    Spacer()
                    Button(action: { savePhoto(sz: g.size) }) {
                        Label("СОХРАНИТЬ В ФОТО", systemImage: "arrow.down.to.line")
                            .font(.system(.subheadline, design: .monospaced)).bold().foregroundColor(.black)
                            .padding().frame(maxWidth: .infinity).background(Color.cyan).cornerRadius(14)
                    }
                    .padding(.horizontal, 24).padding(.bottom, 30)
                }
            }
        }
        .alert("Сохранено в Фото!", isPresented: $saved) { Button("Ок", role: .cancel) {} }
    }
    
    func draw(ctx: GraphicsContext, sz: CGSize, t: Double) {
        ctx.fill(Path(CGRect(origin: .zero, size: sz)), with: .color(.black))
        for i in 0..<12 {
            let a = t * 1.4 + (Double(i) / 12.0) * .pi * 2
            let r = 70.0 + sin(t * 2 + Double(i)) * 35.0
            let cx = sz.width / 2 + cos(a) * (sz.width * 0.25) + (touch.x - sz.width / 2) * 0.3
            let cy = sz.height / 2 + sin(a * 1.3) * (sz.height * 0.22) + (touch.y - sz.height / 2) * 0.3
            let rect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: rect), with: .radialGradient(Gradient(colors: [pals[pal][i % 4].opacity(0.55), .clear]), center: CGPoint(x: cx, y: cy), startRadius: 5, endRadius: r))
        }
    }
    
    func savePhoto(sz: CGSize) {
        let img = UIGraphicsImageRenderer(size: sz).image { c in
            UIColor.black.setFill(); c.fill(CGRect(origin: .zero, size: sz))
            let cols = pals[pal].map { UIColor($0) }
            let t = Date().timeIntervalSinceReferenceDate
            for i in 0..<12 {
                let a = t * 1.4 + (Double(i) / 12.0) * .pi * 2
                let r = CGFloat(70.0 + sin(t * 2 + Double(i)) * 35.0)
                let cx = sz.width / 2 + CGFloat(cos(a)) * (sz.width * 0.25) + (touch.x - sz.width / 2) * 0.3
                let cy = sz.height / 2 + CGFloat(sin(a * 1.3)) * (sz.height * 0.22) + (touch.y - sz.height / 2) * 0.3
                cols[i % 4].withAlphaComponent(0.35).setFill()
                c.cgContext.fillEllipse(in: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
            }
        }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        saved = true
    }
}
struct Obj: Identifiable { let id = UUID(); var x: CGFloat; var y: CGFloat; var s: CGFloat = 35; var v: CGFloat = 5 }

struct GameView: View {
    @State private var px: CGFloat = 180
    @State private var enemies: [Obj] = []
    @State private var lasers: [Obj] = []
    @State private var score = 0
    @State private var best = 0
    @State private var play = false
    @State private var over = false
    @State private var tick = 0
    
    var body: some View {
        GeometryReader { g in
            TimelineView(.periodic(from: .now, by: 0.02)) { tl in
                ZStack {
                    Color.black.ignoresSafeArea()
                    ForEach(lasers) { l in Capsule().fill(Color.cyan).frame(width: 4, height: 18).position(x: l.x, y: l.y) }
                    ForEach(enemies) { e in RoundedRectangle(cornerRadius: 6).stroke(Color.pink, lineWidth: 3).background(Color.pink.opacity(0.25)).frame(width: e.s, height: e.s).rotationEffect(.degrees(Double(e.y))).position(x: e.x, y: e.y) }
                    Image(systemName: "paperplane.fill").font(.system(size: 36)).foregroundColor(.green).rotationEffect(.degrees(-45)).position(x: px, y: max(100, g.size.height - 90))
                    
                    VStack {
                        HStack { Text("SCORE: \(score)"); Spacer(); Text("BEST: \(best)") }
                            .font(.system(.headline, design: .monospaced)).foregroundColor(.cyan).padding(.horizontal, 24).padding(.top, 55)
                        Spacer()
                    }
                    
                    if !play {
                        VStack(spacing: 16) {
                            Text(over ? "💥 GAME OVER" : "🚀 NEON BLASTER").font(.system(.title, design: .monospaced)).bold().foregroundColor(over ? .pink : .cyan)
                            if over { Text("Счет: \(score)").font(.system(.title3, design: .monospaced)).foregroundColor(.white) }
                            Button(over ? "ИГРАТЬ СНОВА" : "СТАРТ") {
                                px = g.size.width / 2; enemies.removeAll(); lasers.removeAll(); score = 0; over = false; play = true
                                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                            }
                            .font(.system(.headline, design: .monospaced)).bold().foregroundColor(.black).padding(.horizontal, 36).padding(.vertical, 14).background(Color.green).cornerRadius(12)
                        }
                        .padding(30).background(Color.white.opacity(0.1)).cornerRadius(20)
                    }
                }
                .onChange(of: tl.date) { _, _ in if play { step(g.size) } }
            }
            .gesture(DragGesture(minimumDistance: 0).onChanged { if play { px = min(max($0.location.x, 30), max(60, g.size.width - 30)) } })
        }
    }
    
    func step(_ sz: CGSize) {
        tick += 1
        if tick % 10 == 0 { lasers.append(Obj(x: px, y: sz.height - 115)) }
        if tick % max(12, 32 - score / 5) == 0 {
            enemies.append(Obj(x: CGFloat.random(in: 30...max(60, sz.width - 30)), y: -30, s: CGFloat.random(in: 28...48), v: CGFloat.random(in: 3.5...6.5) + CGFloat(score) * 0.04))
        }
        for i in lasers.indices { lasers[i].y -= 12 }; lasers.removeAll { $0.y < -20 }
        for i in enemies.indices { enemies[i].y += enemies[i].v }
        
        var hitL: Set<UUID> = [], hitE: Set<UUID> = []
        for l in lasers {
            for e in enemies where abs(l.x - e.x) < e.s / 2 + 6 && abs(l.y - e.y) < e.s / 2 + 10 {
                hitL.insert(l.id); hitE.insert(e.id); score += 1; if score > best { best = score }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
        }
        lasers.removeAll { hitL.contains($0.id) }; enemies.removeAll { hitE.contains($0.id) }
        
        let py = max(100, sz.height - 90)
        for e in enemies where abs(px - e.x) < e.s / 2 + 14 && abs(py - e.y) < e.s / 2 + 14 {
            play = false; over = true; UINotificationFeedbackGenerator().notificationOccurred(.error); return
        }
        enemies.removeAll { $0.y > sz.height + 40 }
    }
}
