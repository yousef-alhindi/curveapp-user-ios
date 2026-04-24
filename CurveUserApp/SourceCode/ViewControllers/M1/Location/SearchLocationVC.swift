//
//  SearchLocationVC.swift
//  CurveUserApp
//
//  Created by fluper on 23/04/24.
//

import UIKit
import GoogleMaps
import GooglePlaces

class SearchLocationVC: UIViewController {

    @IBOutlet weak var txtSearchLocation: UITextField!
    @IBOutlet weak var tblRecentSearches: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapSearchAddress(_ sender: UIButton) {
        let autocompleteController = GMSAutocompleteViewController()
        autocompleteController.delegate = self
        autocompleteController.modalPresentationStyle = .overFullScreen
        autocompleteController.modalTransitionStyle = .crossDissolve
        present(autocompleteController, animated: true, completion: nil)
    }
    
    @IBAction func btnTapCurrentLocation(_ sender: UIButton) {
        let vc = LocationVC.instantiate(fromAppStoryboard: .Home)
        vc.locationScreenType = 0
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapClear(_ sender: UIButton) {
    }
    
}
extension SearchLocationVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 5
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblRecentSearches.dequeueReusableCell(withIdentifier: "RecentSearchesTableCell", for: indexPath) as! RecentSearchesTableCell
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 30
    }
}

extension SearchLocationVC: GMSAutocompleteViewControllerDelegate {
    func viewController(_ viewController: GMSAutocompleteViewController, didAutocompleteWith place: GMSPlace) {
        kSharedAppDelegate.latitude = place.coordinate.latitude
        kSharedAppDelegate.longitude = place.coordinate.longitude
       // self.setUI(location: place.coordinate)
        kSharedAppDelegate.getLocation = place.formattedAddress ?? ""
       dismiss(animated: true, completion: {
           self.navigationController?.popViewController(animated: true)
       })
    }
  
    func viewController(_ viewController: GMSAutocompleteViewController, didFailAutocompleteWithError error: Error) {
        
    }
    
    func wasCancelled(_ viewController: GMSAutocompleteViewController) {
        dismiss(animated: true, completion: nil)
    }
}
