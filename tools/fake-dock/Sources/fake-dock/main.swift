// Stands in for the focus dock until the ESP32 arrives: advertises the dock service and flips
// "docked" every --interval seconds, notifying the phone. Every send goes to --log as CSV.
//
//   swift run fake-dock --interval 30 --log sent.csv
import CoreBluetooth
import Foundation

let service = CBUUID(string: "472256CC-947B-4F1E-B1AD-0844A0DED557")
let stateUUID = CBUUID(string: "FE5D00EA-1D47-47FC-8E40-A8646D8C107D")

func arg(_ name: String, _ fallback: String) -> String {
    let a = CommandLine.arguments
    return a.firstIndex(of: name).flatMap { $0 + 1 < a.count ? a[$0 + 1] : nil } ?? fallback
}

@MainActor
final class FakeDock: NSObject, @MainActor CBPeripheralManagerDelegate {
    private var manager: CBPeripheralManager!
    private let characteristic = CBMutableCharacteristic(type: stateUUID, properties: [.read, .notify], value: nil, permissions: [.readable])
    private var docked = false
    private var seq: UInt32 = 0
    private var subscribers = 0
    private var pending: Data?
    private let interval: TimeInterval
    private let log: FileHandle

    init(interval: TimeInterval, logPath: String) {
        self.interval = interval
        if !FileManager.default.fileExists(atPath: logPath) {
            FileManager.default.createFile(atPath: logPath, contents: Data("seq,docked,sentMs,subscribers,queued\n".utf8))
        }
        log = FileHandle(forWritingAtPath: logPath)!
        log.seekToEndOfFile()
        super.init()
        manager = CBPeripheralManager(delegate: self, queue: nil)
    }

    private var payload: Data {
        var d = Data([docked ? 1 : 0])
        withUnsafeBytes(of: seq.littleEndian) { d.append(contentsOf: $0) }
        let ms = UInt64(Date().timeIntervalSince1970 * 1000)
        withUnsafeBytes(of: ms.littleEndian) { d.append(contentsOf: $0) }
        return d
    }

    private func flip() {
        docked.toggle()
        seq += 1
        let value = payload
        let sentMs = value[5...].enumerated().reduce(UInt64(0)) { $0 | UInt64($1.element) << (8 * $1.offset) }
        let queued = manager.updateValue(value, for: characteristic, onSubscribedCentrals: nil)
        if !queued { pending = value }
        log.write(Data("\(seq),\(docked ? 1 : 0),\(sentMs),\(subscribers),\(queued ? 1 : 0)\n".utf8))
        print("#\(seq) \(docked ? "docked" : "lifted") subscribers=\(subscribers) queued=\(queued)")
    }

    func peripheralManagerDidUpdateState(_ p: CBPeripheralManager) {
        print("bluetooth state \(p.state.rawValue)")
        guard p.state == .poweredOn else { return }
        let s = CBMutableService(type: service, primary: true)
        s.characteristics = [characteristic]
        p.add(s)
    }

    func peripheralManager(_ p: CBPeripheralManager, didAdd s: CBService, error: Error?) {
        if let error { print("add service failed: \(error)"); exit(1) }
        p.startAdvertising([CBAdvertisementDataLocalNameKey: "Focus Dock", CBAdvertisementDataServiceUUIDsKey: [service]])
        Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in MainActor.assumeIsolated { self.flip() } }
        print("advertising; flipping every \(Int(interval)) s")
    }

    func peripheralManager(_ p: CBPeripheralManager, central: CBCentral, didSubscribeTo c: CBCharacteristic) {
        subscribers += 1
        print("phone subscribed (\(subscribers))")
    }

    func peripheralManager(_ p: CBPeripheralManager, central: CBCentral, didUnsubscribeFrom c: CBCharacteristic) {
        subscribers -= 1
        print("phone unsubscribed (\(subscribers))")
    }

    func peripheralManager(_ p: CBPeripheralManager, didReceiveRead request: CBATTRequest) {
        request.value = payload
        p.respond(to: request, withResult: .success)
    }

    func peripheralManagerIsReady(toUpdateSubscribers p: CBPeripheralManager) {
        if let value = pending, p.updateValue(value, for: characteristic, onSubscribedCentrals: nil) { pending = nil }
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
let dock = FakeDock(interval: TimeInterval(arg("--interval", "30"))!, logPath: arg("--log", "sent.csv"))
RunLoop.main.run()
