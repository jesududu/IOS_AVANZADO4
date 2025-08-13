//
//
//  Created by Jesus Bueno on 12/8/25.
//

import Foundation

class GAFRequestBuilder {

    private let host = "dragonball.keepcoding.education"
    private var request: URLRequest?
    /// Token de session de momento es una constante, pasará aobtenerse del KeyChain
    var token: String? {
        secureStorage.getToken()
    }
    
    private let secureStorage: KeyChainStorageProtocol
    
    init(secureStorage: KeyChainStorageProtocol = KeyChainStorage.shared) {
        self.secureStorage = secureStorage
    }
    
    /// Función para obtener la url del request
    /// - Parameter endoPoint: endpoint para el que se crea la url
    /// - Returns: LA url a partirr de URLComponents
    private func url(endoPoint: GAFEndPoints) throws(GAFError) -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = self.host
        components.path = endoPoint.path()
        if let url = components.url {
            return url
        } else {
            throw GAFError.badUrl
        }
    }

    
    ///  Configura los headers de la request
    ///  Parameter params: Parámetros que deben ir en el body
    /// Añade el header de Authorization ( Ver si es necesario siempre)
    /// Desde XCode 15 podemos indicar el tipo de error que devuelve una función "throws(GAError)"
    private func setHeaders(params:[String: String]?,
                            requiredAuthorization: Bool = true) throws(GAFError) {
        if requiredAuthorization {
            guard let token = self.token else {
                throw GAFError.sessionTokenMissing
            }
            request?.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let params {
            request?.httpBody = try? JSONSerialization.data(withJSONObject: params)
        }
        request?.setValue("application/json", forHTTPHeaderField: "Content-Type")
    }
    
    func update(token: String) {
        secureStorage.set(token: token)
    }
    
    
    /// Compone la request a partir de los parámetros recibidos
    /// - Parameters:
    ///   - endPoint: GAEndpoint para el que crea la request
    ///   - params: parámetros para el body de la request.
    /// - Returns: DEvuelve uan URLREquest, compuesta a partir de los métodos de la clase
    func buildRequest(endPoint: GAFEndPoints, params:[String: String]) throws(GAFError) -> URLRequest {
        do {
            let url = try self.url(endoPoint: endPoint)
            request = URLRequest(url: url)
            request?.httpMethod = endPoint.httpMethod()
            try setHeaders(params: params, requiredAuthorization: endPoint.authorizationRequired())
            if let finalRequest = self.request {
                return finalRequest
            }
        } catch {
            throw error
        }
        throw GAFError.requestWasNil
    }
}
