import UIKit
import AVFoundation

class ViewController: UIViewController
{
    enum Turn {
        case Nought
        case Cross
    }
    
    // MARK: - Outlets
    @IBOutlet weak var turnLabel: UILabel!
    @IBOutlet weak var a1: UIButton!
    @IBOutlet weak var a2: UIButton!
    @IBOutlet weak var a3: UIButton!
    @IBOutlet weak var b1: UIButton!
    @IBOutlet weak var b2: UIButton!
    @IBOutlet weak var b3: UIButton!
    @IBOutlet weak var c1: UIButton!
    @IBOutlet weak var c2: UIButton!
    @IBOutlet weak var c3: UIButton!
    @IBOutlet weak var Olabel: UILabel!
    @IBOutlet weak var Xlabel: UILabel!
    @IBOutlet weak var mainvieew: UIView!
    @IBOutlet weak var reset: UIButton!
    
    // MARK: - Variables
    var gameMode: GameMode = .solo
    var firstTurn = Turn.Cross
    var currentTurn = Turn.Cross
    var roomCode: String = ""
    
    var NOUGHT = "O"
    var CROSS = "X"
    
    var board: [UIButton] = []
    
    var noughtsScore = 0
    var crossesScore = 0
    
    var player: AVAudioPlayer?
    var currentToast: UILabel?
    
    let bgColor = UIColor(red: 38/255, green: 42/255, blue: 68/255, alpha: 1)
    
    // MARK: - Lifecycle
  //  override func viewDidLoad()
//    {
//        super.viewDidLoad()
//        //self.title = ""
//        initBoard()
//        loadScores()
//        updateScoreLabels()
//        saveScores()
//        resetBoard()
//        updateTurnLabel()
//        
//        mainvieew.backgroundColor = bgColor
//        
//        if gameMode == .online {
//            FirebaseManager.shared.listenGame { data in
//                
//                let board = data["board"] as? [String] ?? []
//                let turn = data["turn"] as? String ?? "X"
//                let status = data["status"] as? String ?? ""
//                let winner = data["winner"] as? String ?? ""
//                
//                if self.gameMode != .solo {
//                    self.resetScores()
//                } else {
//                    self.loadScores()
//                }
//                
//                DispatchQueue.main.async {
//                    self.updateBoardUI(board)
//                    
//                    self.currentTurn = (turn == "X") ? .Cross : .Nought
//                    self.updateTurnLabel()
//                    
//                    // 🎯 handle game end
//                    if status == "finished" {
//                        self.showToast(message: "\(winner) Wins 🎉")
//                    }
//                }
//            }
//        }
//    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initBoard()

        // ✅ Check previous mode
        let lastMode = UserDefaults.standard.string(forKey: "lastGameMode")

        if lastMode != gameModeString() {
            // 🔄 Mode changed → reset everything
            resetScores()
            resetBoard()
        } else {
            // ✅ Same mode → keep scores
            loadScores()
        }

        saveCurrentMode()

        updateScoreLabels()
        updateTurnLabel()
        mainvieew.backgroundColor = bgColor

        if gameMode == .online {
               setupOnlineIfNeeded()
           }
    }
    
    func saveCurrentMode() {
        UserDefaults.standard.set(gameModeString(), forKey: "lastGameMode")
    }

    func gameModeString() -> String {
        switch gameMode {
        case .solo: return "solo"
        case .local: return "local"
        case .online: return "online"
        }
    }
    
    func checkWinner(_ b: [String]) -> String? {
        let wins = [
            [0,1,2],[3,4,5],[6,7,8],
            [0,3,6],[1,4,7],[2,5,8],
            [0,4,8],[2,4,6]
        ]
        
        for combo in wins {
            let a = b[combo[0]]
            let c = b[combo[1]]
            let d = b[combo[2]]
            
            if a != "" && a == c && c == d {
                return a
            }
        }
        return nil
    }
    
    // MARK: - Setup
    func initBoard()
    {
        board = [a1,a2,a3,
                 b1,b2,b3,
                 c1,c2,c3]
    }
    
    // MARK: - UI Updates
    func updateScoreLabels() {
        Xlabel.text = "X: \(crossesScore)"
        Olabel.text = "O: \(noughtsScore)"
    }
    
    func updateBoardUI(_ boardData: [String]) {
        for (i, value) in boardData.enumerated() {
            let btn = board[i]
            btn.setTitle(value, for: .normal)
            
            if value == "X" {
                btn.setTitleColor(.red, for: .normal)
            } else {
                btn.setTitleColor(.green, for: .normal)
            }
        }
    }
    
    func updateTurnLabel()
    {
        let modeText = (gameMode == .solo) ? " (AI)" : " (2P)"
        
        let attributed = NSMutableAttributedString(string: "X vs O")
        
        let xRange = NSRange(location: 0, length: 1)
        let oRange = NSRange(location: 5, length: 1)
        
        attributed.addAttribute(.foregroundColor, value: UIColor.red.withAlphaComponent(0.5), range: xRange)
        attributed.addAttribute(.foregroundColor, value: UIColor.green.withAlphaComponent(0.5), range: oRange)
        
        if currentTurn == .Cross {
            attributed.addAttribute(.foregroundColor, value: UIColor.red, range: xRange)
            animateLabel(isX: true)
        } else {
            attributed.addAttribute(.foregroundColor, value: UIColor.green, range: oRange)
            animateLabel(isX: false)
        }
        
        turnLabel.attributedText = attributed
    }
    
    func animateLabel(isX: Bool)
    {
        // Pulse animation
        UIView.animate(withDuration: 0.3,
                       animations: {
            self.turnLabel.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }) { _ in
            UIView.animate(withDuration: 0.3) {
                self.turnLabel.transform = .identity
            }
        }
        
        // Optional glow effect (nice UX)
        turnLabel.layer.shadowColor = (isX ? UIColor.red : UIColor.green).cgColor
        turnLabel.layer.shadowRadius = 10
        turnLabel.layer.shadowOpacity = 0.8
        turnLabel.layer.shadowOffset = .zero
    }
    
    // MARK: - Toast (Fixed)
    func showToast(message: String) {
        
        currentToast?.layer.removeAllAnimations()
        currentToast?.removeFromSuperview()
        
        let toast = UILabel()
        currentToast = toast
        
        toast.text = message
        toast.textAlignment = .center
        toast.font = UIFont.systemFont(ofSize: 16)
        toast.textColor = .white
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        toast.layer.cornerRadius = 10
        toast.clipsToBounds = true
        toast.alpha = 0
        
        let width = view.frame.size.width - 40
        toast.frame = CGRect(x: 20,
                             y: view.frame.size.height - 120,
                             width: width,
                             height: 40)
        
        view.addSubview(toast)
        
        UIView.animate(withDuration: 0.2) {
            toast.alpha = 1
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            UIView.animate(withDuration: 0.2, animations: {
                toast.alpha = 0
            }) { _ in
                toast.removeFromSuperview()
            }
        }
    }
    
    @IBAction func boardTapAction(_ sender: UIButton)
    {
        guard let index = board.firstIndex(of: sender) else { return }

        // 🌐 ONLINE MODE
        if gameMode == .online {
            FirebaseManager.shared.makeMove(index: index)
            return
        }

        // 🧍 OFFLINE (LOCAL / SOLO)
        addToBoard(sender)
        
        if checkForVictory(CROSS)
        {
            crossesScore += 1
            saveScores()
            updateScoreLabels()
            showToast(message: "X Wins 🎉")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                self.resetBoard()
            }
            return
        }
        
        if checkForVictory(NOUGHT)
        {
            noughtsScore += 1
            saveScores()
            updateScoreLabels()
            showToast(message: "O Wins 🎉")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                self.resetBoard()
            }
            return
        }
        
        if fullBoard()
        {
            showToast(message: "Draw 🤝")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                self.resetBoard()
            }
            return
        }
        
        if gameMode == .solo {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.aiMove()
            }
        }
    }
    func resetScores() {
        noughtsScore = 0
        crossesScore = 0
        
        UserDefaults.standard.set(0, forKey: "noughtScore")
        UserDefaults.standard.set(0, forKey: "crossScore")
    }
    
    @IBAction func resetTapped(_ sender: UIButton)
    {
        crossesScore = 0
        noughtsScore = 0
        
        saveScores()
        updateScoreLabels()
        resetBoard()
        
        showToast(message: "Game Reset 🔄")
    }
    
    func setupOnlineIfNeeded() {
        if gameMode != .online { return }

        FirebaseManager.shared.listenGame { [weak self] data in
            guard let self = self else { return }

            let board = data["board"] as? [String] ?? []
            let turn = data["turn"] as? String ?? "X"
            let status = data["status"] as? String ?? ""
            let winner = data["winner"] as? String ?? ""

            DispatchQueue.main.async {
                self.updateBoardUI(board)

                self.currentTurn = (turn == "X") ? .Cross : .Nought
                self.updateTurnLabel()

                if status == "finished" {
                    self.showToast(message: "\(winner) Wins 🎉")
                }
            }
        }
    }
    
    // MARK: - Game Logic
    func addToBoard(_ sender: UIButton)
    {
        guard sender.title(for: .normal) == nil else { return }
        
        if currentTurn == .Nought
        {
            sender.setTitle(NOUGHT, for: .normal)
            sender.setTitleColor(.green, for: .normal)
            currentTurn = .Cross
        }
        else
        {
            sender.setTitle(CROSS, for: .normal)
            sender.setTitleColor(.red, for: .normal)
            currentTurn = .Nought
        }
        
        sender.isEnabled = false
        playSound()
        updateTurnLabel()
        
        UIView.animate(withDuration: 0.2, animations: {
            sender.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        }) { _ in
            sender.transform = .identity
        }
    }
    
    func aiMove()
    {
        guard currentTurn == .Nought else { return }
        
        let empty = board.filter { $0.title(for: .normal) == nil }
        guard let move = empty.randomElement() else { return }
        
        addToBoard(move)
        
        if checkForVictory(NOUGHT)
        {
            noughtsScore += 1
            saveScores()
            updateScoreLabels()
            showToast(message: "O Wins 🎉")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                self.resetBoard()
            }
            return
        }
        
        if fullBoard()
        {
            showToast(message: "Draw 🤝")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                self.resetBoard()
            }
        }
    }
    
    func checkForVictory(_ s: String) -> Bool
    {
        let wins = [
            [a1,a2,a3],[b1,b2,b3],[c1,c2,c3],
            [a1,b1,c1],[a2,b2,c2],[a3,b3,c3],
            [a1,b2,c3],[a3,b2,c1]
        ]
        
        for combo in wins {
            if combo.allSatisfy({ $0?.title(for: .normal) == s }) {
                return true
            }
        }
        return false
    }
    
    func fullBoard() -> Bool
    {
        return board.allSatisfy { $0.title(for: .normal) != nil }
    }
    
    // MARK: - Reset
    func resetBoard()
    {
        for btn in board {
            btn.setTitle(nil, for: .normal)
            btn.isEnabled = true
        }
        
        firstTurn = (firstTurn == .Nought) ? .Cross : .Nought
        currentTurn = firstTurn
        
        updateTurnLabel()
    }
    
    // MARK: - Storage
    func saveScores()
    {
        UserDefaults.standard.set(noughtsScore, forKey: "noughtScore")
        UserDefaults.standard.set(crossesScore, forKey: "crossScore")
    }
    
    func loadScores()
    {
        noughtsScore = UserDefaults.standard.integer(forKey: "noughtScore")
        crossesScore = UserDefaults.standard.integer(forKey: "crossScore")
    }
    
    // MARK: - Sound
    func playSound()
    {
        guard let url = Bundle.main.url(forResource: "tapSound", withExtension: "mp3") else { return }
        
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
        } catch {
            print("Sound error")
        }
    }
    
    
    
    func navigateToGame(mode: GameMode) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let vc = storyboard.instantiateViewController(withIdentifier: "ViewController") as? ViewController {
            vc.gameMode = mode
            
            let nav = UINavigationController(rootViewController: vc)
            self.present(nav, animated: true)
        }
    }
    
    
}
