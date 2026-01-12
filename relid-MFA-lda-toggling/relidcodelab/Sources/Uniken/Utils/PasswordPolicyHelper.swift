//
//  PasswordPolicyHelper.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA/src/uniken/utils/passwordPolicyUtils.ts
//  Purpose: Parse and generate user-friendly password policy messages
//

import Foundation
import RELID

/// Password Policy structure matching REL-ID SDK response
struct PasswordPolicy: Codable {
    let minL: Int?                          // minimum length
    let maxL: Int?                          // maximum length
    let minDg: Int?                         // minimum digits
    let minUc: Int?                         // minimum uppercase letters
    let minLc: Int?                         // minimum lowercase letters
    let minSc: Int?                         // minimum special characters
    let charsNotAllowed: String?            // characters that are not allowed
    let Repetition: Int?                    // max allowed repeated characters
    let UserIDcheck: Bool?                  // whether User ID should not be included
    let SeqCheck: String?                   // disallow sequential characters
    let BlackListedCommonPassword: String?  // if it should not be a common password
    let msg: String?                        // optional message from server
    let SDKValidation: Bool?                // SDK validation flag
}

/// Helper class for password policy operations
class PasswordPolicyHelper {

    /// Generates a user-friendly password policy message
    /// - Parameter policy: The parsed password policy object
    /// - Returns: A user-friendly message describing the password requirements
    static func generatePasswordPolicyMessage(policy: PasswordPolicy) -> String {
        // Check if there's a valid message from the server
        if let msg = policy.msg,
           !msg.trimmingCharacters(in: .whitespaces).isEmpty,
           msg != "Invalid password policy" {
            return msg
        }

        // Generate user-friendly message from policy fields
        var requirements: [String] = []

        // Length requirements
        if let minL = policy.minL, let maxL = policy.maxL, minL > 0, maxL > 0 {
            if minL == maxL {
                requirements.append("Must be exactly \(minL) characters long")
            } else {
                requirements.append("Must be between \(minL) and \(maxL) characters long")
            }
        } else if let minL = policy.minL, minL > 0 {
            requirements.append("Must be at least \(minL) characters long")
        } else if let maxL = policy.maxL, maxL > 0 {
            requirements.append("Must be no more than \(maxL) characters long")
        }

        // Character type requirements
        if let minDg = policy.minDg, minDg > 0 {
            let plural = minDg > 1 ? "s" : ""
            requirements.append("Must contain at least \(minDg) digit\(plural)")
        }

        if let minUc = policy.minUc, minUc > 0 {
            let plural = minUc > 1 ? "s" : ""
            requirements.append("Must contain at least \(minUc) uppercase letter\(plural)")
        }

        if let minLc = policy.minLc, minLc > 0 {
            let plural = minLc > 1 ? "s" : ""
            requirements.append("Must contain at least \(minLc) lowercase letter\(plural)")
        }

        if let minSc = policy.minSc, minSc > 0 {
            let plural = minSc > 1 ? "s" : ""
            requirements.append("Must contain at least \(minSc) special character\(plural)")
        }

        // Restrictions
        if let charsNotAllowed = policy.charsNotAllowed,
           !charsNotAllowed.trimmingCharacters(in: .whitespaces).isEmpty {
            requirements.append("Cannot contain these characters: \(charsNotAllowed)")
        }

        if let repetition = policy.Repetition, repetition > 0 {
            requirements.append("Cannot have more than \(repetition) repeated characters in a row")
        }

        if let userIDcheck = policy.UserIDcheck, userIDcheck {
            requirements.append("Cannot contain your username")
        }

        if let seqCheck = policy.SeqCheck, seqCheck.lowercased() == "true" {
            requirements.append("Cannot contain sequential characters (e.g., 123, abc)")
        }

        if let blacklisted = policy.BlackListedCommonPassword, blacklisted.lowercased() == "true" {
            requirements.append("Cannot be a commonly used password")
        }

        // If no requirements found, return a generic message
        if requirements.isEmpty {
            return "Please enter a secure password"
        }

        // Format the requirements into a readable message
        if requirements.count == 1 {
            return requirements[0]
        } else if requirements.count == 2 {
            return "\(requirements[0]) and \(requirements[1].lowercased())"
        } else {
            let lastRequirement = requirements.removeLast()
            return "\(requirements.joined(separator: ", ")), and \(lastRequirement.lowercased())"
        }
    }

    /// Parses a password policy JSON string and generates a user-friendly message
    /// - Parameter policyJsonString: The JSON string containing password policy data
    /// - Returns: A user-friendly password policy message, or error message if parsing fails
    static func parseAndGeneratePolicyMessage(from policyJsonString: String) -> String {
        guard let data = policyJsonString.data(using: .utf8) else {
            print("PasswordPolicyHelper - Failed to convert string to data")
            return "Please enter a secure password according to your organization's policy"
        }

        do {
            let policy = try JSONDecoder().decode(PasswordPolicy.self, from: data)
            return generatePasswordPolicyMessage(policy: policy)
        } catch {
            print("PasswordPolicyHelper - Failed to parse password policy JSON: \(error)")
            return "Please enter a secure password according to your organization's policy"
        }
    }

    /// Extracts password policy JSON from RDNAChallengeInfo array
    /// - Parameter info: Array of RDNAChallengeInfo objects
    /// - Returns: Password policy message if found, otherwise nil
    static func extractPasswordPolicy(from info: [RDNAChallengeInfo]) -> String? {
        // Look for password policy in challenge info
        // Try multiple possible keys to match RN pattern
        let possibleKeys = ["RELID_PASSWORD_POLICY", "passwordPolicy", "PASSWORD_POLICY"]

        print("PasswordPolicyHelper - Searching for password policy in \(info.count) info items")
        for challengeInfo in info {
            print("PasswordPolicyHelper - Found key: '\(challengeInfo.infoKey)'")
            if possibleKeys.contains(challengeInfo.infoKey) {
                let policyJson = challengeInfo.infoMessage
                print("PasswordPolicyHelper - Found password policy with key '\(challengeInfo.infoKey)'")
                return parseAndGeneratePolicyMessage(from: policyJson)
            }
        }
        print("PasswordPolicyHelper - No password policy found")
        return nil
    }
}
