//
//  AvatarPickerView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/8/25.
//

import SwiftUI

struct AvatarPickerView: View {
    @Binding var selectedAvatar: String
      
    //images in assets
    let avatars = ["clutch", "maple", "zayu", "playeravatar"]
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    var body: some View {
        SwiftUI.ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(avatars, id: \.self) { avatar in
                    Button {
                        selectedAvatar = avatar
                    } label: {
                        Image(avatar)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                        clipShape(RoundedRectangle(cornerRadius: 18))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(selectedAvatar == avatar ? Color.blue : Color.clear, lineWidth: 4)
                                )
                            .shadow(radius: 5)
                    }
                }
            }
            
        }
        .navigationTitle("Pick Your Avatar")
        
    }
}

#Preview {
    AvatarPickerPreviewWrapper()
}

struct AvatarPickerPreviewWrapper: View {
    @State private var selected = "clutch"
    
    var body: some View {
        AvatarPickerView(selectedAvatar: $selected)
    }
}
