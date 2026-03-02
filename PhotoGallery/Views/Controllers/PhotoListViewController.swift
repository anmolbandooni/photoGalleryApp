//
//  PhotoListViewController.swift
//  PhotoGallery
//
//  Created by Anmol Bandooni on 27/02/26.
//

import UIKit

class PhotoListViewController: UIViewController {
    
    private let viewModel = PhotoListViewModel()
    
    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        
        let itemWidth = (UIScreen.main.bounds.width - 24) / 2
        layout.itemSize = CGSize(width: itemWidth, height: itemWidth + 40)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .systemBackground
        cv.register(PhotoCell.self, forCellWithReuseIdentifier: PhotoCell.identifier)
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let emptyStateView: UIView = {
        let view = UIView()
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        
        let label = UILabel()
        label.text = Constants.Strings.noPhotosAvailable
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        return view
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupViewModel()
        viewModel.loadPhotos()
    }
    
    private func setupUI() {
        title = Constants.Strings.photoGallery
        view.backgroundColor = .systemBackground
        
        view.addSubview(collectionView)
        view.addSubview(loadingIndicator)
        view.addSubview(emptyStateView)
        
        collectionView.delegate = self
        collectionView.dataSource = self
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            emptyStateView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyStateView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupViewModel() {
        viewModel.delegate = self
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(
            title: Constants.Strings.error,
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: Constants.Strings.ok, style: .default))
        alert.addAction(UIAlertAction(title: Constants.Strings.retry, style: .default) { [weak self] _ in
            self?.viewModel.loadPhotos()
        })
        present(alert, animated: true)
    }
    
    private func showDeleteConfirmation(for photo: PhotoEntity, at indexPath: IndexPath) {
        let alert = UIAlertController(
            title: Constants.Strings.deletePhotoTitle,
            message: Constants.Strings.deletePhotoMessage,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: Constants.Strings.cancel, style: .cancel))
        alert.addAction(UIAlertAction(title: Constants.Strings.delete, style: .destructive) { [weak self] _ in
            self?.viewModel.deletePhoto(id: photo.id)
        })
        
        present(alert, animated: true)
    }
}

// MARK: - UICollectionView Delegate & DataSource
extension PhotoListViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.photosCount
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PhotoCell.identifier, for: indexPath) as? PhotoCell,
              let photo = viewModel.photo(at: indexPath.row) else {
            return UICollectionViewCell()
        }
        
        cell.configure(with: photo)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let photo = viewModel.photo(at: indexPath.row) else { return }
        
        let detailVM = PhotoDetailViewModel(photo: photo, listViewModel: viewModel)
        let detailVC = PhotoDetailViewController(viewModel: detailVM)
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        guard let photo = viewModel.photo(at: indexPath.row) else { return nil }
        
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
            let deleteAction = UIAction(
                title: Constants.Strings.delete,
                image: UIImage(systemName: Constants.Strings.trashIcon),
                attributes: .destructive
            ) { [weak self] _ in
                self?.showDeleteConfirmation(for: photo, at: indexPath)
            }
            
            return UIMenu(title: "", children: [deleteAction])
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.size.height
        
        if offsetY > contentHeight - height * 2 {
            if viewModel.shouldLoadMorePhotos(currentIndex: viewModel.photosCount - 1) {
                viewModel.loadNextBatch()
                collectionView.reloadData()
            }
        }
    }
}

// MARK: - PhotoListViewModelDelegate
extension PhotoListViewController: PhotoListViewModelDelegate {
    func didUpdatePhotos() {
        print("🔄 Reloading collection view, items: \(viewModel.photosCount)")
        DispatchQueue.main.async{
            self.collectionView.reloadData()
        }
        emptyStateView.isHidden = viewModel.photosCount > 0
    }
    
    func didEncounterError(message: String) {
        showErrorAlert(message: message)
    }
    
    func didStartLoading() {
        loadingIndicator.startAnimating()
    }
    
    func didFinishLoading() {
        loadingIndicator.stopAnimating()
    }
}
