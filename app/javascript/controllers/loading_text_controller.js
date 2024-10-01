import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["text"]

  connect() {
    this.loadingTexts = [
      "Analyzing pixels with AI magic...",
      "Decoding the secrets of your photo...",
      "Consulting with digital art critics...",
      "Calculating the perfect filter...",
      "Searching for hidden Easter eggs...",
      "Measuring the photogenic quotient...",
      "Comparing to famous masterpieces...",
      "Checking if it's hanging straight...",
      "Detecting any photobombing squirrels...",
      "Ensuring no one blinked..."
    ]
    this.updateLoadingText()
    this.interval = setInterval(() => this.updateLoadingText(), 3000)
  }

  disconnect() {
    if (this.interval) {
      clearInterval(this.interval)
    }
  }

  updateLoadingText() {
    const newText = this.getRandomText()
    this.textTarget.textContent = newText
    
    // Restart the animation
    this.textTarget.style.animation = 'none'
    this.textTarget.offsetHeight // Trigger reflow
    this.textTarget.style.animation = null
  }

  getRandomText() {
    return this.loadingTexts[Math.floor(Math.random() * this.loadingTexts.length)]
  }
}
