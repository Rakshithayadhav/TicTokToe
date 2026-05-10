import UIKit

class CreateRoomVC: UIViewController {

    @IBOutlet weak var codeLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        codeLabel.layer.cornerRadius = 10
        codeLabel.clipsToBounds = true

        FirebaseManager.shared.createRoom { code in
            DispatchQueue.main.async {
                self.codeLabel.text = code
            }
        }

        listenForPlayerJoin()
    }

    func listenForPlayerJoin() {
        FirebaseManager.shared.listenGame { [weak self] data in
            guard let self = self else { return }

            let status = data["status"] as? String ?? ""

            if status == "playing" {
                DispatchQueue.main.async {
                    self.navigateToGame()
                }
            }
        }
    }

    @IBAction func startGame(_ sender: UIButton) {
        navigateToGame()
    }

    func navigateToGame() {
        let vc = storyboard?.instantiateViewController(withIdentifier: "ViewController") as! ViewController
        vc.gameMode = .online
        navigationController?.pushViewController(vc, animated: true)
    }
}
