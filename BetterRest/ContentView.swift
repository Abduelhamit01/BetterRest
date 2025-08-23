//
//  ContentView.swift
//  BetterRest
//
//  Created by Abdülhamit on 19.07.25.
//

import CoreML
import SwiftUI

struct ContentView: View {
    @State private var wakeUp = defaultWakeTime
    @State private var sleepAmount = 8.0
    @State private var coffeeAmount = 1
    
    var body: some View {
        NavigationStack{
            Form{
                Text("When do you wake up?")
                    .font(.headline)
                
                
                DatePicker("Please enter a time", selection: $wakeUp, displayedComponents: .hourAndMinute)
                    .labelsHidden()
                
                
                Section {
                    Text("Desired amount of sleep")
                        .font(.headline)
                    
                    
                    Stepper("\(sleepAmount.formatted()) hours", value: $sleepAmount, in: 4...12, step: 0.25)
                }
                Text("Daily coffee intake")
                    .font(.headline)
                
                
                Picker(selection: $coffeeAmount, label: Text("Coffee intake")) {
                    ForEach(1...20, id: \.self) {
                        Text("\($0) cup")
                    }
                }
                Section{
                    Text ("Recommended Bed Time:")
                        .font(.headline)
                    Text(recommendedBedTime)
                }
            }
            .navigationTitle("BetterRest")
          
        }
    }
    
    
    static var defaultWakeTime: Date {
        var components = DateComponents ()
        components.hour = 7
        components.minute = 0
        return Calendar.current.date(from: components) ?? .now
    }
    
    private var recommendedBedTime: String {
        do{
            let config = MLModelConfiguration()
            let model = try SleepCalculator(configuration: config)
            let components = Calendar.current.dateComponents([.hour, .minute], from: wakeUp)
            let hour = (components.hour ?? 0) * 60 * 60
            let minute = (components.minute ?? 0) * 60
            
            let prediction = try model.prediction(wake: Double(hour + minute), estimatedSleep: sleepAmount, coffee: Double(coffeeAmount))
            
            
            let sleepTime = wakeUp - prediction.actualSleep
            
            let formattedSleepTime = sleepTime.formatted(date: .omitted, time: .shortened)
            
            return formattedSleepTime
        } catch {
            return "Error"
        }
    }
}

#Preview {
    ContentView()
}
