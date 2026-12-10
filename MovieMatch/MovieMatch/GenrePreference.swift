//
//  GenrePreference.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/10/26.
//



import Foundation
import ParseSwift

struct GenrePreference: ParseObject {
    var objectId: String?
    var createdAt: Date?
    var updatedAt: Date?
    var ACL: ParseACL?
    var originalData: Data?

    var user: Pointer<MovieMatchUser>?
    var group: Pointer<MovieGroup>?
    var genres: [String]?
}
