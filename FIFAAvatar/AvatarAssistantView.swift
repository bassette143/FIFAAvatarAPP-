//
//  AvatarAssistantView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/3/25.
//

import SwiftUI

struct AvatarAssistantView: View {
    @State private var userRequest: String = ""
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                
                //avatar area
                HStack(alignment: .top, spacing: 12) {
                    Image("playeravatar")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                        .overlay(
                            Circle().stroke(Color.blue, lineWidth: 3)
                            )
                            
                
                    
                
                //sample response from avatar
                
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Match Assistant")
                .font(.caption)
                .foregroundColor(.secondary)
            Text("Tell me your seat or ticket type and I'll show you the best entrance.")
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue.opacity(0.1))
                )
        }
    }
                //user input
                TextField("Example: Seatb 112, VIP, need accessible entrance", text: $userRequest)
                    .textFieldStyle(.roundedBorder)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Avatar")
        }
    }
    
}
#Preview {
    AvatarAssistantView()
}
