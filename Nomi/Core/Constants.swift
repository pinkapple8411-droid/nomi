import Foundation

var avatarsList = [
    "anne", "bluehappy", "bluejump", "default_avatar", "emilie", "flower", "Girl", "jackson", "lisa", "michael", "orangehappy", "pieter", "pinkhappy", "pinksunny", "puma", "robin", "sun", "sven", "volcano"
]

var nomiColors = [["brickOrange", "mediumPink", "peacockBlue"],
                  ["brightSkyBlue", "green", "purple"],
                  ["pumpkinOrange", "golden", "teal"],
                  ["brickOrange", "darkstarPurple", "badAssPink"],
                  ["springGreen", "electricBlue", "skyBlueCrayola"]]

struct Hobby: Identifiable {
    let id = UUID()
    let label: String
    let image: String
}

var nomiHobbies = [
    Hobby(label: NSLocalizedString("hobby_soccer", comment: ""), image: "soccerball.inverse"),
    Hobby(label: NSLocalizedString("hobby_basketbal", comment: ""), image: "basketball.fill"),
    Hobby(label: NSLocalizedString("hobby_hockey", comment: ""), image: "figure.hockey"),
    Hobby(label: NSLocalizedString("hobby_dancing", comment: ""), image: "figure.dance"),
    Hobby(label: NSLocalizedString("hobby_singing", comment: ""), image: "mic.fill"),
    Hobby(label: NSLocalizedString("hobby_music", comment: ""), image: "music.note"),
    Hobby(label: NSLocalizedString("hobby_photography", comment: ""), image: "camera.fill"),
    Hobby(label: NSLocalizedString("hobby_movies", comment: ""), image: "film.fill"),
    Hobby(label: NSLocalizedString("hobby_games", comment: ""), image: "gamecontroller.fill")
]
