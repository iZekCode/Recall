//
//  ReviewCardView.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 07/09/26.
//

import UIKit

enum ReviewSwipeDirection {
    case left
    case right
}

protocol ReviewCardViewDelegate: AnyObject {
    func reviewCardView(_ cardView: ReviewCardView, didSwipe direction: ReviewSwipeDirection)
}

final class ReviewCardView: UIView {
    weak var delegate: ReviewCardViewDelegate?
    
    private let cardContainer = UIView()
    private let labelStack = UIStackView()
    private let sideLabel = UILabel()
    private let indexLabel = UILabel()
    private let contentLabel = UILabel()
    private let hintLabel = UILabel()
    
    private var isShowingBack = false
    private var frontText = ""
    private var backText = ""
    private var panGesture: UIPanGestureRecognizer!
    private var swipeThreshold: CGFloat = 120
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
        setupGestures()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        setupConstraints()
        setupGestures()
    }
    
    private func setupViews() {
        cardContainer.layer.cornerRadius = 24
        cardContainer.layer.masksToBounds = true
        cardContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(cardContainer)
        
        sideLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        sideLabel.textColor = UIColor.white.withAlphaComponent(0.85)
        
        indexLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        indexLabel.textColor = UIColor.white.withAlphaComponent(0.85)
        indexLabel.textAlignment = .right
        
        labelStack.axis = .horizontal
        labelStack.distribution = .equalSpacing
        labelStack.translatesAutoresizingMaskIntoConstraints = false
        labelStack.addArrangedSubview(sideLabel)
        labelStack.addArrangedSubview(indexLabel)
        
        contentLabel.font = .systemFont(ofSize: 24, weight: .bold)
        contentLabel.textColor = .white
        contentLabel.numberOfLines = 0
        contentLabel.lineBreakMode = .byWordWrapping
        contentLabel.translatesAutoresizingMaskIntoConstraints = false
        
        hintLabel.text = "Click to flip"
        hintLabel.font = .systemFont(ofSize: 13, weight: .medium)
        hintLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        hintLabel.textAlignment = .center
        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        
        [labelStack, contentLabel, hintLabel].forEach {
            cardContainer.addSubview($0)
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            cardContainer.topAnchor.constraint(equalTo: topAnchor),
            cardContainer.leadingAnchor.constraint(equalTo: leadingAnchor),
            cardContainer.trailingAnchor.constraint(equalTo: trailingAnchor),
            cardContainer.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            labelStack.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 24),
            labelStack.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 24),
            labelStack.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -24),

            contentLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 24),
            contentLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -24),
            contentLabel.centerYAnchor.constraint(equalTo: cardContainer.centerYAnchor),
            
            hintLabel.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -20),
            hintLabel.centerXAnchor.constraint(equalTo: cardContainer.centerXAnchor)
        ])
    }
    
    private func setupGestures() {
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
        panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan))
        addGestureRecognizer(panGesture)
    }
    
    func configure(front: String, back: String, index: Int, total: Int) {
        frontText = front
        backText = back
        isShowingBack = false
        indexLabel.text = "\(index + 1)/\(total)"
        applyFace(animated: false)
        transform = .identity
        alpha = 1
    }
    
    func flip() {
        isShowingBack.toggle()
        applyFace(animated: true)
    }
    
    func animateSwipe(direction: ReviewSwipeDirection, completion: @escaping () -> Void) {
        performSwipeAnimation(direction: direction, completion: completion)
    }
    
    private func applyFace(animated: Bool) {
        let updates = { [weak self] in
            guard let self else { return }
            if self.isShowingBack {
                self.sideLabel.text = "Definition"
                self.contentLabel.text = self.backText
                self.cardContainer.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.85)
            } else {
                self.sideLabel.text = "Word"
                self.contentLabel.text = self.frontText
                self.cardContainer.backgroundColor = .systemBlue
            }
        }
        if animated {
            UIView.transition(with: cardContainer, duration: 0.25, options: .transitionFlipFromLeft, animations: updates)
        } else {
            updates()
        }
    }
    
    @objc private func handleTap() {
        flip()
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: superview)
        switch gesture.state {
        case .changed:
            transform = CGAffineTransform(translationX: translation.x, y: translation.y * 0.2)
                .rotated(by: translation.x / 1200)
        case .ended, .cancelled:
            if translation.x > swipeThreshold {
                performSwipeAnimation(direction: .right) { [weak self] in
                    guard let self else { return }
                    self.delegate?.reviewCardView(self, didSwipe: .right)
                }
            } else if translation.x < -swipeThreshold {
                performSwipeAnimation(direction: .left) { [weak self] in
                    guard let self else { return }
                    self.delegate?.reviewCardView(self, didSwipe: .left)
                }
            } else {
                UIView.animate(withDuration: 0.25) {
                    self.transform = .identity
                }
            }
        default:
            break
        }
    }
    
    private func performSwipeAnimation(direction: ReviewSwipeDirection, completion: @escaping () -> Void) {
        let screenWidth = UIScreen.main.bounds.width
        let targetX: CGFloat = direction == .right ? screenWidth * 1.5 : -screenWidth * 1.5
        let rotation: CGFloat = direction == .right ? 0.4 : -0.4
        UIView.animate(withDuration: 0.3, animations: {
            self.transform = CGAffineTransform(translationX: targetX, y: 0).rotated(by: rotation)
            self.alpha = 0
        }, completion: { _ in
            completion()
        })
    }
}
