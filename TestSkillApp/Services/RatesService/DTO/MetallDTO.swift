//
//  MetallDTO.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

nonisolated struct MetallDTO: Sendable {
    let fromDate: String
    let toDate: String
    let name: String
    let records: [MetalRecordDTO]
}
