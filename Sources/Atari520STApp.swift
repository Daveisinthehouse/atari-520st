import SwiftUI
import AppKit
import UniformTypeIdentifiers

@main
struct Atari520STApp: App {
    @StateObject private var machine = AtariMachine()
    var body: some Scene {
        WindowGroup {
            AtariWindow(machine: machine)
                .frame(minWidth: 760, minHeight: 540)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.titleBar)
        .commands {
            CommandMenu("Atari ST") {
                Button("Insert floppy…") { machine.insertDisk() }.keyboardShortcut("o", modifiers: .command)
                Button("Start Atari") { machine.start() }.keyboardShortcut(.return, modifiers: .command)
                Button("Stop Atari") { machine.stop() }
            }
        }
    }
}

@MainActor final class AtariMachine: ObservableObject {
    @Published var disk = ""
    @Published var status = "POWER OFF"
    @Published var message = "Insert an ST disk image, then switch on."
    @Published var running = false
    private var process: Process?

    func insertDisk() {
        let p = NSOpenPanel()
        p.title = "Insert Atari ST floppy image"
        p.allowedContentTypes = [.data]
        p.allowsMultipleSelection = false
        if p.runModal() == .OK, let url = p.url {
            disk = url.path
            message = "Disk inserted: " + url.lastPathComponent
        }
    }

    func start() {
        guard !running else { return }
        guard let engine = Bundle.main.url(forResource: "hatari", withExtension: nil, subdirectory: "Engine") else {
            status = "ENGINE MISSING"
            message = "This package is missing its bundled Hatari engine. Rebuild the complete release package."
            return
        }
        guard let tos = Bundle.main.url(forResource: "etos512k", withExtension: "img", subdirectory: "Firmware") else {
            status = "FIRMWARE MISSING"
            message = "Bundled EmuTOS firmware was not found."
            return
        }
        var args = ["--machine", "st", "--memsize", "0", "--cpuclock", "8", "--tos", tos.path]
        if !disk.isEmpty { args += ["--disk-a", disk] }
        let p = Process()
        p.executableURL = engine
        p.arguments = args
        p.standardOutput = Pipe()
        p.standardError = Pipe()
        p.terminationHandler = { [weak self] _ in
            Task { @MainActor in
                self?.running = false
                self?.status = "POWER OFF"
                self?.message = "Atari session ended."
                self?.process = nil
            }
        }
        do {
            try p.run()
            process = p
            running = true
            status = "POWER ON"
            message = "Atari ST is running in its emulation window."
        } catch {
            status = "START FAILED"
            message = error.localizedDescription
        }
    }

    func stop() {
        process?.terminate()
        process = nil
        running = false
        status = "POWER OFF"
        message = "Atari session stopped."
    }
}

struct AtariWindow: View {
    @ObservedObject var machine: AtariMachine
    private let ivory = Color(red: 0.88, green: 0.84, blue: 0.68)
    private let phosphor = Color(red: 0.55, green: 0.78, blue: 0.42)
    var body: some View {
        ZStack {
            Color(red: 0.10, green: 0.12, blue: 0.10).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text("ATARI").font(.system(size: 32, weight: .black, design: .rounded)).tracking(3)
                    Text("520ST").font(.system(size: 30, weight: .light, design: .monospaced))
                    Spacer()
                    Text("16-BIT PERSONAL COMPUTER").font(.system(size: 10, weight: .bold, design: .monospaced)).tracking(2).foregroundStyle(phosphor)
                }.foregroundStyle(ivory).padding(.horizontal, 28).padding(.top, 24).padding(.bottom, 18)
                Rectangle().fill(ivory.opacity(0.3)).frame(height: 1).padding(.horizontal, 28)
                ZStack {
                    RoundedRectangle(cornerRadius: 8).fill(Color(red: 0.23, green: 0.25, blue: 0.21))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(ivory.opacity(0.25), lineWidth: 2))
                    VStack(spacing: 0) {
                        HStack {
                            Text("ATARI ST COMPUTER SYSTEM")
                            Spacer()
                            Circle().fill(machine.running ? phosphor : Color.gray).frame(width: 7, height: 7)
                            Text(machine.running ? "POWER ON" : "STANDBY")
                        }.font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(ivory.opacity(0.8)).padding(14)
                        ZStack {
                            Color(red: 0.035, green: 0.11, blue: 0.06)
                            VStack(spacing: 13) {
                                Text("ATARI 520ST").font(.system(size: 28, weight: .bold, design: .monospaced))
                                Text(machine.status).font(.system(size: 12, weight: .bold, design: .monospaced))
                                Text(machine.message).font(.system(size: 10, design: .monospaced)).multilineTextAlignment(.center).lineLimit(3).foregroundStyle(ivory.opacity(0.8))
                            }.foregroundStyle(phosphor).padding(24)
                        }.overlay(Rectangle().stroke(.black.opacity(0.8), lineWidth: 5)).padding(.horizontal, 13).padding(.bottom, 13)
                    }
                }.frame(height: 250).padding(.horizontal, 28).padding(.top, 22)
                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 11) {
                        heading("FLOPPY DRIVE A:")
                        HStack {
                            Image(systemName: "opticaldiscdrive")
                            Text(machine.disk.isEmpty ? "NO DISK INSERTED" : URL(fileURLWithPath: machine.disk).lastPathComponent).lineLimit(1)
                        }.font(.system(size: 10, design: .monospaced)).foregroundStyle(ivory).padding(10).frame(maxWidth: .infinity, alignment: .leading).background(.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 4))
                        retroButton("INSERT FLOPPY…", action: machine.insertDisk)
                        Divider().overlay(ivory.opacity(0.2))
                        heading("SYSTEM ROM")
                        Text("EmuTOS included").font(.system(size: 10, design: .monospaced)).foregroundStyle(ivory)
                        HStack {
                            retroButton("POWER ON", primary: true, action: machine.start).disabled(machine.running)
                            retroButton("POWER OFF", action: machine.stop).disabled(!machine.running)
                        }
                    }.padding(16).frame(width: 330).background(ivory.opacity(0.07), in: RoundedRectangle(cornerRadius: 6))
                    VStack(alignment: .leading, spacing: 12) {
                        heading("SYSTEM CONFIGURATION")
                        spec("MODEL", "520ST")
                        spec("PROCESSOR", "68000 · 8 MHz")
                        spec("MEMORY", "512 KB")
                        spec("FIRMWARE", "EmuTOS")
                        spec("ENGINE", "Hatari")
                        Text("No separate installer or developer tools required.").font(.system(size: 10, design: .monospaced)).foregroundStyle(ivory.opacity(0.6)).fixedSize(horizontal: false, vertical: true)
                    }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(ivory.opacity(0.07), in: RoundedRectangle(cornerRadius: 6))
                }.padding(.horizontal, 28).padding(.top, 18)
                Spacer(minLength: 8)
                HStack {
                    Text("ATARI ST • CLASSIC 16-BIT COMPUTING")
                    Spacer()
                    Text("APPLE SILICON")
                }.font(.system(size: 8, weight: .medium, design: .monospaced)).foregroundStyle(ivory.opacity(0.4)).padding(20)
            }
        }.tint(phosphor)
    }
    private func heading(_ s: String) -> some View { Text(s).font(.system(size: 10, weight: .bold, design: .monospaced)).foregroundStyle(phosphor) }
    private func spec(_ k: String,_ v: String) -> some View {
        HStack { Text(k).foregroundStyle(ivory.opacity(0.5)); Spacer(); Text(v).foregroundStyle(ivory) }.font(.system(size: 10, design: .monospaced))
    }
    private func retroButton(_ title: String, primary: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.system(size: 10, weight: .bold, design: .monospaced)).frame(maxWidth: .infinity, minHeight: 31)
                .foregroundStyle(primary ? Color.black : ivory)
                .background(primary ? phosphor : Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(ivory.opacity(0.25), lineWidth: 1))
        }.buttonStyle(.plain)
    }
}
