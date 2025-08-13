//
//
//  Created by Jesus Bueno on 12/8/25.
//


import UIKit
import MapKit

enum SectionTrnasformations: Int {
    case main
}

class HeroDetailController: UIViewController {
    
    @IBOutlet weak var lbTitle: UILabel!
    @IBOutlet weak var mapView: MKMapView!
    @IBOutlet weak var segmentMapType: UISegmentedControl!
    @IBOutlet weak var textDescription: UITextView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var containerTransformations: UIView!
    
    private var viewModel: HeroDetailViewModel
    private let locationManager = CLLocationManager()
    private var dataSource: UICollectionViewDiffableDataSource<SectionTrnasformations, HeroTransformation>?
    
    private var scenes: [CLLocationCoordinate2D: MKLookAroundScene] = [:]
    
    init(viewModel: HeroDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: String(describing: HeroDetailController.self), bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func configureView() {
        mapView.showsUserLocation = true
        mapView.showsUserTrackingButton = true
        textDescription.text = viewModel.heroDescription()
        lbTitle.text = viewModel.getTitle()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
        configureCollectionView()
        mapView.delegate = self
        checkLocationAuthorizationStatus()
        observeChangesInStatus()
        viewModel.loadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.isNavigationBarHidden = false
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.isNavigationBarHidden = true
    }
    
    @IBAction func typeMapChanged(_ sender: UISegmentedControl) {
        switch sender.selectedSegmentIndex {
        case 0:
            mapView.mapType = .standard
        case 1:
            mapView.mapType = .satellite
        case 2:
            mapView.mapType = .hybrid
        default:
            break
        }
    }
    
    private func observeChangesInStatus() {
        self.viewModel.statusChanged.bind {[weak self] status in
            switch status {
            case .updatedLocations:
                self?.updateLocations()
                print("Locations Updated")
                
            case .errorUpdatingLocations(message: let message):
                print(message)
                
            case .updatedTransformations(let items):
                print("Transformations Updated")
                DispatchQueue.main.async {
                    if items.isEmpty {
                        self?.containerTransformations.isHidden = true
                        return
                    }
                    var snapshot =  NSDiffableDataSourceSnapshot<SectionTrnasformations, HeroTransformation>()
                    snapshot.appendSections([.main])
                    snapshot.appendItems(items, toSection: .main)
                    self?.dataSource?.apply(snapshot, animatingDifferences: true)
                }
            case .errorUpdatingTransformations(message: let message):
                self?.showMessage(message)
            case .none:
                break
            }
        }
    }
    
    private func updateLocations() {
        DispatchQueue.main.async {
            self.mapView.removeAnnotations(self.mapView.annotations)
            self.mapView.addAnnotations(self.viewModel.annotations)
            
            if let annotation = self.viewModel.annotations.first {
                print("Pedro - Latitud \(annotation.coordinate.latitude)")
                print("Pedro - Longitud \(annotation.coordinate.longitude)")
                self.mapView.region = MKCoordinateRegion(center: annotation.coordinate,
                                                         latitudinalMeters: 100000,
                                                         longitudinalMeters: 100000)
            }
        }
    }
    
    private func checkLocationAuthorizationStatus() {
        let authorizationStatus = locationManager.authorizationStatus
        
        switch authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .restricted, .denied:
            mapView.showsUserLocation = false
            mapView.showsUserTrackingButton = false
        case .authorizedAlways, .authorizedWhenInUse:
            locationManager.startUpdatingLocation()
        @unknown default:
            break
        }
    }
    
    private func configureCollectionView() {
        collectionView.delegate = self
        let cellRegister = UICollectionView.CellRegistration<TransformationCell, HeroTransformation>(cellNib: UINib(nibName: TransformationCell.identifier, bundle: nil)) { cell, indexPath, transformation in
            cell.configure(with: transformation)
        }
        
        dataSource = UICollectionViewDiffableDataSource(collectionView: collectionView) { collectionView, indexPath, heroTransformation in
            
            let cell = collectionView.dequeueConfiguredReusableCell(using: cellRegister,
                                                                    for: indexPath,
                                                                    item: heroTransformation)
            return cell
        }
    }
}

extension HeroDetailController: MKMapViewDelegate {
    
    func mapView(_ mapView: MKMapView, viewFor annotation: any MKAnnotation) -> MKAnnotationView? {
        
        guard annotation is HeroAnnotation else { return nil }
        
        let identifier = DragonBallAnnotationView.identifier
        if let view = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) {
            return view
        }
        return DragonBallAnnotationView(annotation: annotation, reuseIdentifier: identifier)
    }
    
    /// Cuando el "Call out accessory" de una annotation view es pulsado, si está diponible mostrarmos
    /// un controller LookAround para al localización, si no mostramos un alert
    func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
        guard let coordinate = view.annotation?.coordinate else {
            return
        }
        Task { @MainActor in
            if let scene = await self.getLookAroundSceneFor(coordinate: coordinate) {
                let lavc = MKLookAroundViewController(scene: scene)
                self.present(lavc, animated: true)
            } else {
                showMessage("No look arround available for this coordinate")
            }
        }
    }
    
    
    /// Obtine la scene si está disponible para mostrar Look around de una localización.
    /// Las scenas las guardamos en un diccionario para no volver a pedirla si ya la tenemos ya que es costoso
    /// Y si ya la ahbñias obtenido con anterioridad la devovlemos.
    /// - Parameter coordinate: Coordenada
    /// - Returns: La scene para el Lookaround y existe
    private func getLookAroundSceneFor(coordinate: CLLocationCoordinate2D) async -> MKLookAroundScene? {
        // si ya la tenemos la devolvemos
        if let scene = scenes[coordinate] {
            return scene
        }
        // Creamos el request
        let request = MKLookAroundSceneRequest(coordinate: coordinate)
        do {
            // De la petición obtenemmos la scene (Esto es un procedimiento asincrono por eso lo de await,
            // no le deis mucha importnacia ahora mismo que lo ve´reis en asincronismo, solo tenend en cuenta
            // de que hay que usarlo para obtener una variable o una función que son "async"
            if let scene = try await request.scene {
                scenes[coordinate] = scene
                return scene
            } else {
                return nil
            }
        } catch {
            return nil
        }
    }
}

extension HeroDetailController: UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let transformation = viewModel.transformationFor(indexPath: indexPath) else { return }
        let viewModel = TransformationViewModel(transformation: transformation)
        let transformationController = TransformationController(viewModel: viewModel)
        self.present(transformationController, animated: true)
     
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.bounds.size.width / 2, height: collectionView.bounds.size.height)
    }
}

/// Extensión de CLLocationCoordinate2D  para conformar el protocol Hashable, necesario para usar como clave
/// un objeto en un diccionario. Es lo que acemos, usamos la coordenada  como clave para guardar las scenes
/// obtenidas en "scenes" y poder reutilizarlas.
extension CLLocationCoordinate2D: @retroactive Hashable {
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(latitude)
        hasher.combine(longitude)
    }
}
