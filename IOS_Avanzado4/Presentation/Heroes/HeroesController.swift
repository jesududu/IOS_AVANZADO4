//
//
//  Created by Jesus Bueno on 12/8/25.
//

import UIKit

class HeroesController: UIViewController {
    
    @IBOutlet weak var segmentSorting: UISegmentedControl!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var searchBar: UISearchBar!
    
    private let viewModel: HeroesViewModel
    private var dataSource: UICollectionViewDiffableDataSource<SectionHeroes, Hero>?

    init(viewModel: HeroesViewModel = HeroesViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: String(describing: HeroesController.self), bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.delegate = self
        configureDataSource()
        searchBar.delegate = self
        viewModel.statusChnged.bind { [weak self] status in
                guard let datasource = self?.dataSource else { return }
                switch status {
                case .dataLoaded:
                    DispatchQueue.main.async {
                        var snapshot = NSDiffableDataSourceSnapshot<SectionHeroes, Hero>()
                        if !snapshot.sectionIdentifiers.contains([.main]) {
                            snapshot.appendSections([.main])
                        }
                        snapshot.appendItems(self?.viewModel.getHeroes() ?? [], toSection: .main)
                        datasource.apply(snapshot, animatingDifferences: false)
                    }
                case .error(let msg):
                    if let msg {
                        self?.showMessage(msg)
                    }
                default:
                    break
                }
        }
        viewModel.loadData()
    }
    
    @IBAction func btnLogoutTapped(_ sender: Any) {
        KeyChainStorage().deleteToken()
        StoreDataProvider.shared.clearBBDD()
        navigationController?.popToRootViewController(animated: true)
    }
    
    @IBAction func changeSortingTapped(_ sender: UISegmentedControl) {
        switch sender.selectedSegmentIndex {
        case 0:
            viewModel.sortHeroesByName(ascending: true)
        case 1:
            viewModel.sortHeroesByName(ascending: false)
        default:
            break
        }
    }
}

extension HeroesController {
    
    private func configureDataSource() {
        
        let cellRegistration = UICollectionView.CellRegistration<HeroCell, Hero>(cellNib: UINib(nibName: HeroCell.identifier, bundle: nil)) { cell, indexPath, hero in
            cell.configureWith(hero: hero)
        }

        dataSource = UICollectionViewDiffableDataSource(collectionView: collectionView, cellProvider: { collectionView, indexPath, hero in
            let cell = collectionView.dequeueConfiguredReusableCell(using: cellRegistration,
                                                                    for: indexPath,
                                                                    item: hero)
            return cell
        })
    }
    
}

extension HeroesController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.bounds.size.width / 2) - 10,
                      height: ((collectionView.bounds.size.width / 2) - 10))
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let hero = viewModel.getHeroAt(index: indexPath.row) {
            let viewModel  = HeroDetailViewModel(hero: hero)
            let heroDetailVC = HeroDetailController(viewModel: viewModel)
            navigationController?.pushViewController(heroDetailVC, animated: true)
        }
    }
}


extension HeroesController: UISearchBarDelegate {
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        searchBar.showsCancelButton = !searchText.isEmpty
        let text = searchText.isEmpty ? nil : searchText
        viewModel.filterHeroesBy(name: text, ascending: segmentSorting.selectedSegmentIndex == 0)
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        searchBar.showsCancelButton = false
    }
}
