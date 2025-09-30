import SwiftUI

struct ReportProblemView: View {

    @State private var problemDescription: String = ""
    @State private var selectedCategory: String = ""
    @State private var userID: String = ""

    @EnvironmentObject var appState: AppState

    let categories = [
        "Technisch probleem",
        "Account probleem",
        "Problemen met geluid",
        "Afbeeldingen laden niet",
        "Problemen met laden van chats",
        "Notificaties werken niet goed",
        "App crasht",
        "Anders"
    ]

    var body: some View {
        VStack {
            VStack(alignment: .leading) {
                Text("Kies een categorie:")
                    .font(.title3)
                    .padding(.top)

                Picker("Categorie", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(WheelPickerStyle())
                .padding()
            }

            VStack(alignment: .leading) {
                Text("Omschrijf je probleem:")
                    .font(.title3)
                    .padding(.top)

                TextField("Typ je probleem hier...", text: $problemDescription)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
            }

            Button(action: {
                submitProblem()
            }) {
                Text("Probleem verzenden")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding(.top, 20)

            Spacer()
        }
        .padding()
        .navigationBarTitle("Rapporteer Probleem", displayMode: .inline)
    }

    private func submitProblem() {
        if let userProfile = appState.userProfile {
            userID = userProfile.id
        } else {
            print("User profile is not loaded yet.")
        }

        ReportController.reportProblem(userID: userID, problemDescription: problemDescription, problemCategory: selectedCategory)
        problemDescription = ""
        selectedCategory = categories[0]
    }
}
