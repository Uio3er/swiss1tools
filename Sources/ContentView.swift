import SwiftUI

struct ContentView: View {
    @State private var st = SwissBridge.fetchDeviceStatus()
    @State private var tab = "NetPulse"
    @State private var accent: Color = .blue
    @State private var colorName = "Black"
    @State private var showAll = true
    @State private var modal: String?
    @State private var code = ""
    @State private var keyColor: Color = .blue
    @State private var square = false
    @State private var c1: Color = .purple
    @State private var c2: Color = .blue
    @State private var saved = false
    @State private var cacheMsg = ""
    @State private var benchMs = 0.0
    @State private var busy = false

    let timer = Timer.publish(every: 2.0, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "iphone").font(.largeTitle).foregroundColor(accent)
                        VStack(alignment: .leading) {
                            Text("\(st.marketingName) \(colorName)").font(.headline)
                            Text("iOS \(st.osVersion) · \(st.modelCode)").font(.caption).foregroundColor(.secondary)
                        }
                    }
                    Picker("Цвет", selection: $colorName) { Text("Black").tag("Black"); Text("Titanium").tag("Titanium") }
                    Picker("Акцент", selection: $accent) { Text("Синий").tag(Color.blue); Text("Фиолетовый").tag(Color.purple); Text("Зелёный").tag(Color.green) }
                } header: { Text("SwissTool · by Uio3er") }

                Section("Профиль") {
                    Picker("Режим", selection: $tab) {
                        Text("Net").tag("NetPulse"); Text("CPU").tag("CoreBench"); Text("APFS").tag("DiskGuard"); Text("UI").tag("VisualLab")
                    }.pickerStyle(.segmented)
                    Toggle("Все 5 модулей", isOn: $showAll).tint(.green)
                }

                if showAll || tab == "NetPulse" {
                    Section("Сеть & Туннель (C)") {
                        HStack { Text("Wi-Fi (en0)"); Spacer(); Text(st.wifiIP).foregroundColor(st.wifiConnected ? .green : .secondary) }
                        HStack { Text("VPN (\(st.tunnelInterface))"); Spacer(); Text(st.tunnelIP).foregroundColor(st.tunnelActive ? .green : .secondary) }
                    }
                }

                if showAll || tab == "VisualLab" {
                    Section("Дизайн (SwiftUI)") {
                        Button("Темы код-пароля") { modal = "pass" }
                        Button("Градиентные обои") { modal = "wall" }
                    }
                }

                if showAll || tab == "DiskGuard" {
                    Section("Хранилище APFS (ObjC)") {
                        HStack { Text("Свободно"); Spacer(); Text(String(format: "%.1f / %.0f ГБ", st.diskFreeGB, st.diskTotalGB)).foregroundColor(.green) }
                        Button("Очистить кэш (\(st.cacheSizeBytes / 1024) КБ)") {
                            let left = SwissBridge.clearTemporaryCache()
                            st = SwissBridge.fetchDeviceStatus()
                            cacheMsg = "Остаток: \(left) Б"
                        }.foregroundColor(.pink)
                        if !cacheMsg.isEmpty { Text(cacheMsg).font(.caption).foregroundColor(.green) }
                    }
                }

                if showAll || tab == "CoreBench" {
                    Section("Ядро & Тест (C)") {
                        HStack { Text("RAM"); Spacer(); Text(String(format: "%.0f / %.0f МБ", st.ramUsedMB, st.ramTotalMB)) }
                        Button(busy ? "Тест 20M..." : "C-тест CPU (\(st.cpuCores) яд.)") {
                            busy = true
                            Task.detached { let r = SwissBridge.runCPUBenchmark(); await MainActor.run { benchMs = r; busy = false } }
                        }.disabled(busy)
                        if benchMs > 0 { HStack { Text("Результат"); Spacer(); Text(String(format: "%.1f мс", benchMs)).bold().foregroundColor(.orange) } }
                    }
                }
            }
            .navigationTitle("SwissTool")
            .onReceive(timer) { _ in st = SwissBridge.fetchDeviceStatus() }
            .sheet(isPresented: Binding(get: { modal != nil }, set: { if !$0 { modal = nil } })) {
                NavigationView {
                    VStack(spacing: 16) {
                        if modal == "pass" {
                            HStack { ForEach(0..<4, id: \.self) { Circle().fill($0 < code.count ? keyColor : Color.gray.opacity(0.3)).frame(width: 14, height: 14) } }
                            LazyVGrid(columns: [GridItem(), GridItem(), GridItem()], spacing: 10) {
                                ForEach(["1","2","3","4","5","6","7","8","9","C","0","⌫"], id: \.self) { k in
                                    Button(k) {
                                        if k == "C" { code = "" } else if k == "⌫" { _ = code.popLast() } else if code.count < 4 { code += k }
                                    }.frame(width: 60, height: 60).background(keyColor.opacity(0.25)).foregroundColor(.white).cornerRadius(square ? 12 : 30)
                                }
                            }.padding(.horizontal, 40)
                            ColorPicker("Цвет кнопок", selection: $keyColor).padding(.horizontal)
                            Toggle("Квадратные кнопки", isOn: $square).padding(.horizontal)
                        } else {
                            LinearGradient(colors: [c1, c2, .black], startPoint: .topLeading, endPoint: .bottomTrailing).frame(height: 260).cornerRadius(20).padding(.horizontal)
                            ColorPicker("Цвет 1", selection: $c1).padding(.horizontal)
                            ColorPicker("Цвет 2", selection: $c2).padding(.horizontal)
                            Button("Сохранить в Фото") {
                                let img = UIGraphicsImageRenderer(size: CGSize(width: 1170, height: 2532)).image { ctx in
                                    UIColor(c1).setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 1170, height: 1266))
                                    UIColor(c2).setFill(); ctx.fill(CGRect(x: 0, y: 1266, width: 1170, height: 1266))
                                }
                                SwissBridge.saveImageToPhotos(img); saved = true
                            }.buttonStyle(.borderedProminent).tint(.purple)
                            .alert("Сохранено в Фото!", isPresented: $saved) { Button("Ок", role: .cancel) {} }
                        }
                        Spacer()
                    }.padding(.top).navigationTitle("SwissTool").navigationBarTitleDisplayMode(.inline)
                    .toolbar { Button("Готово") { modal = nil } }
                }
            }
        }
    }
}
