//
//  LoginView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/19/25.
//
import SwiftUI

struct LoginView: View {

    var body: some View {

        ZStack {

            // ⭐ BACKGROUND IMAGE
            Image("soccerField")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            // ⭐ DARK OVERLAY (updated to FIFA palette)
            LinearGradient(
                colors: [
                    Color("FIFA_PrimaryBlue").opacity(0.75),
                    Color.black.opacity(0.45)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 40) {

                // ⭐ TITLE (same wording)
                Text("FIFA 2026 Access Portal")
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundColor(Color("FIFA_Background"))
                    .shadow(color: .black.opacity(0.6), radius: 6)
                    .multilineTextAlignment(.center)

                // ⭐ SUBTITLE (same wording)
                Text("Select Your Access Type")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(Color("FIFA_Background").opacity(0.95))
                    .shadow(radius: 4)

                // ⭐ BUTTONS
                VStack(spacing: 24) {

                    // ATTENDEE LOGIN -> ContentView
                    NavigationLink {
                        ContentView()
                    } label: {
                        Text("Attendees Login")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color("FIFA_Background"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                Color("FIFA_PrimaryBlue").opacity(0.90)
                            )
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.6), radius: 10)
                    }

                    // COACH LOGIN -> goes directly to Coach AI Assistant
                    NavigationLink {
                        AICoachAssistantView()
                    } label: {
                        Text("Coaches Login")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color("FIFA_Red").opacity(0.95))
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.6), radius: 10)
                    }

                    // ⭐ ADMINISTRATOR LOGIN (same wording)
                    NavigationLink {
                        AdminUpdatesView()
                    } label: {
                        Text("Administrators Login")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color("FIFA_Background"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                Color("FIFA_Success").opacity(0.90)
                            )
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.6), radius: 10)
                    }
                }
                .padding(.horizontal, 40)

                Spacer()
            }
            .padding(.top, 60)
        }
    }
}
#Preview {
    NavigationStack {
        LoginView()
            .environmentObject(AdminGameCenterStore())
            .environmentObject(CoachAdminMessageStore())
    }
}
