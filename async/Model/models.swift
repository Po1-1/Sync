//
//  models.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 28/04/26.
//

import Foundation

enum Plan { case free, professional }
enum Role { case owner, coordinator, member }
enum TaskStatus: String, CaseIterable { case toDo = "To Do", done = "Done" }
enum ReminderFrequency: String, CaseIterable { case off = "Off", daily = "Setiap Hari", twoDays = "2 Hari Sekali", threeDays = "3 Hari Sekali" }
