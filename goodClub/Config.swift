//
//  Config.swift
//  goodClub
//
//  Configuration management for API keys and sensitive data
//

import Foundation

struct Config {
    // MARK: - API Configuration
    static let openAIAPIKey: String = {
        // First try environment variable (for CI/CD, TestFlight, etc.)
        if let envKey = ProcessInfo.processInfo.environment["OPENAI_API_KEY"], !envKey.isEmpty {
            return envKey
        }
        
        // Then try local config file (for development)
        if let path = Bundle.main.path(forResource: "Config", ofType: "plist"),
           let plist = NSDictionary(contentsOfFile: path),
           let key = plist["OpenAIAPIKey"] as? String, !key.isEmpty {
            return key
        }
        
        // Fallback - this should never be used in production
        #if DEBUG
        print("⚠️ Warning: OpenAI API key not found. Please set OPENAI_API_KEY environment variable or add Config.plist file")
        #endif
        
        return ""
    }()
    
    // MARK: - Feature Flags
    static let isOpenAIEnabled: Bool = {
        return !openAIAPIKey.isEmpty
    }()
}
