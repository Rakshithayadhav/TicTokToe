

import UIKit

enum Turn {
    case nought
    case cross
}

class GameModel {
    
    var board: [String?] = Array(repeating: nil, count: 9)
    var currentTurn: Turn = .cross
    
    var noughtScore = UserDefaults.standard.integer(forKey: "noughtScore")
    var crossScore = UserDefaults.standard.integer(forKey: "crossScore")
    
    func resetBoard() {
        board = Array(repeating: nil, count: 9)
        currentTurn = currentTurn == .cross ? .nought : .cross
    }
    
    func saveScores() {
        UserDefaults.standard.set(noughtScore, forKey: "noughtScore")
        UserDefaults.standard.set(crossScore, forKey: "crossScore")
    }
}
