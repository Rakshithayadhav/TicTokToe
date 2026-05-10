//import UIKit
//
//class JoinRoomVC: UIViewController {
//
//    @IBOutlet weak var codeTextField: UITextField!
//    
//    @IBAction func joinTapped(_ sender: UIButton) {
//        
//        let code = codeTextField.text ?? ""
//        
//        FirebaseManager.shared.joinRoom(code: code) { success in
//            
//            DispatchQueue.main.async {
//                if success {
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "ViewController") as! ViewController
//                    self.navigationController?.pushViewController(vc, animated: true)
//                } else {
//                    print("Room full ❌")
//                }
//            }
//        }
//    }
//}


import UIKit
class JoinRoomVC: UIViewController {
    @IBOutlet weak var codeTextField: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
        codeTextField.layer.cornerRadius = 10
        codeTextField.clipsToBounds = true
    }
  @IBAction func joinTapped(_ sender: UIButton) {
        
        let code = codeTextField.text ?? ""
        
        guard !code.isEmpty else {
            showToast(message: "Please enter room code")
            return
        }

        FirebaseManager.shared.joinRoom(code: code) { success in
            
            DispatchQueue.main.async {
                if success {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "ViewController") as! ViewController
                    self.navigationController?.pushViewController(vc, animated: true)
                } else {
                    self.showToast(message: "❌ Room not found or full")
                }
            }
        }
    }
    
    
    func showToast(message: String) {
        let toast = UILabel()
        toast.text = message
        toast.textAlignment = .center
        toast.textColor = .white
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        toast.font = UIFont.systemFont(ofSize: 14)
        toast.alpha = 0
        toast.numberOfLines = 0

        let width = self.view.frame.width - 40
        toast.frame = CGRect(x: 20,
                             y: self.view.frame.height - 120,
                             width: width,
                             height: 40)

        toast.layer.cornerRadius = 10
        toast.clipsToBounds = true

        self.view.addSubview(toast)

        UIView.animate(withDuration: 0.3) {
            toast.alpha = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            UIView.animate(withDuration: 0.3, animations: {
                toast.alpha = 0
            }) { _ in
                toast.removeFromSuperview()
            }
        }
    }
}
