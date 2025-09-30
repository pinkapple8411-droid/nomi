//
//  ConcreteMediator.swift
//  Nomi
//
//  Created by emy veerman on 30/10/2022.
//

import Foundation

class ConcreteMediator: Mediator {

    private var imagePicker: ImagePicker
    private var component2: Component2

    init(_ imagePicker: ImagePicker, _ component2: Component2) {
        self.imagePicker = imagePicker
        self.component2 = component2

        imagePicker.update(mediator: self)
    }
}
