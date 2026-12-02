// 全画面ド派手演出（Core Animation 版）
// 使い方: dopamine-kid "タスク完了！！！" [スタイル名|random]
// 同じフォルダに DelaGothicOne-Regular.ttf, sfx.wav, sfx-cyber.wav, sfx-reel.wav を置く
import Cocoa
import CoreText
import QuartzCore

let args = CommandLine.arguments
let text = args.count > 1 ? args[1] : "タスク完了！！！"
let styles = ["red", "silver", "blue", "green", "gold", "rainbow", "cyber", "matrix", "vapor", "manga"]
let style: String = {
  let s = args.count > 2 ? args[2] : "red"
  return s == "random" ? styles.randomElement()! : s
}()
let dir = URL(fileURLWithPath: args[0]).resolvingSymlinksInPath().deletingLastPathComponent()
let kakutei = style == "kakutei" // 一時的: パチンコの確定演出（リールが回る → 777 が揃って消える → 虹の文字の叩きつけ）。random には入れない
let reelStops = [0.9, 1.4, 2.2], ALIGN = 2.5 // 確定演出: リールが止まり始める時刻と、最後のリールが止まって 777 が揃う時刻
let IMPACT = kakutei ? ALIGN + 0.8 : 0.6, END = kakutei ? IMPACT + 2.5 : 1.6 // 調整用: 叩きつけの時刻と終了時刻（秒）。sfx.wav の「ドン」も 0.6 秒

// ---- 色 ----
func c(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
  CGColor(srgbRed: CGFloat(hex >> 16 & 0xff) / 255, green: CGFloat(hex >> 8 & 0xff) / 255, blue: CGFloat(hex & 0xff) / 255, alpha: a)
}
struct Theme { let fill, edge, spark: [CGColor]; let line, outer, ray, glow: CGColor }
let goldEdge = [c(0xfffbd0), c(0xffc400), c(0xa86400)]
// パチンコ系。青＜緑＜赤＜金＜虹 はパチンコの期待度の色
let themes: [String: Theme] = [
  "red": Theme(fill: [c(0xffb59e), c(0xff3416), c(0xc20000), c(0x4d0000)], edge: goldEdge,
               spark: [c(0xfff4c0), c(0xffcc33), c(0xff9a1f), c(0xffffff)],
               line: c(0x3a0000), outer: c(0x07091f), ray: c(0xffc428, 0.38), glow: c(0xffbf2e)),
  "silver": Theme(fill: [c(0xffffff), c(0xeef3fb), c(0xa9b6cc), c(0xf6f9ff)], edge: [c(0x3b5bd1), c(0x14246b), c(0x0a1440)],
                  spark: [c(0xffffff), c(0x9fe0ff), c(0x6fa8ff), c(0xd9c2ff)],
                  line: c(0x0a1440), outer: c(0x040823), ray: c(0x6ec8ff, 0.38), glow: c(0x6fd0ff)),
  "blue": Theme(fill: [c(0xc4ecff), c(0x2f9bff), c(0x0a46c8), c(0x001a5c)], edge: [c(0xffffff), c(0x9fd8ff), c(0x2a5fa8)],
                spark: [c(0xffffff), c(0x8fd6ff), c(0x3f8cff), c(0xbfe8ff)],
                line: c(0x001033), outer: c(0x020a24), ray: c(0x5fb4ff, 0.38), glow: c(0x55aaff)),
  "green": Theme(fill: [c(0xdcffcc), c(0x45e65f), c(0x0d9a2c), c(0x003d10)], edge: goldEdge,
                 spark: [c(0xeaffc0), c(0x7dff6a), c(0xffe14a), c(0xffffff)],
                 line: c(0x002a0a), outer: c(0x03140a), ray: c(0x7dff8a, 0.38), glow: c(0x66ff77)),
  "gold": Theme(fill: [c(0xfffbe0), c(0xffd84a), c(0xd48a00), c(0x5a3200)], edge: [c(0xffd0c0), c(0xe0201a), c(0x6a0000)],
                spark: [c(0xfff6c8), c(0xffd23f), c(0xffae1a), c(0xffffff)],
                line: c(0x3a1a00), outer: c(0x1a0a00), ray: c(0xffe066, 0.45), glow: c(0xffd23f)),
  "rainbow": Theme(fill: [0xff4a4a, 0xffb000, 0xfff23a, 0x3cff6a, 0x38c8ff, 0x8a5cff].map { c(UInt32($0)) }, edge: goldEdge,
                   spark: [c(0xff6b6b), c(0xfff23a), c(0x3cff6a), c(0x38c8ff), c(0xd27bff)],
                   line: c(0x1a0030), outer: c(0x07091f), ray: c(0xffffff, 0.32), glow: c(0xfff1c8)),
]
let theme = kakutei // 確定演出: 文字は濃いめの虹、光と粒は金
  ? Theme(fill: [0xb8000f, 0xff2a00, 0xffb300, 0x00a83a, 0x005ce6, 0x4b00c8, 0xb0009a].map { c(UInt32($0)) }, edge: goldEdge, spark: themes["gold"]!.spark + [c(0xffe9a8)],
          line: c(0x1a0030), outer: c(0x1a0a00), ray: c(0xffe066, 0.45), glow: c(0xffd23f))
  : themes[style] ?? themes["red"]!
let chrome = [c(0xffffff), c(0x9aa3b8), c(0xffffff), c(0x4a5368), c(0xc9cfdc), c(0xffffff)]
let rainbow = [0xff3333, 0xffbb00, 0xffff33, 0x33ff66, 0x33ccff, 0x3366ff, 0xcc33ff].map { c(UInt32($0)) }

// ---- 粒子の素材（白で描き、色は emitter 側で乗せる） ----
func image(_ s: Int, _ draw: (CGContext, CGFloat) -> Void) -> CGImage {
  let ctx = CGContext(data: nil, width: s, height: s, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  draw(ctx, CGFloat(s))
  return ctx.makeImage()!
}
func radial(_ ctx: CGContext, _ s: CGFloat, _ stops: [(CGFloat, CGFloat)]) {
  let g = CGGradient(colorsSpace: nil, colors: stops.map { CGColor(gray: 1, alpha: $0.1) } as CFArray, locations: stops.map { $0.0 })!
  ctx.drawRadialGradient(g, startCenter: CGPoint(x: s / 2, y: s / 2), startRadius: 0,
                         endCenter: CGPoint(x: s / 2, y: s / 2), endRadius: s / 2, options: [])
}
let dotImg = image(64) { ctx, s in radial(ctx, s, [(0, 1), (0.25, 0.8), (1, 0)]) }
let bokehImg = image(128) { ctx, s in radial(ctx, s, [(0, 0.5), (0.8, 0.35), (0.92, 0.6), (1, 0)]) }
let starImg = image(96) { ctx, s in                       // 4方向に光る星＋芯の光
  radial(ctx, s, [(0, 0.9), (0.18, 0.3), (0.5, 0)])
  let m = s / 2, p = CGMutablePath()
  for i in 0..<8 {
    let a = CGFloat(i) * .pi / 4, r = i % 2 == 0 ? s / 2 : s * 0.05
    let pt = CGPoint(x: m + cos(a) * r, y: m + sin(a) * r)
    i == 0 ? p.move(to: pt) : p.addLine(to: pt)
  }
  p.closeSubpath()
  ctx.setFillColor(.white); ctx.addPath(p); ctx.fillPath()
}

// ---- 文字の輪郭線 ----
let dela: CTFont = {
  let url = dir.appendingPathComponent("DelaGothicOne-Regular.ttf") as CFURL
  let desc = (CTFontManagerCreateFontDescriptorsFromURL(url) as? [CTFontDescriptor])?.first
  return desc.map { CTFontCreateWithFontDescriptor($0, 200, nil) } ?? CTFontCreateWithName("HiraginoSans-W9" as CFString, 200, nil)
}()
let hiragino = CTFontCreateWithName("HiraginoSans-W8" as CFString, 200, nil) // macOS 標準。サイバー系で使う
func textPath(_ s: String, _ font: CTFont = dela) -> CGPath {
  let line = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]))
  let path = CGMutablePath()
  for run in CTLineGetGlyphRuns(line) as! [CTRun] {
    let n = CTRunGetGlyphCount(run)
    var glyphs = [CGGlyph](repeating: 0, count: n), pos = [CGPoint](repeating: .zero, count: n)
    CTRunGetGlyphs(run, CFRange(), &glyphs); CTRunGetPositions(run, CFRange(), &pos)
    let runFont = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName] as! CTFont // 欠けた字は代替フォント
    for i in 0..<n {
      if let g = CTFontCreatePathForGlyph(runFont, glyphs[i], nil) {
        path.addPath(g, transform: CGAffineTransform(translationX: pos[i].x, y: pos[i].y))
      }
    }
  }
  return path
}

// ---- アニメーション部品 ----
var t0 = 0.0
func kf(_ key: String, _ values: [Any], dur: Double, at: Double, times: [NSNumber]? = nil,
        forever: Bool = false, reverse: Bool = false, ease: CAMediaTimingFunctionName = .easeOut,
        hold: Bool = true) -> CAKeyframeAnimation { // hold=false: 開始前は最初の値を保持しない（白フラッシュ等）
  let a = CAKeyframeAnimation(keyPath: key)
  a.values = values; a.keyTimes = times; a.duration = dur; a.beginTime = t0 + at
  a.fillMode = hold ? .backwards : .removed; a.autoreverses = reverse
  a.repeatCount = forever ? .infinity : 0
  a.timingFunction = CAMediaTimingFunction(name: ease)
  return a
}
func shape(_ path: CGPath, fill: CGColor? = nil, stroke: CGColor? = nil, width: CGFloat = 0) -> CAShapeLayer {
  let l = CAShapeLayer()
  l.path = path; l.fillColor = fill; l.strokeColor = stroke; l.lineWidth = width; l.lineJoin = .round
  return l
}
// 図形の形に切り抜いたグラデーション（縦方向、上が colors[0]。diag: 左上から右下への斜め）
func gradientShape(_ path: CGPath, _ rect: CGRect, _ colors: [CGColor], _ loc: [NSNumber]? = nil, stroke: CGFloat? = nil, diag: Bool = false) -> CALayer {
  let g = CAGradientLayer()
  g.frame = rect; g.colors = colors; g.locations = loc
  g.startPoint = CGPoint(x: diag ? 0 : 0.5, y: 1); g.endPoint = CGPoint(x: diag ? 1 : 0.5, y: 0)
  var t = CGAffineTransform(translationX: -rect.minX, y: -rect.minY)
  g.mask = stroke.map { shape(path.copy(using: &t)!, fill: .black, stroke: .black, width: $0) } ?? shape(path.copy(using: &t)!, fill: .black)
  return g
}
func radialLayer(_ frame: CGRect, _ colors: [CGColor], _ loc: [NSNumber]) -> CAGradientLayer {
  let g = CAGradientLayer()
  g.type = .radial; g.frame = frame; g.colors = colors; g.locations = loc
  g.startPoint = CGPoint(x: 0.5, y: 0.5); g.endPoint = CGPoint(x: 1, y: 1)
  return g
}
func R(_ a: CGFloat, _ b: CGFloat) -> CGFloat { .random(in: a...b) }

// ---- 1画面ぶんの演出。モデル値は最終状態にし、アニメで「そこへ向かう」形にする ----
func scene(_ b: CGRect, _ scale: CGFloat) -> (CALayer, [CAEmitterLayer]) {
  let W = b.width, H = b.height, S = min(W, H), mid = CGPoint(x: W / 2, y: H / 2)
  let stage = CALayer()
  stage.frame = b
  func add(_ l: CALayer, _ to: CALayer = stage) { l.contentsScale = scale; to.addSublayer(l) }

  // 暗幕
  let dim = radialLayer(b, [c(0x1e0028, 0.75), c(0x000000, 0.96)], [0, 0.7])
  add(dim)
  dim.add(kf("opacity", [0, 1], dur: 0.12, at: 0), forKey: nil)

  // 回転する後光（放射状の光の帯）
  let D = hypot(W, H) * 1.02 // 回しても画面の角が欠けない最小サイズ。大きすぎるとカクつく
  let rays = CALayer(); rays.bounds = CGRect(x: 0, y: 0, width: D, height: D); rays.position = mid
  let wedges = CGMutablePath()
  for i in 0..<30 {
    let a = CGFloat(i) * .pi * 2 / 30, w = CGFloat.pi / 90
    wedges.move(to: CGPoint(x: D / 2, y: D / 2))
    wedges.addLine(to: CGPoint(x: D / 2 + cos(a - w) * D, y: D / 2 + sin(a - w) * D))
    wedges.addLine(to: CGPoint(x: D / 2 + cos(a + w) * D, y: D / 2 + sin(a + w) * D))
  }
  let rayShape = shape(wedges, fill: theme.ray); rayShape.frame = rays.bounds
  rays.addSublayer(rayShape)
  rays.mask = radialLayer(rays.bounds, [c(0, 1), c(0, 0.35), c(0, 0)], [0.04, 0.48, 1])
  add(rays)
  // 「待ってから出す」は beginTime で待つ（keyTimes で待つと緩急カーブで時刻がずれて早く出る）
  rays.add(kf("opacity", [0, 1], dur: 0.3, at: IMPACT), forKey: nil)
  rays.add(kf("transform.rotation.z", [0, -CGFloat.pi * 2], dur: 9, at: 0, forever: true, ease: .linear), forKey: nil)

  // 文字の後ろの光だまり・横一文字のレンズフレア
  let halo = radialLayer(CGRect(x: W / 2 - W * 0.6, y: H / 2 - H * 0.3, width: W * 1.2, height: H * 0.6),
                         [c(0xffffff), theme.glow, c(0, 0)], [0, 0.18, 0.62])
  halo.opacity = 0.55
  add(halo)
  halo.add(kf("opacity", [0, 1, 0.55], dur: 0.6, at: IMPACT, times: [0, 0.04, 1]), forKey: nil)
  halo.add(kf("transform.scale", [1.6, 1], dur: 0.6, at: IMPACT), forKey: nil)
  let flare = radialLayer(CGRect(x: 0, y: H / 2 - H * 0.006, width: W, height: H * 0.012),
                          [c(0xffffff), theme.glow, c(0, 0)], [0, 0.25, 0.7])
  flare.opacity = 0.35
  add(flare)
  flare.add(kf("opacity", [0, 1, 0.35], dur: 0.9, at: IMPACT, times: [0, 0.03, 1]), forKey: nil)
  flare.add(kf("transform.scale.x", [0.1, 1.2, 1], dur: 0.9, at: IMPACT, times: [0, 0.3, 1]), forKey: nil)

  // 溜めの集中線（形を入れ替えてチラつかせ、叩きつけで消す）
  func speedPath() -> CGPath {
    let p = CGMutablePath(), far = hypot(W, H)
    for _ in 0..<90 {
      let a = R(0, .pi * 2), d = R(0.004, 0.012), r0 = S * R(0.32, 0.55)
      p.move(to: CGPoint(x: mid.x + cos(a) * r0, y: mid.y + sin(a) * r0))
      p.addLine(to: CGPoint(x: mid.x + cos(a - d) * far, y: mid.y + sin(a - d) * far))
      p.addLine(to: CGPoint(x: mid.x + cos(a + d) * far, y: mid.y + sin(a + d) * far))
    }
    return p
  }
  let speed = shape(speedPath(), fill: c(0xffffff, 0.55)); speed.frame = b; speed.opacity = 0
  add(speed)
  let flicker = kf("path", (0..<6).map { _ in speedPath() }, dur: 0.3, at: 0, forever: true)
  flicker.calculationMode = .discrete
  speed.add(flicker, forKey: nil)
  speed.add(kf("opacity", [1, 1], dur: IMPACT, at: 0), forKey: nil)

  // 衝撃波: 輪郭のぼやけた光の輪が一気に広がって消える
  let wave = radialLayer(CGRect(x: mid.x - S * 0.25, y: mid.y - S * 0.25, width: S * 0.5, height: S * 0.5),
                         [c(0, 0), c(0, 0), theme.glow.copy(alpha: 0.5)!, c(0xffffff, 0.9), theme.glow.copy(alpha: 0.3)!, c(0, 0)],
                         [0, 0.55, 0.8, 0.9, 0.95, 1])
  wave.opacity = 0
  add(wave)
  wave.add(kf("transform.scale", [0.2, 7], dur: 0.55, at: IMPACT), forKey: nil)
  wave.add(kf("opacity", [1, 0], dur: 0.55, at: IMPACT, ease: .easeIn, hold: false), forKey: nil)
  // スターバースト: 中心から細く鋭い光の筋が走る
  for deg in [0.0, 28, 62, 90, 118, 152] {
    let arm = CALayer(); arm.position = mid
    arm.transform = CATransform3DMakeRotation(deg * .pi / 180, 0, 0, 1)
    let streak = CAGradientLayer()
    streak.colors = [c(0xffffff, 0), theme.glow, c(0xffffff), theme.glow, c(0xffffff, 0)]
    streak.startPoint = CGPoint(x: 0, y: 0.5); streak.endPoint = CGPoint(x: 1, y: 0.5)
    streak.bounds = CGRect(x: 0, y: 0, width: hypot(W, H) * (deg == 0 ? 1 : 0.6), height: S * 0.005)
    streak.opacity = 0
    arm.addSublayer(streak)
    add(arm)
    streak.add(kf("transform.scale.x", [0.05, 1], dur: 0.35, at: IMPACT), forKey: nil)
    streak.add(kf("opacity", [1, 0], dur: 0.7, at: IMPACT, ease: .easeIn, hold: false), forKey: nil)
  }

  // ---- ロゴ: 太さ違いの縁取りを重ねてクローム＋ベベルにする ----
  var skew = CGAffineTransform(a: 1, b: 0, c: tan(12 * .pi / 180), d: 1, tx: 0, ty: 0) // 斜体
  let raw = textPath(text).copy(using: &skew)!
  let rb = raw.boundingBoxOfPath
  let k = min(W * 0.9 / (rb.width + 70), H * 0.42 / (rb.height + 70))   // 画面幅いっぱいに
  var fit = CGAffineTransform(translationX: mid.x, y: mid.y).scaledBy(x: k, y: k).translatedBy(x: -rb.midX, y: -rb.midY)
  let path = raw.copy(using: &fit)!, tb = path.boundingBoxOfPath, pad = 40 * k
  // 縁取りの太さ（フォント 200pt 基準）。太すぎると画数の多い漢字や濁点がつぶれる
  let wO = 40 * k, wC = 31 * k, wE = 18 * k, wL = 6 * k
  let logo = CALayer(); logo.frame = b
  let pulse = CALayer(); pulse.frame = b       // 動かない文字の重ね合わせ: 1枚の画像に焼き付けて使い回す
  pulse.shouldRasterize = true; pulse.rasterizationScale = scale
  let fx = CALayer(); fx.frame = b              // 動く光（光の帯・白光り）は焼き付けずに別にする
  logo.addSublayer(pulse); logo.addSublayer(fx)
  for (dx, dy) in [(10.0, -22.0), (5.0, -11.0)] {                    // 押し出しの厚み
    let ex = shape(path, fill: theme.outer, stroke: theme.outer, width: wO)
    ex.frame = b.offsetBy(dx: dx * k, dy: dy * k)
    add(ex, pulse)
  }
  let outer = shape(path, fill: theme.outer, stroke: theme.outer, width: wO); outer.frame = b
  outer.shadowPath = path.copy(strokingWithWidth: wO, lineCap: .round, lineJoin: .round, miterLimit: 10)
  outer.shadowOpacity = 0.8; outer.shadowRadius = 12 * k; outer.shadowOffset = CGSize(width: 0, height: -16 * k)
  add(outer, pulse)
  add(gradientShape(path, tb.insetBy(dx: -pad, dy: -pad), chrome, [0, 0.3, 0.48, 0.52, 0.8, 1], stroke: wC), pulse)
  add(gradientShape(path, tb.insetBy(dx: -pad, dy: -pad), theme.edge, [0, 0.5, 1], stroke: wE), pulse)
  let line = shape(path, stroke: theme.line, width: wL); line.frame = b
  add(line, pulse)
  add(gradientShape(path, tb, theme.fill, theme.fill.count == 4 ? [0, 0.42, 0.5, 1] : nil, diag: kakutei), pulse)
  if kakutei { // 確定演出: 上半分の光沢の代わりに、斜めに細い光の筋を入れてギラつかせる
    add(gradientShape(path, tb, [0, 0, 0.6, 0, 0, 0.45, 0, 0].map { c(0xffffff, $0) }, [0, 0.27, 0.31, 0.35, 0.62, 0.65, 0.68, 1], diag: true), pulse)
  } else {
    add(gradientShape(path, tb, [c(0xffffff, 0.75), c(0xffffff, 0.1), c(0xffffff, 0)], [0, 0.45, 0.46]), pulse) // 上半分の光沢
  }
  // 光の帯が文字の上を往復
  let shineBox = CALayer(); shineBox.frame = tb.insetBy(dx: -pad, dy: -pad)
  var toBox = CGAffineTransform(translationX: -shineBox.frame.minX, y: -shineBox.frame.minY)
  shineBox.mask = shape(path.copy(using: &toBox)!, fill: .black, stroke: .black, width: wE)
  let band = CAGradientLayer()
  band.colors = [c(0xffffff, 0), c(0xffffff, 0.95), c(0xffffff, 0)]
  band.startPoint = CGPoint(x: 0, y: 0.5); band.endPoint = CGPoint(x: 1, y: 0.5)
  band.bounds = CGRect(x: 0, y: 0, width: 160 * k, height: shineBox.bounds.height * 1.6)
  band.position = CGPoint(x: -1000 * k, y: shineBox.bounds.midY)
  band.transform = CATransform3DMakeRotation(-0.35, 0, 0, 1)
  shineBox.addSublayer(band)
  add(shineBox, fx)
  band.add(kf("position.x", [-200 * k, shineBox.bounds.width + 200 * k], dur: 0.65, at: IMPACT + 0.35, forever: !kakutei, ease: .easeInEaseOut), forKey: nil) // 確定演出は1回だけ
  // 叩きつけの瞬間だけ文字を白く光らせる
  let hot = shape(path, fill: .white, stroke: .white, width: wO); hot.frame = b; hot.opacity = 0
  add(hot, fx)
  hot.add(kf("opacity", [1, 0], dur: 0.35, at: IMPACT, hold: false), forKey: nil)
  add(logo)
  // 中心の奥から加速して飛んできて、叩きつけの瞬間に少し行き過ぎてから収まる
  let fly = kf("transform.scale", [0.05, 1.18, 0.94, 1.03, 1], dur: 0.5, at: IMPACT - 0.15, times: [0, 0.3, 0.55, 0.78, 1])
  fly.timingFunction = nil // 全体の緩急は外す（かけると keyTimes の時刻がずれる）。区間ごとに付ける
  fly.timingFunctions = [CAMediaTimingFunctionName.easeIn, .easeOut, .easeInEaseOut, .easeInEaseOut].map { CAMediaTimingFunction(name: $0) }
  logo.add(fly, forKey: nil)
  logo.add(kf("opacity", [0, 1], dur: 0.08, at: IMPACT - 0.15), forKey: nil)
  for l in [pulse, fx] {
    l.add(kf("transform.scale", [1, 1.035], dur: 0.14, at: IMPACT + 0.5, forever: !kakutei, reverse: true, ease: .easeInEaseOut), forKey: nil) // 確定演出は1回だけ
  }

  // ---- 粒子 ----
  func cell(_ img: CGImage, _ color: CGColor, rate: Float, life: Float, v: CGFloat, vr: CGFloat, scale: CGFloat) -> CAEmitterCell {
    let e = CAEmitterCell()
    e.contents = img; e.color = color; e.birthRate = rate; e.lifetime = life; e.lifetimeRange = life * 0.4
    e.velocity = v; e.velocityRange = vr; e.scale = scale; e.scaleRange = scale * 0.6
    return e
  }
  // 叩きつけの火花（中心から全方向、加算合成で光る）
  let burst = CAEmitterLayer()
  burst.frame = b; burst.emitterPosition = mid; burst.emitterShape = .point; burst.renderMode = .additive; burst.birthRate = 0
  burst.emitterCells = theme.spark.flatMap { col -> [CAEmitterCell] in
    let dot = cell(dotImg, col, rate: 900, life: 1.1, v: S * 0.9, vr: S * 0.7, scale: 0.22)
    dot.emissionRange = .pi * 2; dot.yAcceleration = -S * 0.9; dot.alphaSpeed = -0.8; dot.scaleSpeed = -0.12
    let st = cell(starImg, col, rate: 120, life: 1.4, v: S * 0.6, vr: S * 0.5, scale: 0.5)
    st.emissionRange = .pi * 2; st.yAcceleration = -S * 0.5; st.alphaSpeed = -0.6; st.spin = 3; st.spinRange = 6
    return [dot, st]
  }
  add(burst)
  // 余韻: 上から舞い落ちる金のきらめきと光の粒
  let glitter = CAEmitterLayer()
  glitter.frame = b; glitter.emitterPosition = CGPoint(x: W / 2, y: H + 30); glitter.emitterShape = .line
  glitter.emitterSize = CGSize(width: W, height: 1); glitter.renderMode = .additive; glitter.birthRate = 0
  glitter.emitterCells = theme.spark.flatMap { col -> [CAEmitterCell] in
    let st = cell(starImg, col, rate: kakutei ? 30 : 10, life: 5, v: S * 0.18, vr: S * 0.12, scale: 0.35)
    st.emissionLongitude = -.pi / 2; st.emissionRange = 0.4; st.yAcceleration = -S * 0.05
    st.spin = 2; st.spinRange = 5; st.alphaRange = 0.5
    let dust = cell(dotImg, col, rate: kakutei ? 80 : 25, life: 5, v: S * 0.12, vr: S * 0.08, scale: 0.07)
    dust.emissionLongitude = -.pi / 2; dust.emissionRange = 0.5; dust.alphaRange = 0.6
    return [st, dust]
  }
  add(glitter)
  // 余韻: ふわっと漂う光の玉（ボケ）
  let bokeh = CAEmitterLayer()
  bokeh.frame = b; bokeh.emitterPosition = mid; bokeh.emitterShape = .rectangle; bokeh.emitterMode = .surface
  bokeh.emitterSize = b.size; bokeh.renderMode = .additive; bokeh.birthRate = 0
  bokeh.emitterCells = [theme.glow, theme.spark[0]].map { col in
    let e = cell(bokehImg, col.copy(alpha: 0.35)!, rate: 4, life: 2.5, v: S * 0.03, vr: S * 0.02, scale: 1.2)
    e.emissionRange = .pi * 2; e.alphaSpeed = -0.12
    return e
  }
  add(bokeh)

  // 虹枠（画面の縁で色が回る）
  let fw = S * 0.011
  let frame = CAGradientLayer()
  frame.type = .conic; frame.frame = b; frame.colors = rainbow
  frame.startPoint = CGPoint(x: 0.5, y: 0.5); frame.endPoint = CGPoint(x: 0.5, y: 0)
  let border = CGMutablePath(); border.addRect(b); border.addRect(b.insetBy(dx: fw, dy: fw))
  let fm = shape(border, fill: .black); fm.fillRule = .evenOdd; frame.mask = fm
  add(frame)
  let n = rainbow.count
  let rotated: [[CGColor]] = (0...n).map { i -> [CGColor] in Array(rainbow[(i % n)...]) + Array(rainbow[..<(i % n)]) }
  frame.add(kf("colors", rotated, dur: 1.2, at: 0, forever: true, ease: .linear), forKey: nil)
  frame.add(kf("opacity", [0, 1], dur: 0.2, at: IMPACT), forKey: nil)

  // 白フラッシュ
  let flash = CALayer(); flash.frame = b; flash.backgroundColor = .white; flash.opacity = 0
  add(flash)
  flash.add(kf("opacity", [0.85, 0], dur: 0.3, at: IMPACT, hold: false), forKey: nil)

  var reelFx: [CAEmitterLayer] = [] // 確定演出: リールごとの火花。emitters の 4〜6 番目に並ぶ
  if kakutei {
    // 虹ストロボ: テンパイ中に虹が3回走り、だんだん間隔が詰まる
    let strobe = CAGradientLayer()
    strobe.type = .conic; strobe.frame = b; strobe.colors = rainbow + [rainbow[0]]; strobe.opacity = 0
    strobe.startPoint = CGPoint(x: 0.5, y: 0.5); strobe.endPoint = CGPoint(x: 0.5, y: 0)
    add(strobe)
    for t in [reelStops[1] + 0.25, reelStops[1] + 0.5, reelStops[1] + 0.68] {
      strobe.add(kf("opacity", [0.9, 0], dur: 0.18, at: t, hold: false), forKey: nil)
    }

    // スリーセブン: 画面中央でリールが回り、左・中・右の順に止まって 7 が揃う。揃いを少し見せてから消え、文字に入れ替わる
    let gold = [c(0xfffbe0), c(0xffd84a), c(0xd48a00), c(0x5a3200)]
    let cw = S * 0.15, ch = S * 0.17, gap = S * 0.025
    let panel = CALayer()
    panel.bounds = CGRect(x: 0, y: 0, width: cw * 3 + gap * 4, height: ch + gap * 2); panel.position = mid
    panel.transform = CATransform3DMakeScale(1.6, 1.6, 1); panel.opacity = 0 // 最後は消えている
    panel.backgroundColor = c(0x1a0a00, 0.92); panel.cornerRadius = gap
    panel.borderColor = c(0xffd23f); panel.borderWidth = max(2, S * 0.006)
    add(panel)
    let shown = IMPACT - 0.1 - 0.05 // 出ている時間。0.15 秒で出て、最後の 0.2 秒で膨らみながら消える
    panel.add(kf("opacity", [0, 1, 1, 0], dur: shown, at: 0.05, times: [0, 0.15 / shown, (shown - 0.2) / shown, 1].map { NSNumber(value: $0) }, ease: .linear), forKey: nil)
    panel.add(kf("transform.scale", [1.6, 2.2], dur: 0.2, at: IMPACT - 0.3, ease: .easeIn, hold: false), forKey: nil)
    func symbol(_ s: String, _ cell: CGRect) -> [CALayer] {
      let raw = textPath(s), rb = raw.boundingBoxOfPath
      let k = min(cell.width * 0.78 / rb.width, cell.height * 0.74 / rb.height)
      var fit = CGAffineTransform(translationX: cell.midX, y: cell.midY).scaledBy(x: k, y: k).translatedBy(x: -rb.midX, y: -rb.midY)
      let p = raw.copy(using: &fit)!, seven = s == "7"
      let edge = shape(p, stroke: seven ? c(0xc20000) : c(0x222222), width: 24 * k); edge.frame = CGRect(x: 0, y: 0, width: cw, height: ch * 8)
      return [edge, gradientShape(p, p.boundingBoxOfPath, seven ? gold : chrome)]
    }
    for (i, stop) in reelStops.enumerated() {
      let win = CALayer()
      win.frame = CGRect(x: gap + CGFloat(i) * (cw + gap), y: gap, width: cw, height: ch)
      win.backgroundColor = c(0x0d0600); win.masksToBounds = true; win.cornerRadius = gap * 0.4
      add(win, panel)
      // 図柄の帯。4つで1周し、4番目も 7 なので、0 → -4ch の繰り返しが継ぎ目なく回る
      let strip = CALayer(); strip.anchorPoint = .zero
      strip.bounds = CGRect(x: 0, y: 0, width: cw, height: ch * 8); strip.position = CGPoint(x: 0, y: -ch * 4)
      for j in 0..<8 { symbol(["7", "BAR", "★", "◆"][j % 4], CGRect(x: 0, y: CGFloat(j) * ch, width: cw, height: ch)).forEach { add($0, strip) } }
      add(strip, win)
      let spin = kf("position.y", [0, -ch * 4], dur: 0.2, at: 0.05, ease: .linear)
      spin.repeatDuration = stop - 0.05
      strip.add(spin, forKey: nil)
      // 止まるときは少し行き過ぎて戻る（hold=false: 回っている間に最初の値で上書きしない）
      strip.add(kf("position.y", [-ch * 2, -ch * 4.25, -ch * 4], dur: 0.3, at: stop, times: [0, 0.65, 1], hold: false), forKey: nil)
      // 7 で止まった瞬間: 窓が白く光り、周りに光がはじけて金の火花が飛ぶ
      let hit = stop + 0.15
      let jolt = kf("position", (0..<8).map { j -> NSValue in // スロット全体が揺れる
        let m = CGFloat(7 - j) * S * 0.006
        return NSValue(point: NSPoint(x: R(-1, 1) * m, y: R(-1, 1) * m))
      }, dur: 0.3, at: hit, ease: .linear, hold: false)
      jolt.isAdditive = true
      panel.add(jolt, forKey: nil)
      let lit = CALayer(); lit.frame = win.bounds; lit.backgroundColor = c(0xfff1c8); lit.opacity = 0
      add(lit, win)
      lit.add(kf("opacity", [0.8, 0], dur: 0.25, at: hit, hold: false), forKey: nil)
      let pop = radialLayer(win.frame.insetBy(dx: -cw * 0.8, dy: -ch * 0.8), [c(0xffffff), theme.glow, c(0, 0)], [0, 0.3, 1])
      pop.opacity = 0
      add(pop, panel)
      pop.add(kf("opacity", [1, 0], dur: 0.45, at: hit, ease: .easeIn, hold: false), forKey: nil)
      pop.add(kf("transform.scale", [0.6, 1.3], dur: 0.45, at: hit), forKey: nil)
      let fx = CAEmitterLayer()
      fx.frame = panel.bounds; fx.emitterPosition = CGPoint(x: win.frame.midX, y: win.frame.midY)
      fx.emitterShape = .point; fx.renderMode = .additive; fx.birthRate = 0
      fx.emitterCells = theme.spark.flatMap { col -> [CAEmitterCell] in
        let dot = cell(dotImg, col, rate: 500, life: 0.8, v: S * 0.55, vr: S * 0.35, scale: 0.16)
        dot.emissionRange = .pi * 2; dot.yAcceleration = -S * 0.7; dot.alphaSpeed = -1
        let st = cell(starImg, col, rate: 60, life: 1, v: S * 0.4, vr: S * 0.3, scale: 0.4)
        st.emissionRange = .pi * 2; st.yAcceleration = -S * 0.4; st.alphaSpeed = -0.8; st.spin = 3; st.spinRange = 6
        return [dot, st]
      }
      add(fx, panel)
      reelFx.append(fx)
    }
    // テンパイ中は枠が点滅し、揃った瞬間に金に光る
    let blink = kf("borderColor", [c(0xffd23f), c(0xffffff)], dur: 0.1, at: reelStops[1], reverse: true, hold: false)
    blink.repeatDuration = reelStops[2] - reelStops[1]
    panel.add(blink, forKey: nil)
    let shine = CALayer(); shine.frame = panel.bounds; shine.backgroundColor = c(0xfff1c8); shine.opacity = 0; shine.cornerRadius = gap
    add(shine, panel)
    shine.add(kf("opacity", [0.9, 0], dur: 0.5, at: ALIGN, hold: false), forKey: nil)
    let goldFlash = CALayer(); goldFlash.frame = b; goldFlash.backgroundColor = c(0xffd23f); goldFlash.opacity = 0
    add(goldFlash)
    goldFlash.add(kf("opacity", [0.45, 0], dur: 0.35, at: ALIGN, hold: false), forKey: nil)
  }

  // 画面の揺れ・最後のフェードアウト
  let shake = kf("position", (0..<12).map { i -> NSValue in
    let m = CGFloat(11 - i) * 3
    return NSValue(point: NSPoint(x: R(-1, 1) * m, y: R(-1, 1) * m))
  }, dur: 0.45, at: IMPACT, ease: .linear)
  shake.isAdditive = true
  stage.add(shake, forKey: nil)
  let fade = kf("opacity", [1, 0], dur: 0.3, at: END); fade.fillMode = .forwards; fade.isRemovedOnCompletion = false
  stage.add(fade, forKey: nil)
  return (stage, [burst, glitter, bokeh] + reelFx)
}

// ---- サイバー系: ブラウン管が点く → 文字化けが解読される → グリッチ → ブラウン管が消える ----
struct Neon { let main, ghost, bg: CGColor }
let neons: [String: Neon] = [
  "cyber": Neon(main: c(0x00f0ff), ghost: c(0xff2bd6), bg: c(0x03040c, 0.94)),
  "matrix": Neon(main: c(0x39ff7a), ghost: c(0x0a8f3a), bg: c(0x010703, 0.95)),
  "vapor": Neon(main: c(0xff5ad8), ghost: c(0x8f5bff), bg: c(0x10031c, 0.94)),
]
func discrete(_ key: String, _ values: [Any], dur: Double, at: Double) -> CAKeyframeAnimation {
  let a = kf(key, values, dur: dur, at: at, hold: false)
  a.calculationMode = .discrete
  return a
}
func cyberScene(_ b: CGRect, _ scale: CGFloat, _ n: Neon) -> CALayer {
  let W = b.width, H = b.height, S = min(W, H), mid = CGPoint(x: W / 2, y: H / 2)
  let stage = CALayer(); stage.frame = b
  func add(_ l: CALayer, _ to: CALayer) { l.contentsScale = scale; to.addSublayer(l) }
  let glitches = [(IMPACT, 0.28), (IMPACT + 0.55, 0.12)] // グリッチが走る時刻と長さ

  let dim = CALayer(); dim.frame = b; dim.backgroundColor = n.bg
  add(dim, stage)
  dim.add(kf("opacity", [0, 1], dur: 0.1, at: 0), forKey: nil)
  let tube = CALayer(); tube.frame = b // ブラウン管の画面。点くときと消えるときにこの層ごと伸び縮みする
  add(tube, stage)

  // 方眼・周辺減光・上から下へ流れる走査の帯
  let grid = CGMutablePath(), step = S / 12
  for i in -24...24 {
    let x = mid.x + CGFloat(i) * step, y = mid.y + CGFloat(i) * step
    if x >= 0 && x <= W { grid.addRect(CGRect(x: x, y: 0, width: 1, height: H)) }
    if y >= 0 && y <= H { grid.addRect(CGRect(x: 0, y: y, width: W, height: 1)) }
  }
  let g = shape(grid, fill: n.main.copy(alpha: 0.16)); g.frame = b
  add(g, tube)
  add(radialLayer(b, [c(0, 0), c(0, 0.9)], [0.3, 1]), tube)
  let sweep = CAGradientLayer()
  sweep.colors = [n.main.copy(alpha: 0)!, n.main.copy(alpha: 0.14)!, n.main.copy(alpha: 0)!]
  sweep.frame = CGRect(x: 0, y: 0, width: W, height: H * 0.2)
  add(sweep, tube)
  sweep.add(kf("position.y", [H * 1.1, -H * 0.1], dur: 1.1, at: 0, forever: true, ease: .linear), forKey: nil)

  // 文字。最初は文字化けしていて、左から1文字ずつ正しい字に確定していく
  let raw = textPath(text, hiragino), rb = raw.boundingBoxOfPath
  let k = min(W * 0.84 / (rb.width + 40), H * 0.3 / (rb.height + 40))
  var fit = CGAffineTransform(translationX: mid.x, y: mid.y).scaledBy(x: k, y: k).translatedBy(x: -rb.midX, y: -rb.midY)
  let path = raw.copy(using: &fit)!, tb = path.boundingBoxOfPath
  // 化けた字は元の字と同じ幅のものから選ぶ（英字は半角記号、日本語は全角）
  let real = Array(text), wide = Array("アイウエオカキクケコサシスセソタチツテト０１２３４５６７８９＃％＆＠＊？＜＞／＝"), narrow = Array("ABCDEFGHJKMNPQRSTUVWXYZ0123456789#%&@*?<>/=")
  let frames: [CGPath] = (0...12).map { i in
    let shown = real.count * i / 12
    let s = String(real.enumerated().map { j, ch in j < shown || ch == " " ? ch : (ch.isASCII ? narrow : wide).randomElement()! })
    return textPath(s, hiragino).copy(using: &fit)!
  }
  let decode = kf("path", frames, dur: IMPACT - 0.15, at: 0.15)
  decode.calculationMode = .discrete
  let logo = CALayer(); logo.frame = b
  @discardableResult func neon(_ fill: CGColor?, _ stroke: CGColor?, _ w: CGFloat, dx: CGFloat = 0) -> CAShapeLayer {
    let l = shape(path, fill: fill, stroke: stroke, width: w); l.frame = b.offsetBy(dx: dx, dy: 0)
    l.add(decode, forKey: nil)
    add(l, logo)
    return l
  }
  neon(n.main.copy(alpha: 0.14), n.main.copy(alpha: 0.14), 28 * k)     // にじみ（ぼかしの影は重いので太い線で代用）
  neon(nil, n.main.copy(alpha: 0.4), 12 * k)
  let ghost = neon(n.ghost.copy(alpha: 0.9), nil, 0, dx: -7 * k)        // 色ずれ
  let main = neon(n.main, nil, 0, dx: 7 * k)
  neon(c(0xffffff), n.main.copy(alpha: 0.6), 1.5 * k)                   // 芯
  add(logo, tube)
  logo.add(kf("transform.scale", [1.06, 1], dur: 0.2, at: IMPACT), forKey: nil)
  for (t, d) in glitches {
    for (l, amp) in [(ghost, 40 * k), (main, 40 * k), (logo, 14 * k)] {
      let j = discrete("position.x", (0..<8).map { _ in R(-amp, amp) } + [0], dur: d, at: t)
      j.isAdditive = true
      l.add(j, forKey: nil)
    }
  }
  // 横に裂けてずれる帯
  for _ in 0..<5 {
    let h = tb.height * R(0.06, 0.18), y = R(tb.minY, tb.maxY - h)
    let slice = CALayer(); slice.frame = b; slice.opacity = 0
    let m = CALayer(); m.frame = CGRect(x: 0, y: y, width: W, height: h); m.backgroundColor = .black
    slice.mask = m
    let copy = shape(path, fill: [c(0xffffff), n.main, n.ghost].randomElement()!); copy.frame = b
    add(copy, slice)
    add(slice, tube)
    for (t, d) in glitches {
      slice.add(discrete("opacity", (0..<6).map { _ in Bool.random() ? 1.0 : 0.0 } + [0.0], dur: d, at: t), forKey: nil)
      let p = discrete("position.x", (0..<6).map { _ in R(-60, 60) * k } + [0], dur: d, at: t)
      p.isAdditive = true
      slice.add(p, forKey: nil)
    }
  }
  // 照準のような四隅の括弧
  let box = tb.insetBy(dx: -40 * k, dy: -34 * k), L = min(box.width, box.height) * 0.22
  let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
    (box.minX, box.minY, 1, 1), (box.maxX, box.minY, -1, 1), (box.minX, box.maxY, 1, -1), (box.maxX, box.maxY, -1, -1)]
  let br = CGMutablePath()
  for (x, y, sx, sy) in corners {
    br.move(to: CGPoint(x: x + sx * L, y: y)); br.addLine(to: CGPoint(x: x, y: y)); br.addLine(to: CGPoint(x: x, y: y + sy * L))
  }
  let brackets = shape(br, stroke: n.main, width: max(2, 3 * k)); brackets.frame = b; brackets.lineJoin = .miter
  add(brackets, tube)
  brackets.add(kf("transform.scale", [1.25, 1], dur: 0.25, at: IMPACT), forKey: nil)
  brackets.add(kf("opacity", [0, 1], dur: 0.1, at: IMPACT), forKey: nil)
  // 確定の瞬間の発光と走査線
  let flash = CALayer(); flash.frame = b; flash.backgroundColor = n.main; flash.opacity = 0
  add(flash, tube)
  flash.add(kf("opacity", [0.35, 0], dur: 0.18, at: IMPACT, hold: false), forKey: nil)
  let lines = CGMutablePath()
  for y in stride(from: CGFloat(0), to: H, by: 4) { lines.addRect(CGRect(x: 0, y: y, width: W, height: 1.5)) }
  let scan = shape(lines, fill: c(0, 0.28)); scan.frame = b
  add(scan, tube)

  // ブラウン管の点灯（点 → 横線 → 縦に開く）と消灯（その逆）
  func crt(_ l: CALayer, _ key: String, _ values: [CGFloat], dur: Double, at: Double, end: Bool = false) {
    let a = kf(key, values, dur: dur, at: at, ease: end ? .easeIn : .easeOut)
    if end { a.fillMode = .forwards; a.isRemovedOnCompletion = false }
    l.add(a, forKey: nil)
  }
  crt(tube, "transform.scale.x", [0.001, 1], dur: 0.12, at: 0)
  let openY = kf("transform.scale.y", [0.004, 0.004, 1], dur: 0.3, at: 0, times: [0, 0.4, 1])
  openY.timingFunction = nil // 区間ごとに緩急を付ける（全体にかけると keyTimes の時刻がずれる）
  openY.timingFunctions = [CAMediaTimingFunction(name: .linear), CAMediaTimingFunction(name: .easeOut)]
  tube.add(openY, forKey: nil)
  crt(tube, "transform.scale.y", [1, 0.004], dur: 0.12, at: END, end: true)
  crt(tube, "transform.scale.x", [1, 0.001], dur: 0.1, at: END + 0.12, end: true)
  let beam = CALayer(); beam.frame = CGRect(x: 0, y: mid.y - 1.5, width: W, height: 3); beam.backgroundColor = .white; beam.opacity = 0
  add(beam, stage)
  beam.add(kf("opacity", [1, 0], dur: 0.3, at: 0, ease: .easeIn, hold: false), forKey: nil)
  beam.add(kf("transform.scale.x", [0.001, 1], dur: 0.12, at: 0), forKey: nil)
  beam.add(kf("opacity", [1, 1, 0], dur: 0.25, at: END + 0.08, hold: false), forKey: nil)
  crt(beam, "transform.scale.x", [1, 0.001], dur: 0.1, at: END + 0.12, end: true)
  crt(dim, "opacity", [1, 0], dur: 0.15, at: END + 0.15, end: true)
  return stage
}

// ---- 漫画系: 集中線の紙面に、ギザギザの吹き出しと文字が上から叩きつけられる ----
func mangaScene(_ b: CGRect, _ scale: CGFloat) -> CALayer {
  let W = b.width, H = b.height, S = min(W, H), mid = CGPoint(x: W / 2, y: H / 2)
  let stage = CALayer(); stage.frame = b
  func add(_ l: CALayer, _ to: CALayer) { l.contentsScale = scale; to.addSublayer(l) }
  let ink = c(0x111111)

  let paper = CALayer(); paper.frame = b; paper.backgroundColor = c(0xfaf7ee, 0.96)
  add(paper, stage)
  paper.add(kf("opacity", [0, 1], dur: 0.15, at: 0), forKey: nil)
  // 集中線（ずっとチラつかせ、叩きつけで一段締まる）
  func focus() -> CGPath {
    let p = CGMutablePath(), far = hypot(W, H)
    for _ in 0..<170 {
      let a = R(0, .pi * 2), d = R(0.002, 0.008), r0 = S * R(0.3, 0.46)
      p.move(to: CGPoint(x: mid.x + cos(a) * r0, y: mid.y + sin(a) * r0))
      p.addLine(to: CGPoint(x: mid.x + cos(a - d) * far, y: mid.y + sin(a - d) * far))
      p.addLine(to: CGPoint(x: mid.x + cos(a + d) * far, y: mid.y + sin(a + d) * far))
    }
    return p
  }
  let lines = shape(focus(), fill: ink); lines.frame = b
  add(lines, stage)
  let flick = kf("path", (0..<4).map { _ in focus() }, dur: 0.24, at: 0, forever: true)
  flick.calculationMode = .discrete
  lines.add(flick, forKey: nil)
  lines.add(kf("transform.scale", [1.25, 1], dur: 0.25, at: IMPACT), forKey: nil)

  // 文字（少し傾ける）
  var tilt = CGAffineTransform(rotationAngle: 4 * .pi / 180)
  let raw = textPath(text).copy(using: &tilt)!, rb = raw.boundingBoxOfPath
  let k = min(W * 0.72 / (rb.width + 80), H * 0.5 / (rb.height + 80))
  var fit = CGAffineTransform(translationX: mid.x, y: mid.y).scaledBy(x: k, y: k).translatedBy(x: -rb.midX, y: -rb.midY)
  let path = raw.copy(using: &fit)!, tb = path.boundingBoxOfPath
  // ギザギザの吹き出し
  let rx = tb.width * 0.68 + 40 * k, ry = tb.height * 1.05 + 50 * k, spikes = 26
  let bp = CGMutablePath()
  for i in 0..<(spikes * 2) {
    let a = CGFloat(i) * .pi / CGFloat(spikes), r = i % 2 == 0 ? R(1.0, 1.22) : 0.82
    let pt = CGPoint(x: mid.x + cos(a) * rx * r, y: mid.y + sin(a) * ry * r)
    i == 0 ? bp.move(to: pt) : bp.addLine(to: pt)
  }
  bp.closeSubpath()
  let bubble = shape(bp, fill: .white, stroke: ink, width: max(3, 7 * k)); bubble.frame = b; bubble.lineJoin = .miter
  add(bubble, stage)
  bubble.add(kf("transform.scale", [0.2, 1.15, 1], dur: 0.3, at: IMPACT - 0.1, times: [0, 0.5, 1]), forKey: nil)
  bubble.add(kf("opacity", [0, 1], dur: 0.05, at: IMPACT - 0.1), forKey: nil)
  // 黒文字に白フチ・黒フチ、右下に網点風の影
  let logo = CALayer(); logo.frame = b; logo.shouldRasterize = true; logo.rasterizationScale = scale
  let drop = shape(path, fill: c(0x111111, 0.25), stroke: c(0x111111, 0.25), width: 30 * k); drop.frame = b.offsetBy(dx: 12 * k, dy: -12 * k)
  add(drop, logo)
  add({ let l = shape(path, fill: ink, stroke: ink, width: 30 * k); l.frame = b; return l }(), logo)
  add({ let l = shape(path, fill: .white, stroke: .white, width: 20 * k); l.frame = b; return l }(), logo)
  add({ let l = shape(path, fill: ink); l.frame = b; return l }(), logo)
  add(logo, stage)
  // 画面の手前から落ちてきて紙面にめり込む
  let slam = kf("transform.scale", [3.2, 0.92, 1.04, 1], dur: 0.36, at: IMPACT - 0.12, times: [0, 0.33, 0.66, 1])
  slam.timingFunction = nil
  slam.timingFunctions = [CAMediaTimingFunctionName.easeIn, .easeOut, .easeInEaseOut].map { CAMediaTimingFunction(name: $0) }
  logo.add(slam, forKey: nil)
  logo.add(kf("opacity", [0, 1], dur: 0.06, at: IMPACT - 0.12), forKey: nil)

  // ベタフラッシュ（一瞬だけ黒）と揺れ・フェードアウト
  let beta = CALayer(); beta.frame = b; beta.backgroundColor = ink; beta.opacity = 0
  add(beta, stage)
  beta.add(kf("opacity", [0.85, 0], dur: 0.14, at: IMPACT, hold: false), forKey: nil)
  let shake = kf("position", (0..<10).map { i -> NSValue in
    let m = CGFloat(9 - i) * 4
    return NSValue(point: NSPoint(x: R(-1, 1) * m, y: R(-1, 1) * m))
  }, dur: 0.35, at: IMPACT, ease: .linear)
  shake.isAdditive = true
  stage.add(shake, forKey: nil)
  let fade = kf("opacity", [1, 0], dur: 0.3, at: END); fade.fillMode = .forwards; fade.isRemovedOnCompletion = false
  stage.add(fade, forKey: nil)
  return stage
}

func build(_ b: CGRect, _ scale: CGFloat) -> (CALayer, [CAEmitterLayer]) {
  if let n = neons[style] { return (cyberScene(b, scale, n), []) }
  if style == "manga" { return (mangaScene(b, scale), []) }
  return scene(b, scale)
}

#if SNAP
// 確認用ビルド（swiftc -D SNAP）: 最終状態を PNG に書き出す。粒子は描かれない
let (snapStage, _) = build(CGRect(x: 0, y: 0, width: 1600, height: 900), 1)
let ctx = CGContext(data: nil, width: 1600, height: 900, bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
snapStage.render(in: ctx)
try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!
  .write(to: URL(fileURLWithPath: args.count > 3 ? args[3] : "snap.png"))
exit(0)
#endif

// ---- 起動 ----
let app = NSApplication.shared
app.setActivationPolicy(.accessory) // Dock に出さない・フォーカスを奪わない
let activity = ProcessInfo.processInfo.beginActivity(options: [.userInitiated, .latencyCritical], reason: "dopamine-kid")
CATransaction.begin(); CATransaction.setDisableActions(true)
t0 = CACurrentMediaTime() + 0.05
var windows: [NSWindow] = [], emitters: [CAEmitterLayer] = []
for screen in NSScreen.screens {
  let w = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
  w.level = .screenSaver
  w.isOpaque = false
  w.backgroundColor = .clear
  w.ignoresMouseEvents = true // クリックは下のアプリに素通り
  w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
  let view = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
  view.wantsLayer = true
  let (stage, em) = build(view.bounds, screen.backingScaleFactor)
  view.layer!.addSublayer(stage)
  emitters += em
  w.contentView = view
  w.orderFrontRegardless()
  windows.append(w)
}
CATransaction.commit()
let sound = NSSound(contentsOf: dir.appendingPathComponent(neons[style] != nil ? "sfx-cyber.wav" : "sfx.wav"), byReference: true)
DispatchQueue.main.asyncAfter(deadline: .now() + IMPACT - 0.6) { sound?.play() } // 音の「ドン」を叩きつけに合わせる
let reelSounds = kakutei ? reelStops.map { _ in NSSound(contentsOf: dir.appendingPathComponent("sfx-reel.wav"), byReference: true) } : []
for (i, t) in reelStops.enumerated() where kakutei && i > 0 { // 7 で止まるたびの「カッ、キーン」。重なっても鳴るよう1本ずつ別に持つ
  // 1つ目は鳴らさない: 最初の音は出力の立ち上がりで遅れ、無音の先行再生でも直らなかった
  DispatchQueue.main.asyncAfter(deadline: .now() + t + 0.15) { reelSounds[i]?.play() }
}

// 粒子の出しどころ（emitter の birthRate は 0=停止, 1=設定どおり）
func emit(_ i: Int, _ rate: Float, at: Double) {
  DispatchQueue.main.asyncAfter(deadline: .now() + at) {
    CATransaction.begin(); CATransaction.setDisableActions(true)
    for (j, e) in emitters.enumerated() where j % (kakutei ? 6 : 3) == i { // 1画面ぶんの emitter の数で割る
      if rate > 0 { e.beginTime = CACurrentMediaTime() }
      e.birthRate = rate
    }
    CATransaction.commit()
  }
}
emit(0, 1, at: IMPACT); emit(0, 0, at: IMPACT + 0.12)               // 叩きつけの火花
emit(0, 0.5, at: IMPACT + 0.9); emit(0, 0, at: IMPACT + 1.0)        // 追い火花
if kakutei {
  for (i, t) in reelStops.enumerated() { emit(3 + i, 1, at: t + 0.15); emit(3 + i, 0, at: t + 0.25) } // 7 で止まるたびの火花
  emit(0, 1, at: ALIGN); emit(0, 0, at: ALIGN + 0.12)               // 777 が揃ったときの金の火花
}
emit(1, 1, at: IMPACT); emit(2, 1, at: IMPACT)                     // きらめき・ボケ
emit(1, 0, at: END - 0.5); emit(2, 0, at: END - 0.5)
DispatchQueue.main.asyncAfter(deadline: .now() + END + 0.35) { exit(0) }
app.run()
