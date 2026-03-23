//
//  Item.swift
//  RehabBuddy
//
//  Created by Jerome Planken on 23/03/2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
