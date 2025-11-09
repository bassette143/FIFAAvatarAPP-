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
            gradient: Gradient(colors: [
                Color(red: 0.8, green: 0.0, blue: 0.0),
                Color.white,
                Color(red: 0.0, green: 0.1, blue: 0.8)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
            )
        .ignoresSafeArea()
    }
}

#Preview {
    GradientBackgroundView()
}
