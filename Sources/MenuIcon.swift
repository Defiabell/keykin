import AppKit

func menuIcon() -> NSImage {
  let icon = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
    NSColor.black.setStroke()
    NSColor.black.setFill()
    let face = NSBezierPath()
    face.lineWidth = 1.55
    face.lineCapStyle = .round
    face.lineJoinStyle = .round
    face.move(to: NSPoint(x: 1.5, y: 9))
    face.line(to: NSPoint(x: 2.1, y: 2))
    face.line(to: NSPoint(x: 6.3, y: 4.5))
    face.curve(
      to: NSPoint(x: 11.7, y: 4.5), controlPoint1: NSPoint(x: 8, y: 4),
      controlPoint2: NSPoint(x: 10, y: 4))
    face.line(to: NSPoint(x: 15.9, y: 2))
    face.line(to: NSPoint(x: 16.5, y: 9))
    face.curve(
      to: NSPoint(x: 1.5, y: 9), controlPoint1: NSPoint(x: 18, y: 18.5),
      controlPoint2: NSPoint(x: 0, y: 18.5))
    face.close()
    face.move(to: NSPoint(x: 4.5, y: 9.4))
    face.line(to: NSPoint(x: 5.8, y: 8.6))
    face.line(to: NSPoint(x: 7, y: 9.4))
    face.move(to: NSPoint(x: 7.9, y: 11.8))
    face.curve(
      to: NSPoint(x: 10.1, y: 11.8), controlPoint1: NSPoint(x: 8.4, y: 13),
      controlPoint2: NSPoint(x: 9.6, y: 13))
    face.stroke()
    NSBezierPath(ovalIn: NSRect(x: 11.2, y: 7.55, width: 1.95, height: 2.7)).fill()
    return true
  }
  icon.isTemplate = true
  icon.accessibilityDescription = "Keykin"
  return icon
}
