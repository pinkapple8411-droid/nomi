//
//  Mediator.swift
//  Nomi
//
//  Created by emy veerman on 30/10/2022.
//

import Foundation

protocol Mediator: AnyObject {

    func notify(sender: BaseComponent, event: String)
}
