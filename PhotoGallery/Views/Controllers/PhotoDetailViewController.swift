//
//  PhotoDetailViewController.swift
//  PhotoGallery
//
//  Created by Anmol Bandooni on 27/02/26.
//

import UIKit
import SDWebImage

class PhotoDetailViewController: UIViewController {
    
    private let viewModel: PhotoDetailViewModel
    
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.backgroundColor = .systemBackground
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleTextField: UITextField = {
        let tf = UITextField()
        tf.borderStyle = .roundedRect
        tf.placeholder = Constants.Strings.enterTitle
        tf.font = .systemFont(ofSize: 16)
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.Strings.saveChanges, for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let deleteButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.Strings.deletePhotoTitle, for: .normal)
        button.backgroundColor = .systemRed
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    init(viewModel: PhotoDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureWithViewModel()
        loadImage()
    }
    
    private func setupUI() {
        title = Constants.Strings.photoDetails
        view.backgroundColor = .systemBackground
        
        view.addSubview(imageView)
        view.addSubview(titleTextField)
        view.addSubview(saveButton)
        view.addSubview(deleteButton)
        view.addSubview(loadingIndicator)
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor),
            
            titleTextField.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 20),
            titleTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            titleTextField.heightAnchor.constraint(equalToConstant: 44),
            
            saveButton.topAnchor.constraint(equalTo: titleTextField.bottomAnchor, constant: 20),
            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            saveButton.heightAnchor.constraint(equalToConstant: 44),
            
            deleteButton.topAnchor.constraint(equalTo: saveButton.bottomAnchor, constant: 12),
            deleteButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            deleteButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            deleteButton.heightAnchor.constraint(equalToConstant: 44),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: imageView.centerYAnchor)
        ])
        
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
    }
    
    private func configureWithViewModel() {
        titleTextField.text = viewModel.title
    }
    
    private func loadImage() {
        loadingIndicator.startAnimating()
        
        guard let url = URL(string: viewModel.imageUrl) else {
            loadingIndicator.stopAnimating()
            imageView.image = UIImage(systemName: Constants.Strings.photoIcon)
            return
        }
        
        imageView.sd_setImage(
            with: url,
            placeholderImage: UIImage(systemName: Constants.Strings.photoIcon),
            options: [.retryFailed, .continueInBackground]
        ) { [weak self] _, _, _, _ in
            self?.loadingIndicator.stopAnimating()
        }
    }
    
    @objc private func saveTapped() {
        guard let newTitle = titleTextField.text, !newTitle.isEmpty else {
            let alert = UIAlertController(
                title: Constants.Strings.invalidTitle,
                message: Constants.Strings.invalidTitleMessage,
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: Constants.Strings.ok, style: .default))
            present(alert, animated: true)
            return
        }
        
        viewModel.updateTitle(newTitle)
        
        let alert = UIAlertController(
            title: Constants.Strings.success,
            message: Constants.Strings.titleUpdatedSuccessfully,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: Constants.Strings.ok, style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
    
    @objc private func deleteTapped() {
        let alert = UIAlertController(
            title: Constants.Strings.deletePhotoTitle,
            message: Constants.Strings.deletePhotoMessage,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: Constants.Strings.cancel, style: .cancel))
        alert.addAction(UIAlertAction(title: Constants.Strings.delete, style: .destructive) { [weak self] _ in
            self?.viewModel.deletePhoto()
            self?.navigationController?.popViewController(animated: true)
        })
        
        present(alert, animated: true)
    }
}
