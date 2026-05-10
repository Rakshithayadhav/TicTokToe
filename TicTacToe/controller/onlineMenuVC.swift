//
//  onlineMenuVC.swift
//  TicTacToe
//
//  Created by apple on 10/05/26.
//
import UIKit
class OnlineMenuVC: UIViewController {
    var gameMode: GameMode = .solo

    @IBAction func createRoomTapped(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "CreateRoomVC") as! CreateRoomVC
        navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction func joinRoomTapped(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "JoinRoomVC") as! JoinRoomVC
        navigationController?.pushViewController(vc, animated: true)
    }
}
