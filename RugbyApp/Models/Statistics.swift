//
//  Statistic.swift
//  RugbyApp
//
//  Created by marcel on 12.12.2026.
//
import Foundation

struct Statistic {
    let tryy: String
    let conversion: String
    let yellowCard: String
    let redCard: String
    let dropGoals: String
    let penaltyKick: String
    let fifty22
    init(tryy: String, conversion: String, yellowCard: String, redCard: String, dropGoals: String, penaltyKick: String) {
        self.tryy = tryy
        self.conversion = conversion
        self.yellowCard = yellowCard
        self.redCard = redCard
        self.dropGoals = dropGoals
        self.penaltyKick = penaltyKick
    }
}
