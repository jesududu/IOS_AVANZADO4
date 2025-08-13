//
//
//  Created by Jesus Bueno on 12/8/25.
//


import UIKit
import Kingfisher

class TransformationCell: UICollectionViewCell {
    
    static let identifier: String =  String(describing: TransformationCell.self)
    
    @IBOutlet weak var imgTransFormation: UIImageView!
    @IBOutlet weak var lbName: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        layer.cornerRadius = 8.0
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imgTransFormation.image = nil
    }
    
    func configure(with transformation: HeroTransformation) {
        if let photo = transformation.photo {
            imgTransFormation.kf.setImage(with: URL(string: photo))
        } else {
            imgTransFormation.image = nil
        }
        lbName.text = transformation.name
        
    }
}
