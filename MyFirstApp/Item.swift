//
//  Item.swift
//  MyFirstApp
//
//  Created by 黃岳翔 on 2026/7/31.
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
