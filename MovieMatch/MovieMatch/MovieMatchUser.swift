//
//  MovieMatchUser.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/5/26.
//



import Foundation
import ParseSwift

struct MovieMatchUser: ParseUser {

    // Parse required properties
    var authData: [String: [String: String]?]? = nil
    var originalData: Data? = nil
    var objectId: String? = nil
    var createdAt: Date? = nil
    var updatedAt: Date? = nil
    var ACL: ParseACL? = nil

    // Account information
    var username: String?
    var email: String?
    var emailVerified: Bool? = nil
    var password: String?

    // Custom MovieMatch property
    var fullName: String?
}
