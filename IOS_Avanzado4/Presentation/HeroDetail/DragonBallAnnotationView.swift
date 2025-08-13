//
//
//  Created by Jesus Bueno on 12/8/25.
//


import MapKit

final class DragonBallAnnotationView: MKAnnotationView {
    
    static var identifier: String {
        String(describing: type(of: self))
    }
    
    
    override init(annotation: (any MKAnnotation)?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        centerOffset = CGPoint(x: 0, y: -frame.size.height / 2)
        canShowCallout = true
        setupUI()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        let view = UIImageView.init(image: UIImage(resource: .bolaDragon))
        addSubview(view)
        view.frame = frame
        rightCalloutAccessoryView = UIButton.init(type: .detailDisclosure)
    }
}
