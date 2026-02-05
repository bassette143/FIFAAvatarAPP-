//
//  SparkleOverlayView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 12/4/25.
//

import SwiftUI

struct SparkleOverlayView: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            ForEach(0..<25) { _ in
                Circle()
                    .fill(Color.white.opacity(0.6))
                    .frame(width: CGFloat.random(in: 2...5),
                           height: CGFloat.random(in: 2...5))
                    .position(
                        x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                        y: CGFloat.random(in: 0...UIScreen.main.bounds.height)
                    )
                    .opacity(animate ? 0.0 : 0.8)
                    .animation(
                        .easeInOut(duration: Double.random(in: 1.5...3.5))
                            .repeatForever()
                            .delay(Double.random(in: 0...2)),
                        value: animate
                    )
            }
        }
        .onAppear {
            animate = true
        }
    }
}
