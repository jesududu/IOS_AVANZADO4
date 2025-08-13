//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation

protocol ApiProviderProtocol {
    func loginWith(username: String, password: String, completion: @escaping (Result<Bool, GAFError>) -> Void)
    func getHerosWith(name: String, completion: @escaping (Result<[ApiHero],GAFError>) -> Void)
    func getLocationsForHeroWith(id: String, completion: @escaping (Result<[ApiHeroLocation], GAFError>) -> Void)
    func getTransformationsForHeroWith(id: String, completion: @escaping (Result<[ApiTransformation], GAFError>) -> Void)
}

struct GAFApiProvider: ApiProviderProtocol {

    private let session: URLSession
    private let requestProvider: GAFRequestBuilder
    
    init(session: URLSession = URLSession.shared, requestProvider: GAFRequestBuilder = GAFRequestBuilder()) {
        self.session = session
        self.requestProvider = requestProvider
    }
    
    func loginWith(username: String, password: String, completion: @escaping (Result<Bool, GAFError>) -> Void) {
        guard let loginData = String(format: "%@:%@", username, password).data(using: .utf8)?.base64EncodedString() else {
            completion(.failure(.parsingData(error: nil)))
            return
        }
        do {
            var request = try requestProvider.buildRequest(endPoint: .login, params: [:])
            request.setValue("Basic \(loginData)", forHTTPHeaderField: "Authorization")
            makeRequest(request: request, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }
    
    func getHerosWith(name: String = "", completion: @escaping (Result<[ApiHero],GAFError>) -> Void) {
        do {
            let request = try requestProvider.buildRequest(endPoint: .heroes, params: ["name": name])
            makeRequest(request: request, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }
    
    func getLocationsForHeroWith(id: String, completion: @escaping (Result<[ApiHeroLocation], GAFError>) -> Void) {
        do {
            let request = try requestProvider.buildRequest(endPoint: .locations, params: ["id": id])
            makeRequest(request: request, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }
    
    func getTransformationsForHeroWith(id: String, completion: @escaping (Result<[ApiTransformation], GAFError>) -> Void) {
        do {
            let request = try requestProvider.buildRequest(endPoint: .transformations, params: ["id": id])
            makeRequest(request: request, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }
    
    func makeRequest(request: URLRequest, completion: @escaping (Result<Bool, GAFError>) -> Void) {
        
        session.dataTask(with: request) { data, response, error in
            guard error == nil else {
                completion(.failure(.service(error: error!)))
                return
            }
            
            if let statusCode = (response as? HTTPURLResponse)?.statusCode,
               statusCode != 200 {
                completion(.failure(.statusCode(code: statusCode)))
                return
            }
            
            if let data {
                if let token = String(data: data, encoding: .utf8) {
                    requestProvider.update(token: token)
                    completion(.success(true))
                } else {
                    completion(.failure(.parsingData(error: error)))
                }
            } else {
                completion(.failure(.dataNoReceived))
            }
        }.resume()
        
    }
    
    
    func makeRequest<T: Decodable>(request: URLRequest, completion: @escaping (Result<T, GAFError>) -> Void) {
        
        session.dataTask(with: request) { data, response, error in
            guard error == nil else {
                completion(.failure(.service(error: error!)))
                return
            }
            
            if let statusCode = (response as? HTTPURLResponse)?.statusCode,
               statusCode != 200 {
                completion(.failure(.statusCode(code: statusCode)))
                return
            }
            
            if let data {
                do {
                    let decodedData = try JSONDecoder().decode(T.self, from: data)
                    completion(.success(decodedData))
                } catch {
                    completion(.failure(.parsingData(error: error)))
                }
            } else {
                completion(.failure(.dataNoReceived))
            }
        }.resume()
        
    }
}
