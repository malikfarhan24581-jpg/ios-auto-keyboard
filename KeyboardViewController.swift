import UIKit
import Foundation

class KeyboardViewController: UIInputViewController {
    
    @IBOutlet var nextKeyboardButton: UIButton!
    
    // Custom Menu Button
    private var menuButton: UIButton!
    
    // Settings
    var isAutoAlphaEnabled = false
    var isAutoNumberEnabled = false
    var charLimit: Int = 1
    
    private var currentInputBuffer: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Setup Next Button (Required)
        self.nextKeyboardButton.addTarget(self, action: #selector(actionNextKeyboard), for: .touchUpInside)
        
        // Create the 3-Dot Menu Button
        createMenuButton()
        
        // Load Settings
        loadSettings()
    }
    
    private func createMenuButton() {
        menuButton = UIButton(type: .system)
        menuButton.setTitle("⋮", for: .normal)
        menuButton.titleLabel?.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        menuButton.backgroundColor = UIColor(white: 0.9, alpha: 1.0)
        menuButton.layer.cornerRadius = 20
        menuButton.frame = CGRect(x: self.view.bounds.width - 50, y: 10, width: 40, height: 40)
        
        menuButton.addTarget(self, action: #selector(menuButtonTapped), for: .touchUpInside)
        self.view.addSubview(menuButton)
    }
    
    @objc private func menuButtonTapped() {
        let alert = UIAlertController(title: "Settings", message: "Configure Auto Modes", preferredStyle: .alert)
        
        // Option 1: Auto Alpha
        alert.addAction(UIAlertAction(title: "Auto Alpha (ON/OFF)", style: .default, handler: { _ in
            self.isAutoAlphaEnabled.toggle()
            if self.isAutoAlphaEnabled { self.isAutoNumberEnabled = false }
            self.saveSettings()
            self.updateButtonAppearance()
        }))
        
        // Option 2: Auto Number
        alert.addAction(UIAlertAction(title: "Auto Number (ON/OFF)", style: .default, handler: { _ in
            self.isAutoNumberEnabled.toggle()
            if self.isAutoNumberEnabled { self.isAutoAlphaEnabled = false }
            self.saveSettings()
            self.updateButtonAppearance()
        }))
        
        // Option 3: Limit
        alert.addAction(UIAlertAction(title: "Set Char Limit", style: .default, handler: { _ in
            let limitAlert = UIAlertController(title: "Limit", message: "Enter number (e.g., 1 for instant)", preferredStyle: .alert)
            limitAlert.addTextField { (tf) in
                tf.keyboardType = .numberPad
                tf.text = String(self.charLimit)
            }
            limitAlert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
                if let text = limitAlert.textFields?.first?.text, let val = Int(text), val > 0 {
                    self.charLimit = val
                    self.saveSettings()
                }
            }))
            self.present(limitAlert, animated: true)
        }))
        
        self.present(alert, animated: true)
    }
    
    private func updateButtonAppearance() {
        if isAutoAlphaEnabled {
            menuButton.setTitle("A→", for: .normal)
            menuButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.8)
        } else if isAutoNumberEnabled {
            menuButton.setTitle("#→", for: .normal)
            menuButton.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.8)
        } else {
            menuButton.setTitle("⋮", for: .normal)
            menuButton.backgroundColor = UIColor(white: 0.9, alpha: 1.0)
        }
    }
    
    override func insertText(_ text: String) {
        let isActiveMode = isAutoAlphaEnabled || isAutoNumberEnabled
        
        if isActiveMode {
            currentInputBuffer.append(text)
            
            if currentInputBuffer.count >= charLimit {
                self.textDocumentProxy.insertText(currentInputBuffer)
                currentInputBuffer = ""
                
                // Add space after sending in Alpha mode for better UX
                if isAutoAlphaEnabled {
                    self.textDocumentProxy.insertText(" ")
                }
            } else if charLimit == 1 {
                // If limit is 1, send immediately
                self.textDocumentProxy.insertText(text)
                currentInputBuffer = ""
            }
        } else {
            self.textDocumentProxy.insertText(text)
        }
    }
    
    override func deleteBackward() {
        if !currentInputBuffer.isEmpty {
            currentInputBuffer.removeLast()
        } else {
            self.textDocumentProxy.deleteBackward()
        }
    }
    
    private func saveSettings() {
        let defaults = UserDefaults(suiteName: "group.com.github.user.autokeyboard")!
        defaults.set(isAutoAlphaEnabled, forKey: "autoAlpha")
        defaults.set(isAutoNumberEnabled, forKey: "autoNumber")
        defaults.set(charLimit, forKey: "charLimit")
    }
    
    private func loadSettings() {
        let defaults = UserDefaults(suiteName: "group.com.github.user.autokeyboard")!
        isAutoAlphaEnabled = defaults.bool(forKey: "autoAlpha")
        isAutoNumberEnabled = defaults.bool(forKey: "autoNumber")
        charLimit = defaults.integer(forKey: "charLimit")
        if charLimit == 0 { charLimit = 1 }
    }
    
    @objc private func actionNextKeyboard() {
        self.textDocumentProxy.advanceToNextInputMode()
    }
}
