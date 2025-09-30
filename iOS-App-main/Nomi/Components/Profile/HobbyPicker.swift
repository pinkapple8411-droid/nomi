import SwiftUI

    struct HobbyPicker: View {
        @EnvironmentObject var onboardingController: OnboardingController
        @Binding var showHobbySelector: Bool
        var selectHobby: (String) -> Void
        @Binding var selectedHobbies: [String]
        var handleSave: (() -> Void)?

        private var columns: [GridItem] {
            return Array(repeating: GridItem(.flexible()), count: 2)
        }

        var body: some View {
            PageWrapper(
                toolbar: {
                    ToolBar(
                        title: NSLocalizedString("profile_hobbies_title", comment: ""),
                        fontSize: Font.largeTitle,
                        style: .buttonTitleButton,
                        leftButton: {
                            Button {
                                showHobbySelector = false
                            } label: {
                                Image(systemName: "chevron.left")
                                    .imageScale(.large)
                                    .foregroundColor(Color.black)
                            }
                            .accessibilityIdentifier("hobbyBackButton")

                        }
                    )
                    .padding(.top, 20)
                },
                content: {
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(nomiHobbies) { hobby in
                            HobbyButton(hobby: hobby, selectHobby: selectHobby, selectedHobbies: selectedHobbies)
                        }
                    }
                    .accessibilityIdentifier("hobbyButtons")

                    Spacer()
                    CustomButton(NSLocalizedString("select", comment: ""), action: {
                        handleSave?()

                        showHobbySelector = false
                    })
                    .disabled(onboardingController.disabled)
                    .accessibilityIdentifier("hobbySaveButton")
                }
            )
        }
    }

struct HobbyButton: View {
    @EnvironmentObject var onboardingController: OnboardingController
    var hobby: Hobby
    var selectHobby: (String) -> Void
    var selectedHobbies: [String] = []

    var body: some View {
        Button {
            DispatchQueue.main.async {
                selectHobby(hobby.label)
            }
        } label: {
            HStack {
                Image(systemName: hobby.image)
                    .font(.system(size: 30))
                    .foregroundColor(selectedHobbies.contains(hobby.label) ? Color.white : Color("peacockBlue"))

                Text(hobby.label)
                    .foregroundColor(selectedHobbies.contains(hobby.label) ? Color.white : Color.black)
            }
            .padding(10)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(selectedHobbies.contains(hobby.label) ? Color("peacockBlue") : Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color("peacockBlue"), lineWidth: 1)
            )
        }
    }
}
