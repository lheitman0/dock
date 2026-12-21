import CoreBluetooth
import Foundation

enum DockUUID {
    static let service = CBUUID(string: "472256CC-947B-4F1E-B1AD-0844A0DED557")
    static let state = CBUUID(string: "FE5D00EA-1D47-47FC-8E40-A8646D8C107D")
    static let light = CBUUID(string: "6FD17A0F-D6E0-4576-BD3A-0CE52FDFED85")
}

/// The dock's state characteristic: [docked u8][seq u32 LE][sentMs u64 LE].
/// sentMs is the sender's clock (ms since 1970); the real dock has no clock and sends only the first 5 bytes.
/// The light characteristic takes one byte: 1 = glow on, 0 = off.
struct DockState {
    let docked: Bool
    let seq: UInt32
    let sentMs: UInt64

    init?(_ data: Data) {
        let b = [UInt8](data)
        guard b.count >= 5 else { return nil }
        docked = b[0] != 0
        seq = (1...4).reduce(0) { $0 | UInt32(b[$1]) << (8 * ($1 - 1)) }
        sentMs = b.count >= 13 ? (5...12).reduce(0) { $0 | UInt64(b[$1]) << (8 * ($1 - 5)) } : 0
    }
}

/// Keeps a connection to the dock alive in the background and reports every state notification.
/// Survives system termination through CoreBluetooth state restoration.
@Observable
final class DockLink: NSObject {
    private(set) var connected = false
    private(set) var docked: Bool?
    /// The warm glow under the dish: on while her apps are locked.
    var lightOn = false {
        didSet { writeLight() }
    }

    @ObservationIgnored private var central: CBCentralManager!
    @ObservationIgnored private var peripheral: CBPeripheral?
    @ObservationIgnored private var lightChar: CBCharacteristic?
    @ObservationIgnored private let log: EventLog
    @ObservationIgnored private let onState: (DockState) -> Void
    private static let savedID = "dockPeripheralID"

    init(log: EventLog, onState: @escaping (DockState) -> Void) {
        self.log = log
        self.onState = onState
        super.init()
        central = CBCentralManager(delegate: self, queue: nil, options: [CBCentralManagerOptionRestoreIdentifierKey: "focus-dock"])
    }

    private func attach(_ p: CBPeripheral) {
        peripheral = p
        p.delegate = self
        UserDefaults.standard.set(p.identifier.uuidString, forKey: Self.savedID)
    }

    /// A pending connect never times out, so the system completes it whenever the dock is back in range,
    /// even with the app suspended. The scan covers a dock whose address changed.
    private func reconnect() {
        guard central.state == .poweredOn else { return }
        if let p = peripheral { central.connect(p) }
        central.scanForPeripherals(withServices: [DockUUID.service])
    }

    /// Sends the wanted glow to the dock; called again on every reconnect, so the dock never drifts from the app.
    private func writeLight() {
        guard let p = peripheral, p.state == .connected, let c = lightChar else { return }
        p.writeValue(Data([lightOn ? 1 : 0]), for: c, type: .withResponse)
    }
}

extension DockLink: @MainActor CBCentralManagerDelegate {
    func centralManager(_ central: CBCentralManager, willRestoreState dict: [String: Any]) {
        log.add("restored")
        if let p = (dict[CBCentralManagerRestoredStatePeripheralsKey] as? [CBPeripheral])?.first { attach(p) }
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        log.add("bluetooth \(central.state.rawValue)")
        guard central.state == .poweredOn else {
            connected = false
            return
        }
        if peripheral == nil, let id = UserDefaults.standard.string(forKey: Self.savedID).flatMap(UUID.init(uuidString:)),
           let p = central.retrievePeripherals(withIdentifiers: [id]).first {
            attach(p)
        }
        if let p = peripheral, p.state == .connected {
            connected = true
            p.discoverServices([DockUUID.service])
        } else {
            reconnect()
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover p: CBPeripheral, advertisementData: [String: Any], rssi: NSNumber) {
        central.stopScan()
        if let old = peripheral, old.identifier != p.identifier { central.cancelPeripheralConnection(old) }
        attach(p)
        central.connect(p)
    }

    func centralManager(_ central: CBCentralManager, didConnect p: CBPeripheral) {
        central.stopScan()
        connected = true
        log.add("connected")
        p.discoverServices([DockUUID.service])
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral p: CBPeripheral, error: Error?) {
        connected = false
        lightChar = nil
        log.add("disconnected")
        reconnect()
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect p: CBPeripheral, error: Error?) {
        log.add("connect failed")
        reconnect()
    }
}

extension DockLink: @MainActor CBPeripheralDelegate {
    func peripheral(_ p: CBPeripheral, didDiscoverServices error: Error?) {
        for s in p.services ?? [] where s.uuid == DockUUID.service {
            p.discoverCharacteristics([DockUUID.state, DockUUID.light], for: s)
        }
    }

    func peripheral(_ p: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        for c in service.characteristics ?? [] {
            switch c.uuid {
            case DockUUID.state:
                p.setNotifyValue(true, for: c)
                p.readValue(for: c)
            case DockUUID.light:
                lightChar = c
                writeLight()
            default: break
            }
        }
    }

    func peripheral(_ p: CBPeripheral, didUpdateValueFor c: CBCharacteristic, error: Error?) {
        guard let value = c.value, let s = DockState(value) else { return }
        docked = s.docked
        log.add(s.docked ? "docked" : "lifted", state: s)
        onState(s)
    }
}
