//
//  FeedCell.swift
//  SocialMediaApp
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import UIKit

/// Simple presentation cell. Handles only visual layout.
final class FeedCell: UITableViewCell {
    static let reuseID = "FeedCell"

    private let titleLabel = UILabel()
    private let bodyLabel = UILabel()
    private let authorLabel = UILabel()
    private let emailLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) { nil }

    private func setupUI() {
        titleLabel.font = .boldSystemFont(ofSize: 16)
        titleLabel.numberOfLines = 2

        bodyLabel.font = .systemFont(ofSize: 14)
        bodyLabel.textColor = .secondaryLabel
        bodyLabel.numberOfLines = 3

        authorLabel.font = .systemFont(ofSize: 13, weight: .medium)
        authorLabel.textColor = .label

        emailLabel.font = .systemFont(ofSize: 13)
        emailLabel.textColor = .secondaryLabel

        let metaStack = UIStackView(arrangedSubviews: [authorLabel, emailLabel])
        metaStack.axis = .horizontal
        metaStack.spacing = 6

        let vStack = UIStackView(arrangedSubviews: [titleLabel, bodyLabel, metaStack])
        vStack.axis = .vertical
        vStack.spacing = 4
        vStack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(vStack)
        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            vStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            vStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            vStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }

    func configure(title: String, body: String, author: String, email: String) {
        titleLabel.text = title
        bodyLabel.text = body
        authorLabel.text = author
        emailLabel.text = "• \(email)"
    }
}
