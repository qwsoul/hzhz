import SwiftUI
import UIKit

@main
struct USBFlexApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var batteryState: UIDevice.BatteryState = .unknown
    @State private var batteryLevel: Float = 0.0
    @State private var isScanning = false
    @State private var logText = "ОЖИДАНИЕ ПОДКЛЮЧЕНИЯ ПОРТА..."
    
    var isConnected: Bool {
        batteryState == .charging || batteryState == .full
    }
    
    var body: some View {
        ZStack {
            (isConnected ? Color.green.opacity(0.2) : Color.black)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.3), value: isConnected)
            
            VStack(spacing: 25) {
                Text("⚡ USB / PORT SCANNER v1.0")
                    .font(.system(.headline, design: .monospaced))
                    .foregroundColor(.green)
                
                ZStack {
                    Circle()
                        .stroke(isConnected ? Color.green : Color.red, lineWidth: 4)
                        .frame(width: 180, height: 180)
                        .scaleEffect(isScanning ? 1.15 : 1.0)
                        .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: isScanning)
                    
                    VStack(spacing: 8) {
                        Image(systemName: isConnected ? "cable.connector" : "bolt.slash.fill")
                            .font(.system(size: 50))
                            .foregroundColor(isConnected ? .green : .red)
                        
                        Text(isConnected ? "КАБЕЛЬ АКТИВЕН" : "ПОРТ ПУСТ")
                            .font(.system(.subheadline, design: .monospaced))
                            .bold()
                            .foregroundColor(.white)
                    }
                }
                .padding(.vertical, 20)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("> СТАТУС: \(statusDescription())")
                    Text("> ЗАРЯД БАТАРЕИ: \(Int(max(0, batteryLevel) * 100))%")
                    Text("> ЛОГ: \(logText)")
                }
                .font(.system(.caption, design: .monospaced))
                .foregroundColor(.green)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.08))
                .cornerRadius(12)
                
                Button(action: {
                    triggerScan()
                }) {
                    Text(isScanning ? "СКАНИРОВАНИЕ..." : "ТЕСТ ВИБРО-ОТКЛИКА")
                        .font(.system(.body, design: .monospaced))
                        .bold()
                        .foregroundColor(.black)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
        .onAppear {
            UIDevice.current.isBatteryMonitoringEnabled = true
            updateState()
            NotificationCenter.default.addObserver(forName: UIDevice.batteryStateDidChangeNotification, object: nil, queue: .main) { _ in
                updateState()
            }
            NotificationCenter.default.addObserver(forName: UIDevice.batteryLevelDidChangeNotification, object: nil, queue: .main) { _ in
                updateState()
            }
        }
    }
    
    func updateState() {
        let oldConnected = isConnected
        batteryState = UIDevice.current.batteryState
        batteryLevel = UIDevice.current.batteryLevel
        
        if isConnected && !oldConnected {
            logText = "ОБНАРУЖЕНО ПОДКЛЮЧЕНИЕ ПО ПРОВОДУ!"
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        } else if !isConnected && oldConnected {
            logText = "КАБЕЛЬ ОТКЛЮЧЕН ОТ ПОРТА!"
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
    }
    
    func triggerScan() {
        isScanning.toggle()
        logText = isScanning ? "ОПРОС КОНТРОЛЛЕРА ПОРТА..." : "СКАНИРОВАНИЕ ЗАВЕРШЕНО"
        let impact = UIImpactFeedbackGenerator(style: .heavy)
        impact.impactOccurred()
    }
    
    func statusDescription() -> String {
        switch batteryState {
        case .charging: return "ИДЕТ ПИТАНИЕ / ПЕРЕДАЧА"
        case .full: return "ПОДКЛЮЧЕНО (100%)"
        case .unplugged: return "ОТКЛЮЧЕНО"
        default: return "ОПРЕДЕЛЕНИЕ..."
        }
    }
}
