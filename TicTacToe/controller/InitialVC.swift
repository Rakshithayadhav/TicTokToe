//
//  InitialVC.swift
//  TicTacToe
//
//  Created by apple on 06/05/26.
//
enum GameMode {
    case solo
    case local
    case online
}

import UIKit
import FirebaseAuth

class InitialVC: UIViewController {

    @IBOutlet weak var withlocalfriends: UIButton!
    @IBOutlet weak var solo: UIButton!
    @IBOutlet weak var online: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    
        Auth.auth().signInAnonymously { authResult, error in
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }
            
            if let user = authResult?.user {
                print("User ID: \(user.uid)")
            }
        }
    }

    @IBAction func soloTapped(_ sender: UIButton) {
        navigateToGame(mode: .solo)
        print("Solo Clicked")
    }

    @IBAction func localTapped(_ sender: UIButton) {
        navigateToGame(mode: .local)
    }
    
    @IBAction func onlineTapped(_ sender: UIButton) {
        navigateToOnlineGame(mode: .online)
    }
        
        func navigateToOnlineGame(mode: GameMode) {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let vc = storyboard.instantiateViewController(withIdentifier: "OnlineMenuVC") as? OnlineMenuVC {
                vc.gameMode = mode
                self.navigationController?.pushViewController(vc, animated: true)
                print("taped naviagtion")
            }
        }
    
    func navigateToGame(mode: GameMode) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let vc = storyboard.instantiateViewController(withIdentifier: "ViewController") as? ViewController {
            vc.gameMode = mode
            self.navigationController?.pushViewController(vc, animated: true)
            print("taped naviagtion")
        }
    }
}
