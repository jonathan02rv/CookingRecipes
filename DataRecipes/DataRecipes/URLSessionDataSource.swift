//
//  URLSessionDataSource.swift
//  Data
//
//  Created by JHONATAHAN RIVERA on 2/10/25.
//

public class URLSessionDataSource {

    let urlSession = URLSession.shared
    let baseUrl: String

    public init() {
        baseUrl = "https://5d86a94a-b91f-4090-84fa-62b4657c990f.mock.pstmn.io"
    }

    private func fetch<T: Decodable>(path: String) async throws -> T {
        let urlReuest = baseUrl + path
        guard let url = URL(string: urlReuest) else {
            throw ErrorRequest.badURL
        }

        do {
            let (data, response) = try await urlSession.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode) else {
                throw ErrorRequest.netWorkError
            }
            #if DEBUG
            print("URL: \(url)")
            print("Status Code: \(httpResponse.statusCode)")
            print("Response: \(String(decoding: data, as: UTF8.self))")
            #endif
            return try JSONDecoder().decode(T.self, from: data)
        } catch let error as ErrorRequest {
            throw error
        } catch is DecodingError {
            throw ErrorRequest.parseError
        } catch let error as CancellationError {
            throw error
        } catch let error as URLError where error.code == .cancelled {
            throw error
        } catch {
            throw ErrorRequest.netWorkError
        }
    }

    private func getRequest<T: Decodable>(path: String) async throws -> T {

        guard let url = URL(string: baseUrl + path) else {
            throw ErrorRequest.badURL
        }

        var request = URLRequest(url: url)

        request.httpMethod = "GET"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        return try await execute(request: request)
    }

    private func postRequest<T: Decodable, U: Encodable>(
        path: String,
        body: U
    ) async throws -> T {

        guard let url = URL(string: baseUrl + path) else {
            throw ErrorRequest.badURL
        }

        var request = URLRequest(url: url)

        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        do {
            request.httpBody = try JSONEncoder().encode(body)
        } catch {
            throw ErrorRequest.encodingError
        }

        return try await execute(request: request)
    }

    private func execute<T: Decodable>(request: URLRequest) async throws -> T {

        do {

            let (data, response) = try await urlSession.data(
                for: request
            )

            guard let httpResponse = response as? HTTPURLResponse else {
                throw ErrorRequest.invalidResponse
            }

            #if DEBUG
            print("URL: \(request.url?.absoluteString ?? "")")
            print("Method: \(request.httpMethod ?? "")")
            print("Status Code: \(httpResponse.statusCode)")
            print("Response: \(String(decoding: data, as: UTF8.self))")
            #endif

            guard (200..<300).contains(httpResponse.statusCode) else {
                throw ErrorRequest.httpError(
                    statusCode: httpResponse.statusCode
                )
            }

            return try JSONDecoder().decode(T.self, from: data)

        } catch let error as ErrorRequest {
            throw error

        } catch is DecodingError {
            throw ErrorRequest.parseError

        } catch let error as CancellationError {
            throw error

        } catch let error as URLError where error.code == .cancelled {
            throw error

        } catch is URLError {
            throw ErrorRequest.netWorkError

        } catch {
            throw ErrorRequest.unknown
        }
    }

}

// MARK: - RecipesListDataSourceProtocol

extension URLSessionDataSource: RecipesListDataSourceProtocol {

    public func fetchRecipes(path: String) async throws -> [RecipeEntity] {
        try await getRequest(path: path)
    }

}

// MARK: - RecipesMapDataSourceProtocol

extension URLSessionDataSource: RecipesMapDataSourceProtocol {

    public func fetchRecipesLocations(path: String) async throws -> [RecipeMapEntity] {
        try await fetch(path: path)
    }

}
