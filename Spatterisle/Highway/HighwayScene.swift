import AVFAudio
import SpriteKit
import UIKit

/// The only custom-drawn surface. Sky, wet road, and foreground rain stay inside this scene.
final class HighwayScene: SKScene {
    private let landscape = SKSpriteNode(imageNamed: "RainVillage")
    private let islandLayer = SKNode()
    private let puddleLayer = SKNode()
    private let ghost = SKShapeNode(rectOf: CGSize(width: Chrome.chip, height: Chrome.block))
    private let chicken = SKNode()
    private let reflection = SKNode()
    private let rainLayer = SKNode()
    private var streaks: [SKShapeNode] = []
    private var puddleNodes: [PuddleTileNode] = []
    private var builtSize: CGSize = .zero
    private var builtPads = -1
    private var model = Highway.opening(dayKey: 0)
    private var puddles: [PuddleTile] = []
    private var band: RainBand = .medium
    private var reduceMotion = false
    private var flightProgress: Double = 0
    private var flying = false
    private var palette = SceneInk(
        bg: .black,
        surface: .darkGray,
        ink: .white,
        accent: .orange,
        muted: .gray
    )
    private var rainTick = 0

    override func didMove(to view: SKView) {
        if ProcessInfo.processInfo.environment["GF_SILENT_QA"] == "1" { audioEngine.mainMixerNode.outputVolume = 0 }
        backgroundColor = palette.bg
        anchorPoint = CGPoint(x: 0, y: 0)
        scaleMode = .resizeFill
        if landscape.parent == nil {
            installLayers()
        }
        resizeLayers()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        guard size.width > 1, size.height > 1 else { return }
        resizeLayers()
        layoutActors()
    }

    func sync(
        model: Highway,
        puddles: [PuddleTile],
        band: RainBand,
        reduceMotion: Bool,
        flying: Bool,
        flightProgress: Double,
        palette: SceneInk
    ) {
        self.model = model
        self.puddles = puddles
        self.band = band
        self.reduceMotion = reduceMotion
        self.flying = flying
        self.flightProgress = flightProgress
        self.palette = palette
        backgroundColor = palette.bg
        if landscape.parent == nil {
            installLayers()
        }
        if size.width > 1 {
            resizeLayers()
            layoutActors()
        }
    }

    func advance() {
        guard size.width > 1 else { return }
        rainTick += 1
        stepRain()
        layoutActors()
    }

    private func installLayers() {
        landscape.zPosition = -2
        landscape.texture?.filteringMode = .nearest
        addChild(landscape)
        addChild(islandLayer)
        addChild(puddleLayer)
        ghost.fillColor = palette.accent
        ghost.strokeColor = palette.accent
        ghost.lineWidth = Chrome.hairline
        addChild(ghost)
        addChild(chicken)
        reflection.yScale = -1
        reflection.alpha = 0.24
        addChild(reflection)
        rainLayer.zPosition = 8
        addChild(rainLayer)
    }

    private func resizeLayers() {
        guard size != builtSize || islandLayer.children.isEmpty else { return }
        builtSize = size
        if let texture = landscape.texture {
            let original = texture.size()
            let scale = max(size.width / max(original.width, 1), size.height / max(original.height, 1))
            landscape.size = CGSize(width: original.width * scale, height: original.height * scale)
            landscape.position = CGPoint(x: size.width / 2, y: size.height / 2)
        }
        rebuildStreaks()
        rebuildPads()
        dressChicken()
    }

    private func dressChicken() {
        chicken.removeAllChildren()
        reflection.removeAllChildren()
        let body = chickenBody()
        chicken.addChild(body)
        if let copy = body.copy() as? SKNode {
            reflection.addChild(copy)
        }
    }

    private func chickenBody() -> SKNode {
        let texture = SKTexture(imageNamed: "RunnerCutout")
        let side = texture.size()
        if side.width > 8, side.width < 4096, side.height > 8 {
            let sprite = SKSpriteNode(texture: texture)
            let width = min(105, max(54, size.width * 0.15))
            sprite.size = CGSize(width: width, height: width * side.height / side.width)
            sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
            sprite.xScale = -1
            texture.filteringMode = .nearest
            return sprite
        }
        let root = SKNode()
        let torso = SKShapeNode(
            rectOf: CGSize(width: Chrome.block + Chrome.gap, height: Chrome.gutter),
            cornerRadius: Chrome.chip
        )
        torso.fillColor = palette.ink
        torso.strokeColor = palette.accent
        torso.lineWidth = Chrome.hairline
        let head = SKShapeNode(circleOfRadius: Chrome.gap)
        head.fillColor = palette.ink
        head.strokeColor = palette.accent
        head.lineWidth = Chrome.hairline
        head.position = CGPoint(x: Chrome.pad, y: Chrome.gap)
        let beak = SKShapeNode(
            rectOf: CGSize(width: Chrome.gap, height: Chrome.unit),
            cornerRadius: Chrome.chip
        )
        beak.fillColor = palette.accent
        beak.strokeColor = palette.accent
        beak.position = CGPoint(x: Chrome.gutter + Chrome.unit, y: Chrome.gap)
        root.addChild(torso)
        root.addChild(head)
        root.addChild(beak)
        return root
    }

    private func rebuildStreaks() {
        rainLayer.removeAllChildren()
        streaks.removeAll()
        let count: Int
        switch band {
        case .slow: count = 16
        case .medium: count = 28
        case .dash: count = 40
        }
        for index in 0..<count {
            let drop = SKShapeNode(rectOf: CGSize(width: Chrome.hairline, height: Chrome.pad))
            drop.fillColor = palette.ink
            drop.strokeColor = palette.ink
            drop.alpha = 0.55
            drop.zRotation = -0.45
            let column = CGFloat(index % 8) / 8
            let row = CGFloat(index / 8) / 5
            drop.position = CGPoint(x: column * size.width, y: row * size.height)
            drop.name = "streak-\(index)"
            rainLayer.addChild(drop)
            streaks.append(drop)
        }
    }

    private func rebuildPads() {
        islandLayer.removeAllChildren()
        puddleLayer.removeAllChildren()
        puddleNodes.removeAll()
        let last = model.islandIndex + 3
        builtPads = last
        let width = CGFloat(HighwayLaw.padHalfWidth * 2) * size.width / CGFloat(HighwayLaw.islandSpacing * Chrome.laneSpans)
        for index in max(0,model.islandIndex - 2)...last {
            let pad = SKShapeNode(
                rectOf: CGSize(width: width, height: max(6, width * 0.12)),
                cornerRadius: Chrome.chip
            )
            pad.fillColor = UIColor(red: 0.11, green: 0.20, blue: 0.23, alpha: 1)
            pad.strokeColor = palette.muted
            pad.lineWidth = Chrome.hairline
            pad.name = "pad-\(index)"
            islandLayer.addChild(pad)
        }
        for tile in puddles {
            let node = PuddleTileNode(tile: tile, muted: palette.muted, ink: palette.ink)
            puddleLayer.addChild(node)
            puddleNodes.append(node)
        }
    }

    private func layoutActors() {
        if builtPads != model.islandIndex + 3 {
            rebuildPads()
        }
        let origin = HighwayLaw.island(at: model.islandIndex).centerX
        let span = flying ? model.jumpDistance * flightProgress : 0
        let chickenWorld = origin + span
        let aimed = HighwayLaw.jumpDistance(wetCharge: model.wetCharge.value)
        let ghostWorld = origin + aimed
        let inRange = model.wetCharge.value >= HighwayLaw.minCharge
            && HighwayLaw.padHit(fromIsland: model.islandIndex, jumpDistance: aimed)
        let y = size.height * Chrome.roadFraction * 0.72
        let lift = flying && !reduceMotion ? sin(.pi * flightProgress) * min(84, size.height * 0.16) : 0
        chicken.position = CGPoint(x: mapX(chickenWorld), y: y + lift)
        reflection.position = CGPoint(x: chicken.position.x, y: y - Chrome.gap)
        reflection.isHidden = !puddleNodes.contains { abs(mapX($0.tile.laneX) - chicken.position.x) < Chrome.hero }
        ghost.position = CGPoint(x: mapX(ghostWorld), y: y + Chrome.block)
        ghost.isHidden = flying || model.ended
        ghost.fillColor = inRange ? palette.accent : palette.muted
        ghost.strokeColor = ghost.fillColor
        for node in islandLayer.children {
            guard let pad = node as? SKShapeNode, let name = pad.name, name.hasPrefix("pad-") else { continue }
            let index = Int(name.dropFirst(4)) ?? 0
            let world = HighwayLaw.island(at: index).centerX
            pad.position = CGPoint(x: mapX(world), y: y - 3)
            let live = index == model.islandIndex + 1 && inRange
            pad.strokeColor = live ? palette.accent : palette.muted
            pad.lineWidth = live ? Chrome.chip : Chrome.hairline
        }
        for node in puddleNodes {
            node.position = CGPoint(x: mapX(node.tile.laneX), y: y - Chrome.gap)
        }
    }

    private func mapX(_ world: Double) -> CGFloat {
        let origin = HighwayLaw.island(at: model.islandIndex).centerX
        let span = flying ? model.jumpDistance * flightProgress : 0
        let camera = origin + span
        let scale = size.width / CGFloat(HighwayLaw.islandSpacing * Chrome.laneSpans)
        return (CGFloat(world - camera) * scale) + size.width * Chrome.cameraAnchor
    }

    private func stepRain() {
        let speed: CGFloat
        switch band {
        case .slow: speed = Chrome.rainSlow
        case .medium: speed = Chrome.rainMedium
        case .dash: speed = Chrome.rainDash
        }
        if streaks.count != streakCount {
            rebuildStreaks()
        }
        for (index, drop) in streaks.enumerated() {
            if reduceMotion {
                drop.alpha = 0.18
                continue
            }
            var y = drop.position.y - speed
            if y < 0 {
                y = size.height
                drop.position.x = CGFloat((index * 47) % Int(max(size.width, 1)))
            }
            drop.position.y = y
            drop.alpha = 0.24
        }
    }

    private var streakCount: Int {
        switch band {
        case .slow: return 16
        case .medium: return 28
        case .dash: return 40
        }
    }
}
