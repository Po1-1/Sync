//
//  User.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 28/04/26.
//
import Foundation

struct User: Identifiable {
    let id = UUID()
    var name: String
    var email: String
    var password: String
    var plan: Plan
    var globalPoints: Int = 0
}
