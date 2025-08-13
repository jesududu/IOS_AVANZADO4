//
//
//  Created by Jesus Bueno on 12/8/25.
//

import UIKit
import Kingfisher

class HeroCell: UICollectionViewCell {
    
    static var identifier = String(describing: HeroCell.self)

    @IBOutlet weak var imgHero: UIImageView!
    @IBOutlet weak var lbName: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.layer.cornerRadius = 8.0
        self.layer.shadowColor = UIColor.black.withAlphaComponent(0.15).cgColor
        self.layer.shadowOffset = CGSize(width: 0, height: 4)
        self.layer.shadowRadius = 4
        self.layer.shadowOpacity = 1
        self.layer.masksToBounds = false
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imgHero.image = nil
    }
    
    func configureWith(hero: Hero) {
        lbName.text = hero.name
        if let photo = hero.photo {
            imgHero.kf.setImage(with: URL(string: photo), options: [.transition(.fade(0.3)), .forceTransition])
        }
    }
}


