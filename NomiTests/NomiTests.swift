//
//  NomiTests.swift
//  NomiTests
//
//  Created by Diederick Fobbe on 03/04/2025.
//

import Testing
import Foundation

struct NomiTests {

    @Test func example() async throws {
        // Deze test controleert of een eenvoudige berekening correct is
        #expect(1 + 1 == 2, "1 + 1 zou 2 moeten zijn")
    }

    @Test func stringTest() async throws {
        // Deze test controleert string vergelijking
        let appName = "Nomi"
        #expect(appName == "Nomi", "App naam moet 'Nomi' zijn")
    }

    @Test func arrayTest() async throws {
        // Test voor array functionaliteit
        let testArray = [1, 2, 3, 4, 5]
        #expect(testArray.count == 5, "Array zou 5 elementen moeten bevatten")
        #expect(testArray.first == 1, "Eerste element zou 1 moeten zijn")
        #expect(testArray.last == 5, "Laatste element zou 5 moeten zijn")
    }

    @Test func dateTest() async throws {
        // Test met datum verwerking
        let calendar = Calendar.current
        let components = DateComponents(year: 2025, month: 4, day: 3)
        let testDate = calendar.date(from: components)

        #expect(testDate != nil, "Testdatum zou succesvol aangemaakt moeten worden")

        if let date = testDate {
            let year = calendar.component(.year, from: date)
            #expect(year == 2025, "Jaar zou 2025 moeten zijn")
        }
    }

}
