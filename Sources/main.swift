import AppKit

private func label(_ english: String, _ chinese: String) -> String {
  Locale.preferredLanguages.first?.hasPrefix("zh") == true ? chinese : english
}

final class Handle: NSView {
  var onClick: (() -> Void)?
  override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
  override func mouseDown(with event: NSEvent) {
    let start = NSEvent.mouseLocation
    window?.performDrag(with: event)
    let end = NSEvent.mouseLocation
    if hypot(start.x - end.x, start.y - end.y) < 4 { onClick?() }
  }
}

final class Keykin: NSObject, NSApplicationDelegate, NSMenuDelegate {
  let prefs = UserDefaults.standard
  struct Scene {
    let id: String
    let name: String
    let moves: [[Int]]
    init(
      _ id: String, _ name: String,
      _ moves: [[Int]] = [Array(1...5), Array(6...10), Array(11...15)]
    ) {
      self.id = id
      self.name = name
      self.moves = moves
    }
  }
  let pets = [
    Scene(
      "box", label("Boxing · Bulldog", "碰拳！ · 斗牛犬"), [Array(3...6), Array(7...10), Array(11...15)]),
    Scene(
      "spell", label("Spellbound · Raven", "咒语反弹 · 乌鸦"),
      [Array(1...4), Array(5...9), Array(10...15)]),
    Scene(
      "bamboo", label("Bamboo Duel · Rabbit", "竹剑开花 · 白兔"),
      [Array(1...4), Array(5...8), Array(9...15)]),
    Scene("mecha", label("Jetpack · Mecha Cat", "喷射升空 · 机甲猫")),
    Scene("garden", label("Bloom · Garden Cat", "花园奇遇 · 种花猫")),
  ]
  let sizes = [160, 240, 360, 480]
  let panel = NSPanel(
    contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
    backing: .buffered, defer: false)
  let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
  let view = NSImageView()
  let impact = Impact(frame: .zero)
  var playingVoice = false
  var frames = [NSImage]()
  var timer: Timer?
  var pending: Int?
  var demoPlaying = false
  var clickIndex = 0
  var streak = 0
  var lastTime = -10.0
  var voice = VoiceRound()
  var voiceTimer: Timer?
  var stopMonitor: (() -> Void)?
  var tap: CFMachPort?
  var permissionTimer: Timer?
  var wantsInteraction: Bool { prefs.bool(forKey: "listen") }
  var checkedScene: Int?
  let checking = CommandLine.arguments.contains("--check")

  var selected: String {
    let id = prefs.string(forKey: "pet")
    return pets.first(where: { $0.id == id })?.id ?? "box"
  }

  func applicationDidFinishLaunching(_ notification: Notification) {
    prefs.register(defaults: ["size": 240, "voice": true])
    status.button?.image = menuIcon()
    status.button?.toolTip = "Keykin"
    let menu = NSMenu()
    menu.delegate = self
    status.menu = menu
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = false
    panel.level = .floating
    panel.hidesOnDeactivate = false
    panel.isMovableByWindowBackground = true
    panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
    panel.ignoresMouseEvents = prefs.bool(forKey: "pass")
    resize(reset: true)
    if !checking { _ = panel.setFrameAutosaveName("KeykinDesktop") }
    resize(reset: false)
    let content = panel.contentView!
    view.frame = content.bounds
    view.imageScaling = .scaleProportionallyUpOrDown
    view.autoresizingMask = [.width, .height]
    content.addSubview(view)
    impact.frame = content.bounds
    content.addSubview(impact)
    let handle = Handle(frame: content.bounds)
    handle.autoresizingMask = [.width, .height]
    handle.onClick = { [weak self] in
      guard let self else { return }
      self.attack(self.clickIndex % 3)
      self.clickIndex += 1
    }
    content.addSubview(handle)
    if checking {
      guard let url = Bundle.main.url(forResource: "Keykin", withExtension: "icns"),
        let icon = NSImage(contentsOf: url), icon.isValid,
        icon.representations.contains(where: { $0.pixelsWide == 1024 }),
        status.button?.image?.isTemplate == true
      else {
        print("Missing app icon or menu template")
        exit(1)
      }
      print("OK app and menu icons")
      for (index, pet) in pets.enumerated() {
        checkedScene = index
        impact.sceneID = pet.id
        loadFrames(pet.id)
        for (i, frame) in frames.enumerated() {
          guard frame.isValid, let bitmap = frame.representations.first,
            bitmap.pixelsWide == 384, bitmap.pixelsHigh == 256
          else {
            NSLog("Invalid sprite %@/%d.png", pet.id, i)
            exit(1)
          }
        }
        streak = 0
        for (move, key) in [0, 37, 49].enumerated() {
          keyDown(Int64(key))
          checkAnimation(pets[index].moves[move])
        }
        testVoice()
        print("OK", pet.id, frames.count)
      }
      print("OK keyboard and voice interaction")
      exit(0)
    }
    choose()
    panel.orderFrontRegardless()
    configureVoice()
    if wantsInteraction {
      refreshInteraction()
    }
  }

  func resize(reset: Bool) {
    let screen = (reset ? NSScreen.main : panel.screen) ?? NSScreen.screens[0]
    let rect = screen.visibleFrame
    let side = CGFloat(sizes.first { $0 == prefs.integer(forKey: "size") } ?? 240)
    let height = (side * 2 / 3).rounded()
    let x = reset ? rect.maxX - side : panel.frame.midX - side / 2
    let y = reset ? rect.minY : panel.frame.minY
    panel.setFrame(
      NSRect(
        x: min(rect.maxX - side, max(rect.minX, x)),
        y: min(rect.maxY - height, max(rect.minY, y)), width: side, height: height), display: true)
  }

  func loadFrames(_ id: String) {
    frames = (0..<16).compactMap { i in
      guard
        let url = Bundle.main.url(forResource: String(i), withExtension: "png", subdirectory: id)
      else { return nil }
      return NSImage(contentsOf: url)
    }
    guard frames.count == 16 else {
      NSLog("Missing frames for %@", id)
      exit(1)
    }
    view.image = frames[0]
  }

  var scene: Int { checkedScene ?? pets.firstIndex(where: { $0.id == selected }) ?? 0 }

  func choose() {
    clickIndex = 0
    streak = 0
    impact.sceneID = selected
    loadFrames(selected)
    demo()
  }

  func keyDown(_ code: Int64) {
    let time = ProcessInfo.processInfo.systemUptime
    streak = time - lastTime < 0.25 ? streak + 1 : 1
    lastTime = time
    let left: Set<Int64> = [
      0, 1, 2, 3, 5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 17, 18, 19, 20, 21, 23, 48, 50, 53, 123,
    ]
    let move =
      code == 49 || code == 36 || code == 76 || streak % 8 == 0 ? 2 : (left.contains(code) ? 0 : 1)
    impact.flash(side: move, voice: false)
    if playingVoice {
      play(pets[scene].moves[move], preview: false)
    } else {
      attack(move)
    }
  }

  func attack(_ move: Int) {
    if timer != nil && !demoPlaying {
      if pending != 2 { pending = move }
      return
    }
    play(pets[scene].moves[move], preview: false)
  }

  func play(_ sequence: [Int], preview: Bool, fromVoice: Bool = false) {
    playingVoice = fromVoice
    timer?.invalidate()
    pending = nil
    demoPlaying = preview
    var i = 0
    func advance() {
      if i == sequence.count {
        timer = nil
        demoPlaying = false
        playingVoice = false
        if let next = pending { attack(next) } else { view.image = frames[0] }
        return
      }
      let frame = sequence[i]
      view.image = frames[frame]
      i += 1
      let delay = preview ? (frame == 15 ? 0.65 : 0.21) : (i == sequence.count ? 0.16 : 0.085)
      timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { _ in advance() }
    }
    advance()
  }

  func menuNeedsUpdate(_ menu: NSMenu) {
    menu.removeAllItems()
    func add(_ title: String, _ action: Selector, _ checked: Bool = false, _ tag: Int = 0) {
      let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
      item.target = self
      item.state = checked ? .on : .off
      item.tag = tag
    }
    for (index, pet) in pets.enumerated() {
      if pet.id == "mecha" { menu.addItem(.separator()) }
      add(pet.name, #selector(selectPet), selected == pet.id, index)
    }
    menu.addItem(.separator())
    add(label("Play demo", "演示动作"), #selector(demo))
    if wantsInteraction && tap == nil {
      add(
        CGPreflightListenEventAccess()
          ? label("Connection failed · Retry", "连接失败 · 重试")
          : label("Allow Input Monitoring in Settings…", "等待输入监控授权 · 打开设置…"),
        #selector(retryInteraction))
    }
    add(
      wantsInteraction
        ? label("Disable keyboard reactions", "关闭全局按键互动")
        : label("Enable keyboard reactions…", "开启全局按键互动…"), #selector(toggleListening), tap != nil)
    if #available(macOS 14.2, *) {
      add(
        voice.running
          ? label("Microphone reactions · Active", "麦克风联动 · 使用中")
          : label("Microphone reactions", "麦克风联动"), #selector(toggleVoice), voiceTimer != nil)
    }
    add(label("Click through", "鼠标穿透"), #selector(togglePass), panel.ignoresMouseEvents)
    add(label("Reset position", "回到主屏右下角"), #selector(reset))
    menu.addItem(.separator())
    for size in sizes {
      add(
        label("Size  \(size) pt", "尺寸  \(size) pt"), #selector(setSize),
        size == prefs.integer(forKey: "size"), size)
    }
    menu.addItem(.separator())
    add(label("Quit Keykin", "退出 Keykin"), #selector(quit))
  }

  @objc func selectPet(_ item: NSMenuItem) {
    prefs.set(pets[item.tag].id, forKey: "pet")
    choose()
  }

  @objc func setSize(_ item: NSMenuItem) {
    prefs.set(item.tag, forKey: "size")
    resize(reset: false)
  }

  @objc func reset() { resize(reset: true) }
  @objc func demo() { play(Array(0..<16), preview: true) }
  @objc func quit() { NSApp.terminate(nil) }
  @objc func togglePass() {
    panel.ignoresMouseEvents.toggle()
    prefs.set(panel.ignoresMouseEvents, forKey: "pass")
  }

  @objc func toggleVoice() {
    prefs.set(!prefs.bool(forKey: "voice"), forKey: "voice")
    configureVoice()
  }

  func configureVoice() {
    voiceTimer?.invalidate()
    voiceTimer = nil
    stopMonitor?()
    stopMonitor = nil
    voice = VoiceRound()
    guard #available(macOS 14.2, *), prefs.bool(forKey: "voice") else { return }
    let monitor = InputMonitor()
    monitor.onChange = { [weak self] active in
      self?.voiceTick(active: active, now: ProcessInfo.processInfo.systemUptime)
    }
    monitor.start()
    stopMonitor = { monitor.stop() }
    let poll = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
      guard let self else { return }
      self.voiceTick(active: monitor.inUse, now: ProcessInfo.processInfo.systemUptime)
    }
    poll.tolerance = 0.01
    voiceTimer = poll
    poll.fire()
  }

  func voiceTick(active: Bool, now: TimeInterval) {
    guard let move = voice.update(active: active, now: now) else { return }
    impact.flash(side: move, voice: true)
    if timer == nil || demoPlaying || playingVoice {
      play(pets[scene].moves[move], preview: false, fromVoice: true)
    }
  }

  // Drive the scheduled timers explicitly, independent of VM load and run-loop timing.
  func checkAnimation(_ sequence: [Int]) {
    for frame in sequence {
      guard let current = timer, current.isValid, view.image === frames[frame] else {
        NSLog("Unexpected animation state in %@ at frame %d", pets[scene].id, frame)
        exit(1)
      }
      current.fire()
    }
    guard timer == nil, view.image === frames[0] else {
      NSLog("Animation did not return to rest in %@", pets[scene].id)
      exit(1)
    }
  }

  func testVoice() {
    var round = VoiceRound()
    for (time, active, expected) in [
      (0.0, false, nil as Int?), (1, true, 0), (1.2, true, nil),
      (1.3, false, nil), (1.8, true, 1), (2.6, true, 0), (3.4, true, 1), (4.2, true, 2),
      (5, false, nil), (5.6, false, 2), (6, false, nil), (7, true, 0),
    ] {
      precondition(round.update(active: active, now: time) == expected)
    }
    voiceTick(active: true, now: 1)
    precondition(view.image === frames[pets[scene].moves[0][0]])
    precondition(playingVoice)
    streak = 0
    keyDown(37)
    precondition(!playingVoice && view.image === frames[pets[scene].moves[1][0]])
    voiceTick(active: false, now: 1.25)
    voiceTick(active: false, now: 1.75)
    precondition(!voice.running && pending == nil && !playingVoice)
    checkAnimation(pets[scene].moves[1])
  }

  @objc func toggleListening() {
    if wantsInteraction {
      prefs.set(false, forKey: "listen")
      permissionTimer?.invalidate()
      permissionTimer = nil
      if let tap { CFMachPortInvalidate(tap) }
      tap = nil
      status.button?.toolTip = label("Keykin · Keyboard off", "Keykin · 按键互动已关闭")
    } else {
      enableInteraction()
    }
  }

  func enableInteraction() {
    prefs.set(true, forKey: "listen")
    if !CGPreflightListenEventAccess() { _ = CGRequestListenEventAccess() }
    refreshInteraction()
  }

  @objc func retryInteraction() {
    if !CGPreflightListenEventAccess() {
      NSWorkspace.shared.open(
        URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!)
    }
    refreshInteraction()
  }

  func refreshInteraction() {
    guard wantsInteraction else { return }
    if let current = tap, !CFMachPortIsValid(current) || !CGEvent.tapIsEnabled(tap: current) {
      CFMachPortInvalidate(current)
      tap = nil
    }
    if tap == nil && CGPreflightListenEventAccess() { startTap() }
    if tap != nil {
      status.button?.toolTip = label("Keykin · Keyboard on", "Keykin · 全局按键互动已开启")
    } else {
      status.button?.toolTip = label(
        "Keykin · Waiting for Input Monitoring", "Keykin · 等待输入监控权限或连接")
    }
    if permissionTimer == nil {
      permissionTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
        self?.refreshInteraction()
      }
    }
  }

  func startTap() {
    let mask = CGEventMask(1) << CGEventType.keyDown.rawValue
    guard
      let port = CGEvent.tapCreate(
        tap: .cgSessionEventTap, place: .tailAppendEventTap,
        options: .listenOnly, eventsOfInterest: mask,
        callback: { _, type, event, context in
          let app = Unmanaged<Keykin>.fromOpaque(context!).takeUnretainedValue()
          if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = app.tap { CGEvent.tapEnable(tap: tap, enable: true) }
          } else if type == .keyDown && event.getIntegerValueField(.keyboardEventAutorepeat) == 0 {
            app.keyDown(event.getIntegerValueField(.keyboardEventKeycode))
          }
          return Unmanaged.passUnretained(event)
        }, userInfo: Unmanaged.passUnretained(self).toOpaque())
    else { return }
    guard let source = CFMachPortCreateRunLoopSource(nil, port, 0) else {
      CFMachPortInvalidate(port)
      return
    }
    CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
    CGEvent.tapEnable(tap: port, enable: true)
    guard CGEvent.tapIsEnabled(tap: port) else {
      CFMachPortInvalidate(port)
      return
    }
    tap = port
  }
}

let app = NSApplication.shared
let delegate = Keykin()
app.delegate = delegate
app.run()
