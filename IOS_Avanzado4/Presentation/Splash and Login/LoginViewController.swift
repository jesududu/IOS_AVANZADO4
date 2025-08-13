//
//
//  Created by Jesus Bueno.
//
//

import UIKit

class LoginViewController: UIViewController {

    @IBOutlet weak var txtUsername: UITextField!
    @IBOutlet weak var txtPassword: UITextField!
    @IBOutlet weak var btnAcept: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    private let viewModel: LoginViewModel
    
    init(viewModel: LoginViewModel) {
        self.viewModel = viewModel
        super.init(nibName: String(describing: LoginViewController.self), bundle:  nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func configureView() {
        txtUsername.placeholder = "Email"
        txtPassword.placeholder = "Contraseña"
        btnAcept.setTitle("Aceptar", for: .normal)
        view.addGestureRecognizer(
            UITapGestureRecognizer(
                target: self,
                action: #selector(dismissKeyboard)
            )
        )
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
        navigationController?.isNavigationBarHidden = true
        addObservers()
    }

    @IBAction func btnAcceptTapped(_ sender: Any) {
        let (valid, message) = viewModel.validateData(username: txtUsername.text, password: txtPassword.text)
        if !valid {
            self.showMessage(message)
            return
        }
        viewModel.loginWith(username: txtUsername.text!, password: txtPassword.text!)
    }
    
    private func addObservers() {
        
        viewModel.loginStateChanged.bind { [weak self] state in
            guard let weakSelf = self else { return }
            switch state {
            case .success:
                weakSelf.clearTextFields()
                weakSelf.activityIndicator.stopAnimating()
                let useCase = HeroesUseCase(apiProvider: GAFApiProvider())
                let viewModel = HeroesViewModel(heroesUseCase: useCase)
                let heroesvc = HeroesController(viewModel: viewModel)
                weakSelf.navigationController?.pushViewController(heroesvc, animated: true)
            case .failure(let error):
                weakSelf.activityIndicator.stopAnimating()
                weakSelf.showMessage(error.localizedDescription)
            case .loading:
                weakSelf.activityIndicator.startAnimating()
            case .none:
                break
            }
        }
    }
    
    private func clearTextFields() {
        txtUsername.text = nil
        txtPassword.text = nil
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
}

extension LoginViewController: UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.dismissKeyboard()
        return false
    }
}
