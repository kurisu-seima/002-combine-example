//
//  ViewController.swift
//  combine-example
//
//  Created by 栗須　星舞 on 2025/09/12.
//

import UIKit
import Combine

class ViewController: UIViewController {
    
    @IBOutlet weak var mailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var loginLabel: UILabel!
    
    private var cancellables: Set<AnyCancellable> = []
    
    private let viewModel = ViewModel()
    
    private let viewDidLoadTrigger = PassthroughSubject<Void, Never>()
    private let viewWillAppearTrigger = PassthroughSubject<Void, Never>()
    
    private let reloadButtonTrigger = PassthroughSubject<Void, Never>()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let output = viewModel.binding(.init(viewDidLoadTrigger: viewDidLoadTrigger.eraseToAnyPublisher(),
                                             viewWillAppearTrigger: viewWillAppearTrigger.eraseToAnyPublisher(),
                                             reloadButtonTrigger: reloadButtonTrigger.eraseToAnyPublisher(),
                                             mailAdressInputTrigger: mailTextField.publisher.eraseToAnyPublisher(),
                                             passwordInputTrigger: passwordTextField.publisher.eraseToAnyPublisher()
                                            ),
                          cancellables: &cancellables)
        
        output.showString
            .sink {
                print($0)
            }
            .store(in: &cancellables)
        
        output.showInt
            .sink {
                print($0)
            }
            .store(in: &cancellables)
        
        output.updateLoginLabel
            .sink {
                self.loginLabel.text = $0
            }
            .store(in: &cancellables)
        
        viewDidLoadTrigger.send()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        viewWillAppearTrigger.send()
    }
}

