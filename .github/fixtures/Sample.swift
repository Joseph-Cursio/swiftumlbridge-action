import Foundation

protocol Greeter {
    func greet() -> String
}

struct EnglishGreeter: Greeter {
    func greet() -> String {
        "Hello"
    }
}

actor GreetingService {
    private let greeter: any Greeter

    init(greeter: any Greeter) {
        self.greeter = greeter
    }

    func makeGreeting() async -> String {
        greeter.greet() + ", world"
    }
}
