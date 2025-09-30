//
//  BaseComponent.swift
//  Nomi
//
//  Created by emy veerman on 30/10/2022.
//

import Foundation

class BaseComponent {

    fileprivate weak var mediator: Mediator?

    init(mediator: Mediator? = nil) {
        self.mediator = mediator
    }

    func update(mediator: Mediator) {
        self.mediator = mediator
    }
}
