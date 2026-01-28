import Testing
import Foundation
@testable import NetworkingKit



final class ExcerciceDatabaseRestClient: RESTClient {
    
    
    override func configureDefaultHeaders() -> [String : String] {
        return ["Accept": "*/*"]
    }
    
    override var cachePolicy: URLRequest.CachePolicy {
        .reloadIgnoringLocalCacheData
    }
    
    struct Discardable: Decodable {}
    
    init() {
        super.init(baseUrl: URL(string: "https://exercisedbv2.ascendapi.com")!)
    }


    public func searchExercice(_ search: String) async throws -> Discardable {
        try await self.get(path: "/api/v1/exercises/search", queryItems: ["search": search], authenticated: false)
    }
    
    public func fetchExercices() async throws -> Discardable {
        try await self.get(path: "/api/v1/exercises", authenticated: false)
    }
    //https://exercisedbv2.ascendapi.com/api/v1/exercises/search?search=press
    //https://exercisedbv2.ascendapi.com/api/v1/exercises/search?search=press
    
}


@Test func example() async throws {
    let client = ExcerciceDatabaseRestClient()
    try await client.fetchExercices()
    
}
