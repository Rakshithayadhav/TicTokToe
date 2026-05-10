import FirebaseFirestore
import FirebaseAuth

class FirebaseManager {
    static let shared = FirebaseManager()
    private let db = Firestore.firestore()
    
    var roomCode: String?
    var myRole: String? // "X" or "O"
    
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
                return a   // "X" or "O"
            }
        }
        return nil
    }
    
    // MARK: - Create Room
    func createRoom(completion: @escaping (String) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let code = String((0..<6).map { _ in "0123456789".randomElement()! })
        
        let room: [String: Any] = [
            "code": code,
            "board": Array(repeating: "", count: 9),
            "turn": "X",
            "status": "waiting",
            "winner": "",
            "players": [
                "X": uid
            ]
        ]
        
        db.collection("rooms").document(code).setData(room)
        
        self.roomCode = code
        self.myRole = "X"
        
        completion(code)
    }
    
    // MARK: - Join Room
    func joinRoom(code: String, completion: @escaping (Bool) -> Void) {
        
        guard let uid = Auth.auth().currentUser?.uid else {
            completion(false)
            return
        }
        
        let ref = db.collection("rooms").document(code)
        
        ref.getDocument { snap, error in
            
            // ❌ Room doesn't exist
            guard let data = snap?.data() else {
                print("❌ Room not found")
                completion(false)
                return
            }
            
            guard let players = data["players"] as? [String: String] else {
                completion(false)
                return
            }
            
            // ❌ Room already full
            if players["O"] != nil {
                print("❌ Room full")
                completion(false)
                return
            }
            
            // ✅ JOIN SUCCESS
            ref.updateData([
                "players.O": uid,
                "status": "playing"
            ])
            
            self.roomCode = code
            self.myRole = "O"
            
            completion(true)
        }
    }
    
    // MARK: - Listen Game
    func listenGame(update: @escaping ([String: Any]) -> Void) {
        guard let code = roomCode else { return }
        
        db.collection("rooms").document(code)
            .addSnapshotListener { snap, _ in
                guard let data = snap?.data() else { return }
                update(data)
            }
    }
    
    // MARK: - Make Move (IMPORTANT FIX)
    func makeMove(index: Int) {
        guard let code = roomCode,
              let uid = Auth.auth().currentUser?.uid else { return }
        
        let ref = db.collection("rooms").document(code)
        
        ref.getDocument { snap, _ in
            guard var data = snap?.data(),
                  var board = data["board"] as? [String],
                  let turn = data["turn"] as? String,
                  let players = data["players"] as? [String: String],
                  let status = data["status"] as? String,
                  status == "playing"
            else { return }
            
            // 🧠 identify my role
            let myRole = (players["X"] == uid) ? "X" : "O"
            
            // ❌ not my turn
            if myRole != turn { return }
            
            // ❌ cell already filled
            if board[index] != "" { return }
            
            // ✔ make move
            board[index] = myRole
            
            // ✔ check winner (ADD HERE 👇)
            if let winner = self.checkWinner(board) {
                ref.updateData([
                    "board": board,
                    "winner": winner,
                    "status": "finished"
                ])
                return
            }
            
            // ✔ switch turn
            let nextTurn = (turn == "X") ? "O" : "X"
            
            // ✔ update normal move
            ref.updateData([
                "board": board,
                "turn": nextTurn
            ])
        }
    }
}
