//
//  ViewController.swift
//  FavorilerSepetim
//
//  Created by Aysu on 13.02.2026.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        navigationController?.navigationBar.topItem?.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.add, target: self, action: #selector(selectorTiklandi))
    }

    @objc func selectorTiklandi () {
        performSegue(withIdentifier: "toDetailsVC", sender: nil)
    }

}

