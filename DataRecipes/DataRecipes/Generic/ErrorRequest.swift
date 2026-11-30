//
//  ErrorRequest.swift
//  DataRecipes
//
//  Created by JHONATAHAN RIVERA on 2/10/25.
//

import Domain

enum ErrorRequest: Error {
    case badURL
    case httpError(statusCode: Int)
    case invalidResponse
    case encodingError
    case parseError
    case netWorkError
    case unknown

    func getTypeError() -> ErrorType {

        switch self {
        case .badURL:
            return .badURL

        case .parseError:
            return .parseError

        case .netWorkError:
            return .netWorkError

        case .httpError(let statusCode):

            switch statusCode {
            case 400:
                return .badRequest
            case 401:
                return .unauthorized
            case 403:
                return .forbidden
            case 404:
                return .notFound
            case 500...599:
                return .serverError
            default:
                return .generic
            }
        case .encodingError, .invalidResponse, .unknown:
            return .generic
        }
    }
}
