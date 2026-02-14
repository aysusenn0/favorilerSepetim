//
//  DetailsViewController.swift
//  FavorilerSepetim
//
//  Created by Aysu on 13.02.2026.
//

import CoreData
import UIKit

class DetailsViewController: UIViewController, UIImagePickerControllerDelegate,
    UINavigationControllerDelegate
{
    @IBOutlet weak var kaydetButton: UIButton!
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var markaTextField: UITextField!
    @IBOutlet weak var bedenTextField: UITextField!
    @IBOutlet weak var fiyatTextField: UITextField!
    @IBOutlet weak var isimTextField: UITextField!

    var secilenUrunIsmi = ""
    var secilenUrunUUID: UUID?
    override func viewDidLoad() {
        super.viewDidLoad()

        if secilenUrunIsmi != "" {
            kaydetButton.isHidden = true
            kaydetButton.isUserInteractionEnabled = false
            if let uuidString = secilenUrunUUID?.uuidString {

                let appDelegate = UIApplication.shared.delegate as! AppDelegate
                let context = appDelegate.persistentContainer.viewContext

                let fetchRequest = NSFetchRequest<NSFetchRequestResult>(
                    entityName: "Alisveris"
                )

                fetchRequest.returnsObjectsAsFaults = false

                fetchRequest.predicate = NSPredicate(
                    format: "id = %@",
                    uuidString
                )  //id şuna eşit olanları getir %@ ile

                do {
                    let sonuclar = try context.fetch(fetchRequest)

                    if sonuclar.count > 0 {

                        for sonuc in sonuclar as! [NSManagedObject] {
                            if let isim = sonuc.value(forKey: "isim") as? String
                            {
                                isimTextField.text = isim
                            }
                            if let fiyat = sonuc.value(forKey: "fiyat") as? Int
                            {
                                fiyatTextField.text = String(fiyat)
                            }
                            if let beden = sonuc.value(forKey: "beden")
                                as? String
                            {
                                bedenTextField.text = beden
                            }
                            if let marka = sonuc.value(forKey: "marka")
                                as? String
                            {
                                markaTextField.text = marka
                            }
                            if let gorselData = sonuc.value(forKey: "gorsel")
                                as? Data
                            {
                                let image = UIImage(data: gorselData)
                                imageView.image = image
                            }
                        }
                    }
                } catch {
                    print("hata var")
                }
            }
        } else {
            isimTextField.text = ""
            fiyatTextField.text = ""
            markaTextField.text = ""
            bedenTextField.text = ""
        }

        let gestureRecognizer = UITapGestureRecognizer(
            target: self,
            action: #selector(dismissKeyboard)
        )
        view.addGestureRecognizer(gestureRecognizer)

    }

    @objc func dismissKeyboard() {
        view.endEditing(true)

        imageView.isUserInteractionEnabled = true

        let imageGestureRecognizer = UITapGestureRecognizer(
            target: self,
            action: #selector(gorselSec)
        )
        imageView.addGestureRecognizer(imageGestureRecognizer)

    }

    @objc func gorselSec() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        present(picker, animated: true, completion: nil)
    }

    func imagePickerController(
        _ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey:
            Any]
    ) {
        imageView.image = info[.originalImage] as? UIImage
        kaydetButton.isUserInteractionEnabled = true
        self.dismiss(animated: true, completion: nil)
    }

    @IBAction func kaydetOnlicked(_ sender: Any) {
        kaydetButton.isHidden = false
        let appDelegate = UIApplication.shared.delegate as! AppDelegate

        let context = appDelegate.persistentContainer.viewContext

        let alisveris = NSEntityDescription.insertNewObject(
            forEntityName: "Alisveris",
            into: context
        )

        alisveris.setValue(isimTextField.text!, forKey: "isim")
        alisveris.setValue(bedenTextField.text!, forKey: "beden")
        alisveris.setValue(markaTextField.text!, forKey: "marka")
        if let fiyat = Int(fiyatTextField.text!) {
            alisveris.setValue(fiyat, forKey: "fiyat")
        }
        alisveris.setValue(UUID(), forKey: "id")
        let data = imageView.image!.jpegData(compressionQuality: 0.5)  //sıkıştırma miktarı

        alisveris.setValue(data, forKey: "gorsel")

        do {
            try context.save()
            print("Kayit edildi")
        } catch {
            print("Kaydedilemedi.")
        }

        NotificationCenter.default.post(
            name: NSNotification.Name(rawValue: "Veri Eklendi"),
            object: nil
        )

        self.navigationController?.popViewController(animated: true)  //geri gelirken

    }
}
