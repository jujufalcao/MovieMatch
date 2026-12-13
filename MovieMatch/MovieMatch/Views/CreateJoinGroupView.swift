//
//  CreateJoinGroupView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/5/26.
//



import SwiftUI
import ParseSwift

struct CreateJoinGroupView: View {
    @State private var groupName = ""
    @State private var invitationCode = ""
    @State private var selectedGroup: MovieGroup? = nil
    
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showError = false
    @State private var createdInvitationCode = ""
    @State private var showSuccess = false
    
    @State private var isJoining = false
    @State private var successTitle = ""
    @State private var successMessage = ""
    @State private var navigateToGenres = false
    
    @Binding var selectedTab: Int
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 35) {
                
                // Header
                VStack(spacing: 10) {
                    Text("MovieMatch")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Find movies everyone will love.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.top, 40)
                
                // Create Group Section
                VStack(spacing: 15) {
                    Text("Create a Group")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Start a group and invite your friends to join.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                    
                    TextField("Enter group name", text: $groupName)
                        .textInputAutocapitalization(.words)
                        .padding()
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(12)
                    
                    Button(action: createGroup) {
                        Text("Create Group")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .cornerRadius(12)
                    }
                }
                
                Divider()
                    .background(Color.gray)
                
                // Join Group Section
                VStack(spacing: 15) {
                    Text("Join a Group")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Already have an invitation code? Enter it below.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                    
                    TextField("Enter invitation code", text: $invitationCode)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .padding()
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(12)
                    
                    Button(action: joinGroup) {
                        Group {
                            if isJoining {
                                ProgressView()
                                    .tint(.red)
                            } else {
                                Text("Join Group")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red, lineWidth: 1)
                        )
                    }
                    .disabled(isJoining)
                }
                
                Spacer()
            }
            .padding(.horizontal, 25)
        }
        .alert(successTitle, isPresented: $showSuccess) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(successMessage)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") {
                navigateToGenres = true
            }
        } message: {
            Text(errorMessage)
        }
        .navigationDestination(isPresented: $navigateToGenres) {
            if let group = selectedGroup {
                GenreSelectionView(
                    group: group,
                    selectedTab: $selectedTab
                )
            }
        }
    }
    private func createGroup() {
        let cleanName = groupName.trimmingCharacters(in: .whitespaces)
        
        guard !cleanName.isEmpty else {
            errorMessage = "Please enter a group name."
            showError = true
            return
        }
        
        guard let currentUser = MovieMatchUser.current else {
            errorMessage = "You must be logged in to create a group."
            showError = true
            return
        }
        
        guard let currentUserID = currentUser.objectId else {
            errorMessage = "Could not identify your account."
            showError = true
            return
        }

        isLoading = true
        let invitationCode = String(UUID().uuidString.prefix(6)).uppercased()

        var newGroup = MovieGroup(
            name: cleanName,
            invitationCode: invitationCode,
            createdBy: try! Pointer(currentUser)
        )

        newGroup.memberIDs = [currentUserID]
        newGroup.memberNames = [
            currentUser.fullName ?? currentUser.username ?? "Group Member"
        ]
        
        
        Task {
            do {
                // Save the new group
                let savedGroup = try await newGroup.save()

                // Create the members relation
                let relation = try savedGroup.relation(
                    "members",
                    className: "_User"
                )

                // Add the creator as the first member
                let operation = try relation.add([currentUser])

                // Save the relationship
                _ = try await operation.save()

                await MainActor.run {
                    isLoading = false
                    selectedGroup = savedGroup
                    createdInvitationCode = savedGroup.invitationCode ?? invitationCode
                    successTitle = "Group Created!"
                    successMessage = "Your invitation code is \(createdInvitationCode)"
                    showSuccess = true
                    groupName = ""
                }

            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
    
    
    
    private func joinGroup() {
        
        let cleanCode = invitationCode
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        
        guard !cleanCode.isEmpty else {
            errorMessage = "Please enter an invitation code."
            showError = true
            return
        }
        
        guard let currentUser = MovieMatchUser.current else {
            errorMessage = "You must be logged in to join a group."
            showError = true
            return
        }
        
        isJoining = true
        
        Task {
            do {
                // Find a group with the matching invitation code
                let groups = try await MovieGroup.query(
                    "invitationCode" == cleanCode
                ).find()
                
                guard let group = groups.first else {
                    await MainActor.run {
                        isJoining = false
                        errorMessage = "Invalid invitation code. Please try again."
                        showError = true
                    }
                    return
                }
                
                // Get the group's members relation
                let relation = try group.relation(
                    "members",
                    className: "_User"
                )
                
                // Add the current user to the group
                let operation = try relation.add([currentUser])
                
                // Save the relationship to Back4App
                _ = try await operation.save()

                // Update the group's member list
                var updatedGroup = group

                var ids = updatedGroup.memberIDs ?? []
                var names = updatedGroup.memberNames ?? []

                if let userID = currentUser.objectId, !ids.contains(userID) {
                    ids.append(userID)

                    names.append(
                        currentUser.fullName ?? currentUser.username ?? "Group Member"
                    )
                }

                updatedGroup.memberIDs = ids
                updatedGroup.memberNames = names

                // Save the updated group
                let savedGroup = try await updatedGroup.save()

                await MainActor.run {
                    isJoining = false
                    invitationCode = ""
                    selectedGroup = savedGroup
                    navigateToGenres = true
                }
                
            } catch {
                await MainActor.run {
                    isJoining = false
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
        
    }
    
    
    
    struct CreateJoinGroupView_Previews: PreviewProvider {
        static var previews: some View {
            NavigationStack {
                CreateJoinGroupView(selectedTab: .constant(0))
            }
        }
    }
}
