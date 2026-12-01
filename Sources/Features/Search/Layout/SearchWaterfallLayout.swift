import UIKit

protocol SearchWaterfallLayoutDelegate: AnyObject {
    func waterfallLayout(_ layout: SearchWaterfallLayout, heightForItemAt indexPath: IndexPath, width: CGFloat)
        -> CGFloat
    func headerHeight(for layout: SearchWaterfallLayout, width: CGFloat) -> CGFloat
}

/// 每张卡片放入当前高度最短的列，列数随搜索页的实际宽度调整。
final class SearchWaterfallLayout: UICollectionViewLayout {
    weak var delegate: SearchWaterfallLayoutDelegate?

    private var itemAttributes: [UICollectionViewLayoutAttributes] = []
    private var headerAttributes: UICollectionViewLayoutAttributes?
    private var contentHeight: CGFloat = 0
    private let spacing: CGFloat = 12
    private let horizontalInset: CGFloat = 20

    override var collectionViewContentSize: CGSize {
        return CGSize(width: collectionView?.bounds.width ?? 0, height: contentHeight)
    }

    override func prepare() {
        super.prepare()
        itemAttributes.removeAll(keepingCapacity: true)
        headerAttributes = nil
        contentHeight = 0
        guard let collectionView, collectionView.bounds.width > 0, collectionView.numberOfSections > 0 else { return }

        let width = collectionView.bounds.width
        let headerHeight = delegate?.headerHeight(for: self, width: width) ?? 0
        let header = UICollectionViewLayoutAttributes(
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            with: IndexPath(item: 0, section: 0)
        )
        header.frame = CGRect(x: 0, y: 0, width: width, height: headerHeight)
        headerAttributes = header

        let columnCount = max(2, min(4, Int(width / 230)))
        let availableWidth = width - horizontalInset * 2 - CGFloat(columnCount - 1) * spacing
        let itemWidth = floor(availableWidth / CGFloat(columnCount))
        // 各列从热词头部下方开始，独立累计高度。
        var columnHeights = Array(repeating: headerHeight, count: columnCount)

        for item in 0..<collectionView.numberOfItems(inSection: 0) {
            let indexPath = IndexPath(item: item, section: 0)
            // 优先填入最短列，避免卡片高度不同造成整行留白。
            let column = columnHeights.indices.min { columnHeights[$0] < columnHeights[$1] } ?? 0
            let itemHeight = delegate?.waterfallLayout(self, heightForItemAt: indexPath, width: itemWidth) ?? 240
            let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
            attributes.frame = CGRect(
                x: horizontalInset + CGFloat(column) * (itemWidth + spacing),
                y: columnHeights[column],
                width: itemWidth,
                height: itemHeight
            )
            itemAttributes.append(attributes)
            columnHeights[column] = attributes.frame.maxY + spacing
        }
        contentHeight = (columnHeights.max() ?? headerHeight) + 20
    }

    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        // 只返回当前可见区域的布局属性。
        var attributes = itemAttributes.filter { $0.frame.intersects(rect) }
        if let headerAttributes, headerAttributes.frame.intersects(rect) {
            attributes.append(headerAttributes)
        }
        return attributes
    }

    override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        guard itemAttributes.indices.contains(indexPath.item) else { return nil }
        return itemAttributes[indexPath.item]
    }

    override func layoutAttributesForSupplementaryView(
        ofKind elementKind: String,
        at indexPath: IndexPath
    ) -> UICollectionViewLayoutAttributes? {
        return elementKind == UICollectionView.elementKindSectionHeader ? headerAttributes : nil
    }

    // 宽度变化才重排列数，普通纵向滚动复用已有布局。
    override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        return newBounds.width != collectionView?.bounds.width
    }
}
