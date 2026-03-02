//
//  APIService.swift
//  PhotoGallery
//
//  Created by Anmol Bandooni on 27/02/26.
//

import Foundation

enum APIError: Error {
    case invalidURL
    case noData
    case decodingError
    case networkError(Error)
    
    var message: String {
        switch self {
        case .invalidURL:
            return Constants.Strings.invalidURL
        case .noData:
            return Constants.Strings.noDataReceived
        case .decodingError:
            return Constants.Strings.decodingFailed
        case .networkError(let error):
            return "\(Constants.Strings.networkErrorPrefix) \(error.localizedDescription)"
        }
    }
}

class APIService {
    private let baseURL = Constants.API.baseURL
    
    func fetchPhotos(completion: @escaping (Result<[Photo], APIError>) -> Void) {
        guard let url = URL(string: baseURL) else {
            completion(.failure(.invalidURL))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(.networkError(error)))
                return
            }
            
            guard let data = data else {
                completion(.failure(.noData))
                return
            }
            
            do {
                let photos = try JSONDecoder().decode([Photo].self, from: data)
                completion(.success(photos))
                print(photos)
            } catch {
                completion(.failure(.decodingError))
            }
        }.resume()
    }
}
