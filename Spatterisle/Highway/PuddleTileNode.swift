import SpriteKit

/// A wet tile on the asphalt. The chicken reflection is parented here when the sprite stands over it.
final class PuddleTileNode: SKNode {
    let tile: PuddleTile
    private let bowl: SKShapeNode

    init(tile: PuddleTile, muted: UIColor, ink: UIColor) {
        self.tile = tile
        bowl = SKShapeNode(ellipseOf: CGSize(width: Chrome.hero + Chrome.gap, height: Chrome.pad))
        super.init()
        bowl.fillColor = muted.withAlphaComponent(0.45)
        bowl.strokeColor = ink.withAlphaComponent(0.55)
        bowl.lineWidth = Chrome.hairline
        addChild(bowl)
        name = "puddle"
    }

    required init?(coder: NSCoder) {
        // Tiles are built by the highway scene, never from an archive.
        return nil
    }
}
