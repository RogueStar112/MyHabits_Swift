import Foundation

class JSONFileManager {

    // Get the Documents directory
    private static var documentsDirectory: URL {
        FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
    }

    // Save data to JSON
    static func save<T: Codable>(
        _ data: T,
        to filename: String
    ) throws {

        let url = documentsDirectory
            .appendingPathComponent(filename)

        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted

        let jsonData = try encoder.encode(data)

        try jsonData.write(
            to: url,
            options: .atomic
        )
    }

    // Read JSON data
    static func load<T: Codable>(
        from filename: String,
        as type: T.Type
    ) throws -> T {

        let url = documentsDirectory
            .appendingPathComponent(filename)

        let jsonData = try Data(contentsOf: url)

        let decoder = JSONDecoder()

        return try decoder.decode(type, from: jsonData)
    }

    // Delete JSON file
    static func delete(filename: String) throws {

        let url = documentsDirectory
            .appendingPathComponent(filename)

        try FileManager.default.removeItem(at: url)
    }
}
