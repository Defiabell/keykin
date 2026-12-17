import AppKit
import QuartzCore

final class Impact: NSView {
  var sceneID = ""
  override init(frame: NSRect) {
    super.init(frame: frame)
    wantsLayer = true
    autoresizingMask = [.width, .height]
  }
  required init?(coder: NSCoder) { nil }

  func flash(side: Int, voice: Bool) {
    guard let layer else { return }
    let x = bounds.width * (voice ? 0.50 : [0.28, 0.72, 0.50][side])
    let y = bounds.height * (voice ? 0.23 : 0.76)
    let radius = bounds.width * (side == 2 ? 0.063 : 0.043)
    if sceneID == "mecha" {
      let pulse = CAShapeLayer()
      pulse.path = CGPath(
        ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2),
        transform: nil)
      pulse.position = CGPoint(x: x, y: y)
      pulse.fillColor = nil
      pulse.strokeColor = (voice ? NSColor.cyan : NSColor.systemOrange).cgColor
      pulse.lineWidth = 1.8
      pulse.opacity = 0
      layer.addSublayer(pulse)
      let expand = CABasicAnimation(keyPath: "transform.scale")
      expand.fromValue = 0.4
      expand.toValue = 2.8
      let fade = CABasicAnimation(keyPath: "opacity")
      fade.fromValue = 1
      fade.toValue = 0
      let group = CAAnimationGroup()
      group.animations = [expand, fade]
      group.duration = 0.29
      pulse.add(group, forKey: "pulse")
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { pulse.removeFromSuperlayer() }
    }
    for i in -1...1 {
      let star = CAShapeLayer()
      let path = CGMutablePath()
      for j in 0..<8 {
        let angle = CGFloat(j) * .pi / 4
        let length = radius * (j.isMultiple(of: 2) ? 1 : 0.33) * (i == 0 ? 1 : 0.66)
        let point = CGPoint(x: cos(angle) * length, y: sin(angle) * length)
        if j == 0 { path.move(to: point) } else { path.addLine(to: point) }
      }
      path.closeSubpath()
      if sceneID == "garden" {
        let petal = CGMutablePath()
        petal.move(to: CGPoint(x: 0, y: -radius))
        petal.addCurve(
          to: CGPoint(x: 0, y: radius), control1: CGPoint(x: radius, y: 0),
          control2: CGPoint(x: radius * 0.55, y: radius))
        petal.addCurve(
          to: CGPoint(x: 0, y: -radius), control1: CGPoint(x: -radius * 0.55, y: radius),
          control2: CGPoint(x: -radius, y: 0))
        petal.closeSubpath()
        star.path = petal
        star.setAffineTransform(CGAffineTransform(rotationAngle: CGFloat(i) * -0.8))
      } else {
        star.path = path
      }
      star.fillColor = (voice ? NSColor.cyan : NSColor.systemYellow).cgColor
      star.strokeColor = NSColor.black.cgColor
      star.lineWidth = 1.3
      star.lineJoin = .round
      star.position = CGPoint(x: x, y: y)
      star.opacity = 0
      layer.addSublayer(star)
      let travel = CABasicAnimation(keyPath: "position")
      travel.fromValue = star.position
      travel.toValue = CGPoint(
        x: x + CGFloat(i) * radius * 2.6, y: y + (voice ? -1 : 1) * radius * (i == 0 ? 2.4 : 1.15))
      let fade = CAKeyframeAnimation(keyPath: "opacity")
      fade.values = [1, 1, 0]
      let group = CAAnimationGroup()
      group.animations = [travel, fade]
      group.duration = 0.22
      star.add(group, forKey: "flash")
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { star.removeFromSuperlayer() }
    }
  }
}
