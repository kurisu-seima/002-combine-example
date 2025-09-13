//
//  ViewModel.swift
//  combine-example
//
//  Created by 栗須　星舞 on 2025/09/12.
//

import Foundation
import Combine
import UIKit

class ViewModel {
        
    // 値を保持するSubject
    let stringSubject = CurrentValueSubject<String, Never>("")
    
    // 値を保持しないSubjcet
    let intSubject = PassthroughSubject<Int, Never>()
        
    var fetchStringFuture: AnyPublisher<String, Never> {
        Deferred {
            Future<String, Never> { promise in
                promise(.success(""))
            }
        }
        .eraseToAnyPublisher()
    }
    
    init() {
        let resultString = fetchStringValue()
        stringSubject.send(resultString)
        
        let resultInt = fetchIntValue()
        intSubject.send(resultInt)
    }
    
    func binding(_ input: Input, cancellables: inout Set<AnyCancellable>) -> ViewModelOutput {
        let stringValuePublisher = Publishers.Merge(
            input.viewDidLoadTrigger,
            input.reloadButtonTrigger
        )
            .map { _ in self.fetchStringValue() }
            .eraseToAnyPublisher()
        
        let intValuePublisher = Publishers.Zip(
            input.viewWillAppearTrigger,
            input.reloadButtonTrigger
        )
        .map { _ in self.fetchIntValue() }
        .eraseToAnyPublisher()
        
        let updateLoginLabel = Publishers.CombineLatest(
            input.mailAdressInputTrigger,
            input.passwordInputTrigger
        )
            .map {
                if $0.0.text == "hoge@gmail.com" && $0.1.text == "123456" {
                    return "ログインできます"
                } else {
                    return "メールアドレスまたはパスワードが間違ってます"
                }
            }
            .eraseToAnyPublisher()
        
        return ViewModelOutput(
            showString: stringValuePublisher,
            showInt:intValuePublisher,
            updateLoginLabel: updateLoginLabel
        )
    }
    
    private func fetchStringValue() -> String {
        "読み込み完了"
    }
    
    private func fetchIntValue() -> Int {
        1234
    }
}

extension ViewModel {
    struct Input {
        var viewDidLoadTrigger: AnyPublisher<Void, Never>
        var viewWillAppearTrigger: AnyPublisher<Void, Never>
        var reloadButtonTrigger: AnyPublisher<Void, Never>
        var mailAdressInputTrigger: AnyPublisher<UITextField, Never>
        var passwordInputTrigger: AnyPublisher<UITextField, Never>
    }
}

struct ViewModelOutput {
    var showString: AnyPublisher<String, Never>
    var showInt: AnyPublisher<Int, Never>
    var updateLoginLabel: AnyPublisher<String, Never>
}
