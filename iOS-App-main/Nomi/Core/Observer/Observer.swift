//
//  Observer.swift
//  Nomi
//
//  Created by emy veerman on 30/10/2022.
//

import Foundation

protocol Observer: class {

    func update(subject: Subject)
}
