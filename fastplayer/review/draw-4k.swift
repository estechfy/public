// 4K検証用の山並みとゴンドラ。原画を別々に描き、動画化時に異なる速度で動かす。
import AppKit

let folder = URL(fileURLWithPath: CommandLine.arguments[1])
func canvas(_ name: String, _ w: Int, _ h: Int, _ draw: () -> Void) throws {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: w * 4, bitsPerPixel: 32)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSColor.clear.setFill()
    NSRect(x: 0, y: 0, width: w, height: h).fill(using: .copy)
    draw()
    NSGraphicsContext.restoreGraphicsState()
    try rep.representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent(name+".png"))
}
func ink(_ n: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(n >> 16) / 255, green: CGFloat((n >> 8) & 255) / 255, blue: CGFloat(n & 255) / 255, alpha: 1)
}
func box(_ x: Double,_ y: Double,_ w: Double,_ h: Double,_ r: Double,_ c: Int) {
    ink(c).setFill()
    NSBezierPath(roundedRect: NSRect(x:x,y:y,width:w,height:h), xRadius:r, yRadius:r).fill()
}
func path(_ pts: [(Double,Double)],_ c: Int,_ stroke: Double = 0) {
    let p = NSBezierPath()
    for (i, v) in pts.enumerated() {
        let point = NSPoint(x:v.0, y:v.1)
        if i == 0 { p.move(to:point) } else { p.line(to:point) }
    }
    if stroke > 0 { ink(c).setStroke(); p.lineWidth=stroke; p.stroke() }
    else { ink(c).setFill(); p.close(); p.fill() }
}
func circle(_ x:Double,_ y:Double,_ r:Double,_ c:Int) {
    ink(c).setFill()
    NSBezierPath(ovalIn: NSRect(x:x-r,y:y-r,width:2*r,height:2*r)).fill()
}
func label(_ text:String,_ x:Double,_ y:Double,_ size:Double,_ c:Int) {
    (text as NSString).draw(at:NSPoint(x:x,y:y),withAttributes:[
        .font:NSFont.monospacedSystemFont(ofSize:size,weight:.medium), .foregroundColor:ink(c)])
}
let dark = 0x112c3c, ivory = 0xfff0cd, red = 0xe85532
var seed: UInt64 = 381
func rnd() -> Double {
    seed = seed &* 6364136223846793005 &+ 1
    return Double(seed >> 32) / 4294967296
}
try canvas("ridge",4800,2160) {
    NSGradient(colors:[ink(0xffb979),ink(0xffdcab),ink(0x84c8cf),ink(0x317a95)])!
        .draw(in:NSRect(x:0,y:400,width:4800,height:1760),angle:90)
    circle(3390,1590,306,0xfff7cf)
    for _ in 0..<33 {
        let x=rnd()*4950-190, y=1230+rnd()*545
        box(x,y,70+rnd()*500,2+rnd()*5,3,0xffedc0)
    }
    for (x,y,h) in [(0.0,340.0,1320.0),(850,300,1570),(1910,200,1020),(2430,180,1250),(3900,230,1420),(4750,200,1140)] {
        path([(x-h,y),(x-286,y+h-353),(x-187,y+h-302),(x,y+h),(x+146,y+h-200),(x+196,y+h-186),(x+h,y)],0x678997)
        path([(x-1,y+h),(x+146,y+h-200),(x+196,y+h-186),(x+h,y),(x-160,y),(x+42,y+h-235)],0x9eaeb0)
        path([(x-262,y+h-344),(x-187,y+h-302),(x,y+h),(x+146,y+h-200),(x+196,y+h-186),(x+340,y+h-365),(x+108,y+h-261),(x+145,y+h-333),(x-5,y+h-120),(x-80,y+h-301),(x-92,y+h-215)],ivory)
    }
    for j in 0..<4 {
        let col=[0x42788a,0x29596b,0x163e52,0x0b2938][j]
        var points:[(Double,Double)] = [(0,0)]
        for i in 0...240 {
            let x=Double(i*20)
            let y=795-Double(j*228)+155*sin(x/540+Double(j)*1.82)+70*cos(x/298)+rnd()*24
            points.append((x,y))
            let h=Double(35+j*64)*(0.18+0.95*rnd())
            for k in 0...4 {
                let base=y-26+h*Double(k)*0.18
                let d=h*(0.25-Double(k)*0.034)
                path([(x-d,base),(x,base+h*0.4),(x+d,base)],col)
            }
        }
        points.append((4800,0)); path(points,col)
    }
    for offset in [0.0,48.0] {
        path([(0,1160+offset),(4800,1760+offset)],dark,offset==0 ? 8:3)
    }
    for i in 0..<36 {
        let x=Double(i)*154, y=1160+x/8
        path([(x,y),(x+4,y+48)],dark,3)
    }
}
try canvas("cabin",640,720) {
    path([(319,690),(404,615),(313,495)],dark,30)
    path([(319,690),(404,615),(313,495)],0x73959a,6)
    for i in -2...2 {
        let x=320.0+Double(i*40), y=688.0+Double(i*5)
        circle(x,y,18,dark); circle(x,y,10,0x759398); circle(x,y,4,ivory)
    }
    path([(228,657),(423,681)],dark,11)
    box(212,472,215,54,16,dark); box(48,24,544,470,64,dark)
    box(57,36,526,454,55,red); box(57,151,526,291,25,ivory)
    box(71,169,498,255,15,dark)
    for i in 0...3 {
        let x=84.0+Double(i*123)
        box(x,182,103,229,9,0x347189)
        path([(x,219),(x+103,362),(x+103,401),(x+98,407),(x,271)],0x71b1bb)
        path([(x,203),(x+103,346)],0xc3ded1,2)
        box(x,348,103,6,0,dark)
    }
    box(49,442,542,12,4,0xad392b); box(65,477,510,9,4,ivory)
    box(78,137,483,4,1,ivory)
    label("ALPINE  /  07",104,72,42,ivory)
    label("NORTH RIDGE    2 840 m",108,57,13,ivory)
    for i in 0...20 {
        let x=462.0+Double(i*4)
        path([(x,66),(x+12,127)],ivory,Double(1+i/9))
    }
    for i in 0...11 { circle(97+Double(i*40),159,2,dark) }
}
