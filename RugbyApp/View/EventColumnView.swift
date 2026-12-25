import SwiftUI

struct EventColumnView: View {
    let events: [ScoringEvent]
    var body: some View {
        
        VStack(alignment: .center, spacing: 10) {
            
            if events.isEmpty {
                Text("Нет событий")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
            } else {
                ForEach(events) { event in
                    
                    HStack(spacing: 5) {
                        
                        Text(event.playerSurname)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white)
                        
                        Spacer(minLength: 2)
                        
                        Text("\(event.minute)′")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.65))
                            .fixedSize()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

