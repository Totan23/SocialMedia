//
//  FeedViewController.swift
//  SocialMediaApp
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import UIKit

/// UIKit ViewController that observes the ViewModel state and updates the UI accordingly.
final class FeedViewController: UIViewController {
    private let viewModel: FeedViewModel
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let refreshControl = UIRefreshControl()
    private var posts: [Post] = []

    init(viewModel: FeedViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Social Feed"
        view.backgroundColor = .systemBackground

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(FeedCell.self, forCellReuseIdentifier: FeedCell.reuseID)
        tableView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(onRefresh), for: .valueChanged)

        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        bindViewModel()
        viewModel.load()
    }

    /// Observes state changes from the ViewModel.
    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            guard let self else { return }

            switch state {
            case .idle, .loading:
                if !refreshControl.isRefreshing { refreshControl.beginRefreshing() }

            case .loaded(let posts):
                refreshControl.endRefreshing()
                self.posts = posts
                tableView.backgroundView = nil
                tableView.reloadData()

            case .empty:
                refreshControl.endRefreshing()
                posts.removeAll()
                tableView.reloadData()
                showEmptyMessage("No posts available")

            case .failed(let message):
                refreshControl.endRefreshing()
                posts.removeAll()
                tableView.reloadData()
                showError(message)
            }
        }
    }

    @objc private func onRefresh() { viewModel.refresh() }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func showEmptyMessage(_ text: String) {
        let label = UILabel()
        label.text = text
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        tableView.backgroundView = label
    }
}

extension FeedViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { posts.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: FeedCell.reuseID, for: indexPath) as? FeedCell else {
            return UITableViewCell()
        }
        let post = posts[indexPath.row]
        let author = viewModel.authorName(for: post)
        let email = viewModel.authorEmail(for: post)
        cell.configure(title: post.title, body: post.body, author: author, email: email)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let post = posts[indexPath.row]
        
        /// Requirement: tap shows post details in an alert.
        let alert = UIAlertController(title: post.title, message: post.body, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
