//
//  AmenitiesView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/4/25.
//

import SwiftUI

struct AmenitiesView: View {
    let bathrooms = ["Section 110", "Section 209", "South Concourse"]
    let foodVendors = ["Pizza Corner", "Team Store Snacks", "Tacos and Wings"]
    let parking = ["Garage A", "Garage B", "VIP Garage"]
    
    // new data
    
    let firstAidStations = ["North Concourse - Gate B", "South Concourse - near Section 118"]
    let waterStations = ["Sections 101 refill station", "Section 215 refill Station", "Family Zone refill station"]
    
    var body: some View {
        NavigationView {
            List {
                Section("Bathrooms") {
                    ForEach(bathrooms, id: \.self) {spot in
                        Label(spot, systemImage: "toilet")
                    }
                }
                Section("Food Vendors") {
                    ForEach(foodVendors, id: \.self) { vendor in
                        Label(vendor, systemImage: "fork.knife")
                    }
                }
                Section("Parking") {
                    ForEach(parking, id: \.self) { lot in
                        Label(lot, systemImage: "parkingsign.circle")
                    }
                }
                Section("First Aid"){
                    ForEach(firstAidStations, id: \.self) { station in
                        Label(station, systemImage: "cross.case.fill")
                        
                    }
                }
                Section("Free Water Stations") {
                    ForEach(waterStations, id: \.self) {
                        station in
                        Label(station, systemImage: "drop.fill")
                    }
                }
                
            }
            .navigationTitle("Amenties")
        }
    }
}
