//
//  ContentView.swift
//  Mercy Or Evil
//
//  Created by Conner Yoon on 5/26/22.
//

import SwiftUI



// MARK: - Mood State Enum
enum MoodState {
    case casual
    case idleMercy
    case pain
    case surprise
    case reliefLight
    case reliefWarning
    case confused
    case traumatized
    case exasperated
    case fear
    case forgiven

    var color: Color {
        switch self {
        case .casual: return .primary
        case .idleMercy, .reliefLight, .forgiven: return .green
        case .pain, .surprise, .exasperated: return .red
        case .reliefWarning: return .yellow
        case .confused: return .orange
        case .traumatized: return .purple
        case .fear: return .blue
        }
    }

    var font: Font {
        switch self {
        case .casual, .idleMercy, .reliefLight, .reliefWarning: return .body
        case .confused, .traumatized, .forgiven: return .callout
        case .pain, .fear: return .title
        case .surprise, .exasperated: return .title
        }
    }

    var showFearBackground: Bool {
        switch self {
        case .fear, .traumatized: return true
        default: return false
        }
    }
}

struct ContentView: View {
    @State var mood: MoodState = .casual
    @State var screamCount = 0
    @State var mercyCount = 0
    @State var totalEvilEver = 0  // Tracks cumulative evil for fear state
    @State var buttonlabel: String

    // Dialogue banks
    let painNoises = ["Ooof!", "Reee!", "Agggh!", "Grk!", "Help!", "Mercy Please!", "OW!", "AHHH THE PAIN!", "STOP IT!", "@!#$@$##@$!"]
    let painNoisesEscalated = ["PLEASE STOP!", "WHY?!", "I CAN'T TAKE IT!", "NO MORE!", "HAVE YOU NO SOUL?!"]
    let causalNoises = ["Whoever you are don't touch the buttons. It's better for the both of us.", "I can't help but feel I know you. Who are you?", "Is this thing on? I can't hear you.", "I keep forgetting. Why am I here?", "Ugh, man this place is cramped", "I'm having some desha fu. I swear I've seen this place before."]
    let idleMercy = ["Who are you?", "Sup", "Is this thing on? I can't hear you.", "...", "Well, I guess this is better than other things happening", "What are you doing?", "What's your name?", "Is something happening there?", "I swear I am repeating myself, but I can't help it"]
    let suprise = ["Wah!", "Noo-!", "Noo not again!", "Oh Go-!", "Ga-!", "Oh I swear-!", "Again? A-!"]
    let activeMercy = ["Thank you...", "That feels better.", "You're kind.", "I appreciate that.", "Keep going, please."]
    let fearDialogue = ["I'm scared of you.", "Please... no more.", "What did I do to deserve this?", "I'm terrified.", "*trembling*"]
    let forgivenDialogue = ["Wow you're real swell. I'm at a loss of words.", "You're actually kind... I misjudged you.", "I think I can trust you.", "Thank you for being patient with me.", "You're a good person."]

    var body: some View {
        ZStack {
            // Fear/dread background - shows when in fear or traumatized state
            if mood.showFearBackground {
                LinearGradient(gradient: Gradient(colors: [.black, .blue]), startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 0.5), value: mood.showFearBackground)
            }

            // Skull visual - grows with screamCount (fear indicator)
            if screamCount > 0 {
                Image(systemName: "skull.fill")
                    .resizable()
                    .foregroundColor(.red.opacity(0.2))
                    .frame(width: min(CGFloat(20.0) * CGFloat(screamCount), 300),
                           height: min(CGFloat(20.0) * CGFloat(screamCount), 300))
                    .animation(.easeInOut(duration: 0.3), value: screamCount)
            }

            VStack {
                // Mood-driven text display
                Text(buttonlabel)
                    .font(mood.font)
                    .foregroundColor(mood.color)
                    .bold()
                    .padding(.bottom, 80)
                    .animation(.easeInOut(duration: 0.2), value: mood.color)

                HStack {
                    // EVIL Button
                    Button {
                        handleEvilButtonPress()
                    } label: {
                        Text("EVIL")
                            .foregroundColor(.black)
                            .fontWeight(.bold)
                            .frame(width: 100.0)
                            .padding(4)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .padding()
                            .background(Color.red)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.primary.opacity(0.35), lineWidth: 4))
                            .shadow(color: .primary.opacity(0.75), radius: 10, x: 4, y: 4)
                    }
                    .frame(maxWidth: .infinity)

                    // Mercy Button
                    Button {
                        handleMercyButtonPress()
                    } label: {
                        Text("Mercy")
                            .foregroundColor(.white)
                            .fontWeight(.bold)
                            .frame(width: 100.0)
                            .padding()
                            .background(Color.green)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white.opacity(0.5), lineWidth: 4))
                            .shadow(color: .primary.opacity(0.75), radius: 10, x: 4, y: 4)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding()
        }
    }

    init() {
        _buttonlabel = State(initialValue: causalNoises[Int.random(in: 0..<causalNoises.count)])
    }
}

// MARK: - Logic Functions
extension ContentView {
    func handleEvilButtonPress() {
        screamCount += 1
        totalEvilEver += 1

        // Check for surprise (evil right after mercy)
        if mercyCount >= 1 {
            mood = .surprise
            buttonlabel = suprise[Int.random(in: 0..<suprise.count)]
            mercyCount = 0
            return
        }

        // Escalate to fear state at high evil counts
        if totalEvilEver >= 20 || screamCount >= 15 {
            mood = .fear
            buttonlabel = fearDialogue[Int.random(in: 0..<fearDialogue.count)]
        }
        // Use escalated pain dialogue at higher counts
        else if screamCount >= 10 {
            mood = .pain
            buttonlabel = painNoisesEscalated[Int.random(in: 0..<painNoisesEscalated.count)]
        }
        // Normal pain
        else {
            mood = .pain
            buttonlabel = painNoises[Int.random(in: 0..<painNoises.count)]
        }

        mercyCount = 0
    }

    func handleMercyButtonPress() {
        mercyCount += 1

        // FORGIVENESS MECHANIC: Sustained kindness (5+ mercy with no evil)
        if mercyCount >= 5 && screamCount == 0 {
            mood = .forgiven
            buttonlabel = forgivenDialogue[Int.random(in: 0..<forgivenDialogue.count)]
            return
        }

        // Active mercy - healing ongoing trauma
        if screamCount > 0 && mercyCount > 1 {
            mood = .reliefLight
            buttonlabel = activeMercy[Int.random(in: 0..<activeMercy.count)]
            screamCount = max(0, screamCount - 1)  // Gradual healing instead of instant reset
            return
        }

        // Response based on accumulated evil
        if screamCount == 0 {
            mood = .idleMercy
            buttonlabel = idleMercy[Int.random(in: 0..<idleMercy.count)]
        }
        else if screamCount >= 50 {
            mood = .exasperated
            buttonlabel = "REALLY?"
            screamCount = 0
        }
        else if screamCount >= 10 {
            mood = .traumatized
            buttonlabel = "OMG. I thought you'd never stop. Please now. Don't do whatever you did, again"
            screamCount = 0
        }
        else if screamCount >= 5 {
            mood = .confused
            buttonlabel = "What were you doing?"
            screamCount = 0
        }
        else if screamCount > 3 {
            mood = .reliefWarning
            buttonlabel = "Phew. Now don't do it again."
            screamCount = 0
        }
        else if screamCount > 0 {
            mood = .reliefLight
            buttonlabel = "Yay no evil"
            screamCount = 0
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .preferredColorScheme(.dark)
//.previewInterfaceOrientation(.landscapeRight)
    }
}

