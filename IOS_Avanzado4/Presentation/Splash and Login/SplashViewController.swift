//
//
//  Created by Jesus Bueno on 12/8/25.
//

import UIKit

class SplashViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.isNavigationBarHidden = true
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if let _ = KeyChainStorage().getToken() {
            let heroesvc = HeroesController()
            navigationController?.pushViewController(heroesvc, animated: animated)
        } else {
            let viewModel = LoginViewModel(useCase: LoginUseCase())
            let loginvc = LoginViewController(viewModel: viewModel)
            navigationController?.pushViewController(loginvc, animated: animated)
        }
    }
}
