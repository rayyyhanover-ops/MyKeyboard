import UIKit
import SwiftUI
import InputKit

class KeyboardViewController: UIInputViewController {
    
    @IBOutlet var nextTraitCollection: UITraitCollection!
    var inputView: UIInputView!
    var topGuide: UILayoutGuide?
    var bottomGuide: UILayoutGuide?
    let keyboardHeight: CGFloat = 216.0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Create InputKit's InputViewController to handle the view hierarchy
        let inputVC = InputViewController()
        
        // Add the child view controller
        addChild(inputVC)
        
        // Setup constraints
        inputView = inputVC.view!
        inputView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(inputView)
        
        topGuide = UILayoutGuide()
        bottomGuide = UILayoutGuide()
        view.addLayoutGuide(topGuide)
        view.addLayoutGuide(bottomGuide)
        
        NSLayoutConstraint.activate([
            topGuide.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            topGuide.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topGuide.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            bottomGuide.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            bottomGuide.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomGuide.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            inputView.topAnchor.constraint(equalTo: topGuide.bottomAnchor),
            inputView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            inputView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            inputView.bottomAnchor.constraint(equalTo: bottomGuide.topAnchor),
            
            // Set fixed height for the keyboard
            inputView.heightAnchor.constraint(equalToConstant: keyboardHeight)
        ])
        
        inputVC.didMove(toParent: self)
    }
    
    override func textWillChange(_ textInput: UITextInput?) {
        if let textInput = textInput as? UITextInput {
            // Inform the host application of the text change so that it can update the keyboard height accordingly
            textViewDidChange(textInput)
        }
    }
    
    override func textDidChange(_ textInput: UITextInput?) {
        let wasRelative = bottomGuide?.isActive ?? true
        if !wasRelative {
            topGuide?.deactivate()
        }
        
        super.textDidChange(textInput)
        
        if let textInput = textInput as? UITextInput {
            // Inform the host application of the text change so that it can update the keyboard height accordingly
            textViewDidChange(textInput)
        }
    }

    func textViewDidChange(_ textInput: UITextInput?) {
        guard let textInput = textInput else { return }
        
        var newHeight: CGFloat
        
        if #available(iOS 11.0, *) {
            // On iOS 11+, use the safe area inset to calculate the height
            let topInset = textInput.textDocumentProxy.keyboardLayoutProxy.keyboardAppearance == .dark ? 0 : -8
            newHeight = textInput.textDocumentProxy.keyboardLayoutProxy.estimatedKeyboardSize.height + topInset
            
            if (newHeight != keyboardHeight) {
                keyboardHeight = newHeight
                // Update constraints if needed, but usually InputKit handles this
            }
        } else {
            // Fallback for older iOS versions
            newHeight = textInput.textDocumentProxy.keyboardSize.height
        }
        
        // Note: In a real app, you'd animate the height change. 
        // For simplicity in this single-file setup, we rely on InputKit's internal management or static height.
    }
}

// MARK: - InputKit Wrapper (Simplified for Single File)
// Since InputKit is complex to embed without SPM/Pods in a raw repo, 
// here is a pure SwiftUI implementation of the keyboard logic below.

import SwiftUI

struct KeyboardView: View {
    @Environment(\.inputMode) private var inputMode
    
    // State for custom keys if needed
    @State private var showSpecialKeys = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Row: Shift, Symbols, Space, Backspace
            HStack(spacing: 0) {
                Button(action: {
                    // Shift Logic Placeholder
                    print("Shift Tapped")
                }) {
                    Image(systemName: "arrow.up.square.fill")
                        .font(.title2)
                        .frame(width: 50, height: 44)
                        .background(Color.gray.opacity(0.3))
                }
                
                Spacer()
                
                Button(action: {
                    // Space Logic
                    print("Space Tapped")
                }) {
                    Text("space")
                        .font(.title2)
                        .frame(width: 150, height: 44)
                        .background(Color.gray.opacity(0.3))
                }
                
                Spacer()
                
                Button(action: {
                    // Backspace Logic
                    print("Backspace Tapped")
                }) {
                    Image(systemName: "delete.left.fill")
                        .font(.title2)
                        .frame(width: 50, height: 44)
                        .background(Color.gray.opacity(0.3))
                }
            }
            .padding(.horizontal, 2)
            
            // Middle Row (Letters Example)
            HStack(spacing: 0) {
                ForEach(["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"]) { letter in
                    Button(action: {
                        print("\(letter) Tapped")
                    }) {
                        Text(letter)
                            .font(.title2)
                            .frame(width: 30, height: 44)
                            .background(Color.gray.opacity(0.3))
                    }
                }
            }
            .padding(.horizontal, 2)
            
            // Bottom Row (Numbers/Symbols Example)
            HStack(spacing: 0) {
                ForEach(["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]) { num in
                    Button(action: {
                        print("\(num) Tapped")
                    }) {
                        Text(num)
                            .font(.title2)
                            .frame(width: 30, height: 44)
                            .background(Color.gray.opacity(0.3))
                    }
                }
            }
            .padding(.horizontal, 2)
        }
        .background(Color.white)
    }
}

// MARK: - InputKit Helper Class (Required for UIInputViewController)
class InputViewController: UIViewController {
    
    override func loadView() {
        let view = KeyboardView()
            .environmentObject(UIKeyboardInputManager()) // Assuming you have a manager, or remove if not using MVVM deeply
        self.view = UIInputView(inputViewStyle: .default, frame: CGRect.zero)
        
        // Embed SwiftUI View into UIKit View
        let hostingController = UIHostingController(rootView: KeyboardView())
        addChild(hostingController)
        hostingController.view.frame = self.view.bounds
        hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.view.addSubview(hostingController.view)
        hostingController.didMove(toParent: self)
    }
}

// Simple Manager if needed, otherwise remove
class UIKeyboardInputManager: ObservableObject {}
