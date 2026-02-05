//
//  GradientBackgroundView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/8/25.
//
import SwiftUI

struct GradientBackgroundView: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color("#003A8F"), // FIFA_PrimaryBlue
                Color("#F5F7FA"), // FIFA_Background
                Color("#C8102E")  // FIFA_Red
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

#Preview {
    GradientBackgroundView()
}
