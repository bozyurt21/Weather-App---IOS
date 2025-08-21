//
//  WeatherManager.swift
//  Clima
//
//  Created by Bensu Özyurt on 20.08.2025.
//  Copyright © 2025 App Brewery. All rights reserved.
//

import Foundation

protocol WeatherManagerDelegate {
    func didUpdateWeather(_ weatherManager: WeatherManager,_ weather: WeatherModel)
    func didFailWithError(error: Error)
}

struct WeatherManager {
    let url = "https://api.openweathermap.org/data/2.5/weather?appid=517a34c9139db31c10b18e5e05b2dd21&units=metric"
    var delegate : WeatherManagerDelegate?
    
    func fetchWeather(cityName: String) {
        let urlString = "\(url)&q=\(cityName)"
        performRequest(urlString)
    }
    
    func fetchLocationWeather(_ lon: Double, _ lat: Double) {
        let urlString = "\(url)&lon=\(lon)&lat=\(lat)"
        performRequest(urlString)
    }
    
    func performRequest(_ urlString: String) {
        // Step 1: Create URL
        if let url = URL(string: urlString) {
            // Step 2: Create a URL session
            let urlSession = URLSession(configuration: .default)
            // Step 3: Give the session a task
            let task = urlSession.dataTask(with: url) { (data, response, error) in
                if (error != nil) {
                    self.delegate?.didFailWithError(error: error!)
                    return // end the function
                }
                
                if let safeData = data {
                    if let weather = self.parseJSON(safeData) {
                        self.delegate?.didUpdateWeather(self, weather)
                    }
                    
                    
                }
            }
            // Step 4: Start the task
            task.resume()
            
        }
    }
    
    // Parsing JSON
    func parseJSON(_ weatherData: Data) -> WeatherModel?{
        let decoder = JSONDecoder()
        do {
            let decodedData = try decoder.decode(WeatherData.self, from: weatherData)
            let id = decodedData.weather[0].id
            let temp = decodedData.main.temp
            let cityName = decodedData.name
            
            let weatherModel = WeatherModel(conditionId: id, cityName: cityName, temperature: temp)
            return weatherModel
        }
        catch{
            delegate?.didFailWithError(error: error)
            return nil
        }
        
    }
    
    
    
}
