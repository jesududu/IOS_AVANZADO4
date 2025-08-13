//
//
//  Created by Jesus Bueno on 12/8/25.
//


import MapKit

struct HeroLocation {
    
    let id: String
    let latitude: String
    let longitude: String
    let date: String?

    init(id: String, latitude: String, longitude: String, date: String?) {
        self.id = id
        self.latitude = latitude
        self.longitude = longitude
        self.date = date
    }

    init(location: MOLocation) {
        self.id = location.id ?? ""
        self.latitude = location.latitude ?? ""
        self.longitude = location.longitude ??  ""
        self.date = location.date
    }
}

extension HeroLocation {

    var coordinate: CLLocationCoordinate2D? {
        guard let latitude = Double(self.latitude),
              let longitude = Double(self.longitude),
              abs(latitude) <= 90,
              abs(longitude) <= 180 else {
            return nil
        }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var dataFormatted: String? {
        guard let dateStr = date else { return nil}
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        if let date = dateFormatter.date(from: dateStr) {
            dateFormatter.dateStyle = .medium
            return dateFormatter.string(from: date)
        }
        return nil
    }
}
