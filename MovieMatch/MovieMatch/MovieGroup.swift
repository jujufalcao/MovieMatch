//
//  MovieGroup.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/5/26.
//


import Foundation
import ParseSwift

struct MovieGroup: ParseObject {
    var objectId: String?
    var createdAt: Date?
    var updatedAt: Date?
    var ACL: ParseACL?
    var originalData: Data?
    var memberIDs: [String]?
    var memberNames: [String]?

    var name: String?
    var invitationCode: String?
    var createdBy: Pointer<MovieMatchUser>?
}

extension MovieGroup {
    init(name: String, invitationCode: String, createdBy: Pointer<MovieMatchUser>) {
        self.name = name
        self.invitationCode = invitationCode
        self.createdBy = createdBy
    }
}
