import UIKit

class ScrollableRulerScaleView: UIView, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    private let minValue = 10
    private let maxValue = 150
    private var step: Int = 1 {
        didSet { reset() }
    }

    private var selectedIndex: Int = 0 {
        didSet { updateWeightLabel() }
    }

     var currentWeight: Int {
        return minValue + (selectedIndex * step)
    }

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 1
        layout.itemSize = CGSize(width: 5, height: 250)
        let padding: CGFloat = (self.frame.width - layout.itemSize.width) / 2 + 5
        layout.sectionInset = UIEdgeInsets(top: 0, left: padding, bottom: 0, right: padding)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.showsHorizontalScrollIndicator = false
        cv.backgroundColor = .clear
        cv.delegate = self
        cv.dataSource = self
        cv.register(RulerCell.self, forCellWithReuseIdentifier: RulerCell.identifier)
        return cv
    }()

    private let weightLabel: UILabel = {
        let label = UILabel()
        label.font = .boldSystemFont(ofSize: 24)
        label.textColor = .systemGreen
        label.textAlignment = .center
        return label
    }()

    private let centerPointerView: UIView = {
        let view = UIView()
        let arrow = UIImageView(image: UIImage(systemName: "arrowtriangle.up.fill"))
        arrow.tintColor = .systemGreen
        view.addSubview(arrow)
        arrow.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            arrow.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            arrow.topAnchor.constraint(equalTo: view.topAnchor)
        ])
        return view
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        updateWeightLabel()
       // scrollToMiddle()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        updateWeightLabel()
      //  scrollToMiddle()
    }

    private func setupViews() {
        addSubviews(weightLabel, collectionView, centerPointerView)
        setupConstraints()
        centerPointerView.layer.zPosition = 1
    }

    private func setupConstraints() {
        collectionView.bounces = false
            collectionView.alwaysBounceVertical = false
        weightLabel.translatesAutoresizingMaskIntoConstraints = false
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        centerPointerView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            weightLabel.topAnchor.constraint(equalTo: topAnchor, constant: 30),
            weightLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            collectionView.topAnchor.constraint(equalTo: weightLabel.bottomAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            collectionView.heightAnchor.constraint(equalToConstant: 250),
            centerPointerView.centerXAnchor.constraint(equalTo: centerXAnchor),
            centerPointerView.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor),
            centerPointerView.widthAnchor.constraint(equalToConstant: 30),
            centerPointerView.heightAnchor.constraint(equalToConstant: 120)
        ])
    }

    private func scrollToMiddle() {
        let totalItems = (maxValue - minValue) / step + 1
        let middleIndex = totalItems / 2
        collectionView.scrollToItem(at: IndexPath(item: middleIndex, section: 0), at: .centeredHorizontally, animated: false)
        selectedIndex = middleIndex
        updateWeightLabel()
    }

    private func updateWeightLabel() {
        weightLabel.text = "\(currentWeight) kg"
    }

    private func reset() {
        collectionView.reloadData()
        scrollToMiddle()
    }

    // MARK: - UICollectionViewDataSource
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return (maxValue - minValue) / step + 1
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: RulerCell.identifier, for: indexPath) as! RulerCell
        cell.configure(with: minValue + (indexPath.item * step), isCenter: indexPath.item == selectedIndex)
        return cell
    }

    // MARK: - UICollectionViewDelegate

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        selectedIndex = indexPath.item
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let centerPoint = self.convert(centerPointerView.center, to: collectionView)
        
        // Find the nearest item to the centerPointerView
        if let indexPath = collectionView.indexPathForItem(at: centerPoint) {
            selectedIndex = indexPath.item
        }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        snapToNearestValue()
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate { snapToNearestValue() }
    }

    private func snapToNearestValue() {
        let centerPoint = self.convert(centerPointerView.center, to: collectionView)
        if let indexPath = collectionView.indexPathForItem(at: centerPoint) {
            collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
            selectedIndex = indexPath.item
        }
    }

    func setStepValue(_ newStep: Int) {
        step = newStep
    }
}

// Helper to add multiple subviews
private extension UIView {
    func addSubviews(_ views: UIView...) {
        views.forEach { addSubview($0) }
    }
}

// RulerCell Class
class RulerCell: UICollectionViewCell {
    static let identifierr = "RulerCell"

    private let lineView: UIView = {
        let view = UIView()
        return view
    }()

    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12)
        label.textColor = .systemGreen
        label.textAlignment = .center
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubviews(lineView, valueLabel)
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private var lineHeightConstraint: NSLayoutConstraint!

    private func setupConstraints() {
        lineView.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.translatesAutoresizingMaskIntoConstraints = false

        lineHeightConstraint = lineView.heightAnchor.constraint(equalToConstant: 15)

        NSLayoutConstraint.activate([
            lineView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            lineView.topAnchor.constraint(equalTo: contentView.topAnchor),
            lineView.widthAnchor.constraint(equalToConstant: 2),
            lineHeightConstraint,

            valueLabel.topAnchor.constraint(equalTo: lineView.bottomAnchor, constant: 4),
            valueLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }

    func configure(with value: Int, isCenter: Bool) {
        if value % 10 == 0 {
            lineView.backgroundColor = .systemGreen
            lineHeightConstraint.constant = 30
            valueLabel.text = "\(value)"
            valueLabel.isHidden = false
        } else {
            lineView.backgroundColor = .lightGray
            lineHeightConstraint.constant = 15
            valueLabel.isHidden = true
        }
    }
}
