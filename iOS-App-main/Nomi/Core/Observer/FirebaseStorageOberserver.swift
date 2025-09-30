//
//  FirebaseStorageOberserver.swift
//  Nomi
//
//  Created by emy veerman on 30/10/2022.
//

import Foundation

class FirebaseStorageObserver: Observer {

    func update(subject: Subject) {
        if subject.state < 3 {
            print("FirebaseStorageObserver reacted to the event. \n")
        }
    }
}
