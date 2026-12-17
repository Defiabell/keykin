import CoreAudio
import Foundation

@available(macOS 14.2, *)
enum AudioActivity {
  static func address(_ selector: AudioObjectPropertySelector) -> AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(
      mSelector: selector, mScope: kAudioObjectPropertyScopeGlobal,
      mElement: kAudioObjectPropertyElementMain)
  }

  static func processes() -> [AudioObjectID] {
    let system = AudioObjectID(kAudioObjectSystemObject)
    var list = address(kAudioHardwarePropertyProcessObjectList)
    var bytes: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(system, &list, 0, nil, &bytes) == noErr, bytes > 0 else {
      return []
    }
    let stride = MemoryLayout<AudioObjectID>.stride
    var ids = [AudioObjectID](repeating: 0, count: Int(bytes) / stride)
    let status = ids.withUnsafeMutableBytes {
      AudioObjectGetPropertyData(system, &list, 0, nil, &bytes, $0.baseAddress!)
    }
    return status == noErr ? Array(ids.prefix(Int(bytes) / stride)) : []
  }

  static func active(_ id: AudioObjectID) -> Bool {
    var flag = address(kAudioProcessPropertyIsRunningInput)
    var value: UInt32 = 0
    var size = UInt32(MemoryLayout.size(ofValue: value))
    return AudioObjectGetPropertyData(id, &flag, 0, nil, &size, &value) == noErr && value != 0
  }

  static func inUse() -> Bool {
    processes().contains(where: active)
  }
}

struct VoiceRound {
  private(set) var running = false
  private var silentSince: TimeInterval?
  private var nextBeat = 0.0
  private var beat = 0

  mutating func update(active: Bool, now: TimeInterval) -> Int? {
    if !active {
      guard running else { return nil }
      if silentSince == nil { silentSince = now }
      guard let start = silentSince, now - start >= 0.16 else { return nil }
      self = VoiceRound()
      return 2
    }
    silentSince = nil
    running = true
    guard now >= nextBeat else { return nil }
    let move = [0, 1, 0, 1, 2][beat]
    beat = (beat + 1) % 5
    nextBeat = now + (move == 2 ? 1.55 : 0.75)
    return move
  }
}

@available(macOS 14.2, *)
final class InputMonitor {
  private let system = AudioObjectID(kAudioObjectSystemObject)
  private var watching = Set<AudioObjectID>()
  private var enabled = false
  private var refreshQueued = false
  private var timer: Timer?
  var onChange: ((Bool) -> Void)?
  private(set) var inUse = false {
    didSet { if oldValue != inUse { onChange?(inUse) } }
  }
  private lazy var changed: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
    guard let self, self.enabled, !self.refreshQueued else { return }
    self.refreshQueued = true
    DispatchQueue.main.async {
      self.refreshQueued = false
      if self.enabled { self.refresh() }
    }
  }

  private func observe(_ id: AudioObjectID, add: Bool) -> Bool {
    var address = AudioActivity.address(
      id == system
        ? kAudioHardwarePropertyProcessObjectList : kAudioProcessPropertyIsRunningInput)
    if add {
      return AudioObjectAddPropertyListenerBlock(id, &address, .main, changed) == noErr
    }
    return AudioObjectRemovePropertyListenerBlock(id, &address, .main, changed) == noErr
  }

  private func refresh() {
    let current = Set(AudioActivity.processes())
    for id in watching.subtracting(current) {
      _ = observe(id, add: false)
      watching.remove(id)
    }
    for id in current.subtracting(watching) where observe(id, add: true) {
      watching.insert(id)
    }
    inUse = current.contains(where: AudioActivity.active)
  }

  func start() {
    enabled = true
    let registered = observe(system, add: true)
    refresh()
    let fallback = registered && !watching.isEmpty ? 0.25 : 0.15
    timer = Timer.scheduledTimer(withTimeInterval: fallback, repeats: true) { [weak self] _ in
      self?.refresh()
    }
  }

  func stop() {
    enabled = false
    timer?.invalidate()
    _ = observe(system, add: false)
    for id in watching { _ = observe(id, add: false) }
    watching.removeAll()
  }
}
