//
//  ConnectionProfileParser.swift
//  relidcodelab
//
//  Purpose: Parse agent_info.json connection profile
//  Architecture: Simple struct-based parsing
//

import Foundation

// MARK: - Data Structures

struct ConnectionProfile {
    let relId: String
    let host: String
    let port: String  // Keep as String for SDK compatibility
}

// MARK: - JSON Structures (match agent_info.json)

private struct RelId: Decodable {
    let Name: String
    let RelId: String
}

private struct Profile: Decodable {
    let Name: String
    let Host: String
    let Port: String
}

private struct AgentInfo: Decodable {
    let RelIds: [RelId]
    let Profiles: [Profile]
}

// MARK: - Connection Profile Parser

class ConnectionProfileParser {

    /// Load and parse agent_info.json from bundle
    /// Transformed from: parseAgentInfo() and loadAgentInfo() in RN
    /// - Returns: ConnectionProfile with relId, host, and port
    /// - Throws: Error if parsing fails
    static func loadFromJSON() throws -> ConnectionProfile {

        // Locate agent_info.json in bundle
        guard let url = Bundle.main.url(
            forResource: "agent_info",
            withExtension: "json",
            subdirectory: ""
        ) else {
            throw ParsingError.fileNotFound("agent_info.json not found in bundle")
        }

        // Load JSON data
        let data = try Data(contentsOf: url)

        // Decode JSON
        let decoder = JSONDecoder()
        let agentInfo = try decoder.decode(AgentInfo.self, from: data)

        // Validate structure
        guard !agentInfo.RelIds.isEmpty else {
            throw ParsingError.invalidData("No RelIds found in agent info")
        }

        guard !agentInfo.Profiles.isEmpty else {
            throw ParsingError.invalidData("No Profiles found in agent info")
        }

        // Always pick the first array objects (RN logic: lines 33, 40)
        let firstRelId = agentInfo.RelIds[0]

        // Find matching profile by Name (1-1 mapping, RN logic: lines 40-42)
        guard let matchingProfile = agentInfo.Profiles.first(where: { $0.Name == firstRelId.Name }) else {
            throw ParsingError.invalidData("No matching profile found for RelId name: \(firstRelId.Name)")
        }

        // Validate required fields
        if firstRelId.RelId.isEmpty {
            throw ParsingError.invalidData("Invalid RelId object - missing RelId")
        }

        if matchingProfile.Host.isEmpty || matchingProfile.Port.isEmpty {
            throw ParsingError.invalidData("Invalid Profile object - missing Host or Port")
        }

        // Return parsed profile
        return ConnectionProfile(
            relId: firstRelId.RelId,
            host: matchingProfile.Host,
            port: matchingProfile.Port
        )
    }

    // MARK: - Error Types

    enum ParsingError: Error, LocalizedError {
        case fileNotFound(String)
        case invalidData(String)

        var errorDescription: String? {
            switch self {
            case .fileNotFound(let message):
                return "File not found: \(message)"
            case .invalidData(let message):
                return "Invalid data: \(message)"
            }
        }
    }
}
