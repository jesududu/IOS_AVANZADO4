//
//
//  Created by Jesus Bueno on 12/8/25.
//


import UIKit
import Kingfisher

class TransformationController: UIViewController {

    @IBOutlet weak var imgTransformation: UIImageView!
    @IBOutlet weak var textDescription: UITextView!
    @IBOutlet weak var lbTitle: UILabel!
    
    let viewModel: TransformationProtocol
    
    init(viewModel: TransformationProtocol) {
        self.viewModel = viewModel
        super.init(nibName: String(describing: TransformationController.self), bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if let photo = viewModel.getImage() {
            imgTransformation.kf.setImage(with: URL(string: photo), options: [.transition(.fade(0.2)), .forceTransition])
        }
        lbTitle.text = viewModel.getTitle()
        textDescription.text = viewModel.getDescription()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.isNavigationBarHidden = false
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.isNavigationBarHidden = true
    }
}

