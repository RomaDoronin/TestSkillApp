//
//  UIViewControllerWrapper.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

struct UIViewControllerWrapper<VC: UIViewController>: UIViewControllerRepresentable {

    let viewController: VC

    func makeUIViewController(context: UIViewControllerRepresentableContext<UIViewControllerWrapper>) -> VC { viewController }

    func updateUIViewController(
        _ uiViewController: VC,
        context: UIViewControllerRepresentableContext<UIViewControllerWrapper>
    ) {}
}
