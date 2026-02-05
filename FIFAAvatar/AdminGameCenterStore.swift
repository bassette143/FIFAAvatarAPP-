//
//  AdminGameCenterStore.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/4/26.
//

import SwiftUI
import Foundation

final class AdminGameCenterStore: ObservableObject {

    // BASIC GAME INFO
    @Published var matchName: String = ""
    @Published var matchDate: Date = Date()
    @Published var stadiumName: String = ""
    @Published var fieldName: String = ""

    // ACCESS / LOCATION
    @Published var gateInfo: String = ""
    @Published var teamSide: String = "Home Bench"
    @Published var accessRouteNotes: String = ""

    // DELAYS / WEATHER / SCHEDULE
    @Published var hasDelay: Bool = false
    @Published var delayReason: String = "Weather"
    @Published var delayMinutes: Int = 0
    @Published var weatherStatus: String = ""
    @Published var dayOfScheduleNotes: String = ""

    // GATE CLOSURES
    @Published var closedGatesInfo: String = ""

    // COACH-SPECIFIC TIMES (NEW)
    @Published var reportToFieldTime: String = ""
    @Published var departFieldTime: String = ""

    // ATHLETIC TRAINER (NEW)
    @Published var athleticTrainerName: String = ""

    // CONTACT PERSON
    @Published var contactName: String = ""
    @Published var contactRole: String = ""
    @Published var contactPhone: String = ""
    @Published var contactRadio: String = ""
}
