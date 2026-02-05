//
//  AvatarPickerView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/8/25.
//import SwiftUI

import SwiftUI

struct AvatarPickerView: View {
    @Binding var selectedAvatar: String

    private let avatars = ["Clutch2", "Maple2", "Zayu2", "playeravatar", "Pedro", "Melony", "Sally"]

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    @State private var glowPhase: Bool = false
    @State private var goToAssistant: Bool = false

    var body: some View {
        ZStack {
            // ✅ FIFA PALETTE BACKGROUND (clean + pro)
            LinearGradient(
                colors: [
                    Color("FIFA_PrimaryBlue").opacity(0.95),
                    Color("FIFA_Background"),
                    Color("FIFA_Red").opacity(0.85)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {

                // ✅ HEADER
                VStack(spacing: 8) {
                    Text("WELCOME TO FIFA 2026")
                        .font(.largeTitle.bold())
                        .foregroundColor(Color("FIFA_Background"))
                        .multilineTextAlignment(.center)

                    Text("Please pick your avatar assistant for the day")
                        .font(.title3)
                        .foregroundColor(Color("FIFA_Background").opacity(0.9))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(avatars, id: \.self) { name in
                            VStack(spacing: 10) {

                                // ✅ CARD
                                ZStack {
                                    RoundedRectangle(cornerRadius: 22)
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color("FIFA_Card").opacity(0.95),
                                                    Color("FIFA_Background").opacity(0.85)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 150, height: 150)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 22)
                                                .stroke(
                                                    selectedAvatar == name
                                                    ? Color("FIFA_Success").opacity(0.95)
                                                    : Color("FIFA_TextSecondary").opacity(0.25),
                                                    lineWidth: selectedAvatar == name ? 3 : 1
                                                )
                                        )
                                        .shadow(
                                            color: selectedAvatar == name
                                            ? Color("FIFA_Success").opacity(glowPhase ? 0.35 : 0.15)
                                            : Color.black.opacity(0.25),
                                            radius: selectedAvatar == name ? (glowPhase ? 18 : 10) : 6,
                                            y: 6
                                        )

                                    Image(name)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 120, height: 120)
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.black.opacity(0.06), lineWidth: 1)
                                        )
                                        .scaleEffect(selectedAvatar == name ? 1.06 : 1.0)
                                        .animation(.spring(response: 0.35, dampingFraction: 0.6), value: selectedAvatar)
                                }

                                // ✅ BUTTON
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                                        selectedAvatar = name
                                    }
                                    goToAssistant = true
                                } label: {
                                    Text(selectedAvatar == name ? "Selected" : "Choose")
                                        .font(.subheadline.bold())
                                        .foregroundColor(Color("FIFA_Background"))
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 8)
                                        .background(
                                            LinearGradient(
                                                colors: selectedAvatar == name
                                                ? [Color("FIFA_Success"), Color("FIFA_PrimaryBlue")]
                                                : [Color("FIFA_TextSecondary").opacity(0.7), Color("FIFA_TextSecondary").opacity(0.55)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .clipShape(Capsule())
                                        .shadow(radius: 4, y: 2)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }

                Spacer()
            }
        }
        .navigationDestination(isPresented: $goToAssistant) {
            AvatarAssistantView(avatarName: selectedAvatar)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                glowPhase.toggle()
            }
        }
    }
}

#Preview {
    struct AvatarPickerPreviewWrapper: View {
        @State private var selectedAvatar: String = "playeravatar"
        var body: some View {
            NavigationStack {
                AvatarPickerView(selectedAvatar: $selectedAvatar)
            }
        }
    }
    return AvatarPickerPreviewWrapper()
}
