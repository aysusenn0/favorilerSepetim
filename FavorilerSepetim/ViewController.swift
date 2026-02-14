//
//  ViewController.swift
//  FavorilerSepetim
//
//  Created by Aysu on 13.02.2026.
//

import CoreData
import UIKit

class ViewController: UIViewController, UITableViewDataSource,
    UITableViewDelegate
{
    @IBOutlet weak var tableView: UITableView!

    var isimDizisi: [String] = []
    var idDizisi: [UUID] = []

    var secilenIsim = ""
    var secilenUUID: UUID?

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.navigationBar.topItem?.rightBarButtonItem =
            UIBarButtonItem(
                barButtonSystemItem: UIBarButtonItem.SystemItem.add,
                target: self,
                action: #selector(selectorTiklandi)
            )

        tableView.delegate = self
        tableView.dataSource = self

        verileriAl()
    }

    override func viewWillAppear(_ animated: Bool) {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(verileriAl),
            name: NSNotification.Name("Veri Eklendi"),
            object: nil
        )
    }

    @objc func selectorTiklandi() {
        secilenIsim = ""
        performSegue(withIdentifier: "toDetailsVC", sender: nil)
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        return isimDizisi.count
    }

    @objc func verileriAl() {
        isimDizisi.removeAll(keepingCapacity: false)  //diziyi silerek başla
        idDizisi.removeAll(keepingCapacity: false)

        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        let context = appDelegate.persistentContainer.viewContext

        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(
            entityName: "Alisveris"
        )

        fetchRequest.returnsObjectsAsFaults = false  //CoreData'da fazla veri için cache kullanımı

        do {
            let sonuclar = try context.fetch(fetchRequest)
            if sonuclar.count > 0 {
                for sonuc in sonuclar as! [NSManagedObject] {
                    if let isim = sonuc.value(forKey: "isim") as? String {
                        isimDizisi.append(isim)
                    }

                    if let id = sonuc.value(forKey: "id") as? UUID {
                        idDizisi.append(id)
                    }

                }
            }

            tableView.reloadData()  //datalar değişti güncelle yeni data geldi.
        } catch {
            print("Hata var.")
        }

    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        let cell = UITableViewCell()
        cell.textLabel?.text = isimDizisi[indexPath.row]
        return cell
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toDetailsVC" {
            let destinationVC = segue.destination as! DetailsViewController
            destinationVC.secilenUrunIsmi = secilenIsim
            destinationVC.secilenUrunUUID = secilenUUID
        }
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        secilenIsim = isimDizisi[indexPath.row]
        secilenUUID = idDizisi[indexPath.row]
        performSegue(withIdentifier: "toDetailsVC", sender: nil)
    }

    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        if editingStyle == .delete {
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            let context = appDelegate.persistentContainer.viewContext

            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(
                entityName: "Alisveris"
            )
            let uuidString = idDizisi[indexPath.row].uuidString

            fetchRequest.predicate = NSPredicate(format: "id = %@", uuidString)

            do {
                let sonuclar = try context.fetch(fetchRequest)
                if sonuclar.count > 0 {

                    for sonuc in sonuclar as! [NSManagedObject] {
                        if let id = sonuc.value(forKey: "id") as? UUID {
                            if id == idDizisi[indexPath.row] {

                                context.delete(sonuc)
                                isimDizisi.remove(at: indexPath.row)
                                idDizisi.remove(at: indexPath.row)

                                self.tableView.reloadData()  //kendini güncelle
                                do {
                                    try context.save()
                                } catch {
                                    print("hata alindi silinip güncellenirken")
                                }
                                break
                                //döngüyü durduyorum çünkü muhtemelen tek sonuç gelecektir ve o silincektir.
                            }
                        }
                    }
                }
            } catch {
                print("hata var")
            }
        }
    }

}
