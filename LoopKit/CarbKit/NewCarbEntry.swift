//
//  NewCarbEntry.swift
//  CarbKit
//
//  Created by Nathan Racklyeft on 1/15/16.
//  Copyright © 2016 Nathan Racklyeft. All rights reserved.
//

import Foundation
import HealthKit


public struct NewCarbEntry: CarbEntry, Equatable, RawRepresentable {
    public typealias RawValue = [String: Any]

    public let date: Date
    public let syncIdentifier: String
    public let quantity: LoopQuantity
    public let startDate: Date
    public let foodType: String?
    public let absorptionTime: TimeInterval?
    public let favoriteFoodID: String?
    /// When false, `CarbStore.addCarbEntry` keeps the entry in the carb store (it still counts for COB and
    /// glucose prediction) but does not write a corresponding carbohydrate sample to HealthKit.
    public let savesToHealthKit: Bool

    public init(date: Date = Date(), syncIdentifier: String, quantity: LoopQuantity, startDate: Date, foodType: String?, absorptionTime: TimeInterval?, favoriteFoodID: String? = nil, savesToHealthKit: Bool = true) {
        self.date = date
        self.syncIdentifier = syncIdentifier
        self.quantity = quantity
        self.startDate = startDate
        self.foodType = foodType
        self.absorptionTime = absorptionTime
        self.favoriteFoodID = favoriteFoodID
        self.savesToHealthKit = savesToHealthKit
    }

    public init?(rawValue: RawValue) {
        guard
            let date = rawValue["date"] as? Date,
            let syncIdentifier = rawValue["syncIdentifier"] as? String,
            let grams = rawValue["grams"] as? Double,
            let startDate = rawValue["startDate"] as? Date
        else {
            return nil
        }

        self.init(
            date: date,
            syncIdentifier: syncIdentifier,
            quantity: LoopQuantity(unit: .gram, doubleValue: grams),
            startDate: startDate,
            foodType: rawValue["foodType"] as? String,
            absorptionTime: rawValue["absorptionTime"] as? TimeInterval,
            favoriteFoodID: rawValue["favoriteFoodID"] as? String,
            savesToHealthKit: rawValue["savesToHealthKit"] as? Bool ?? true
        )
    }

    public var rawValue: RawValue {
        var rawValue: RawValue = [
            "date": date,
            "syncIdentifier": syncIdentifier,
            "grams": quantity.doubleValue(for: .gram),
            "startDate": startDate
        ]

        rawValue["foodType"] = foodType
        rawValue["absorptionTime"] = absorptionTime
        rawValue["favoriteFoodID"] = favoriteFoodID

        if !savesToHealthKit {
            rawValue["savesToHealthKit"] = false
        }

        return rawValue
    }

    public var amount: Double {
        quantity.doubleValue(for: .gram)
    }
}
