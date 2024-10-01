import { Controller } from "@hotwired/stimulus"
import consumer from "../channels/consumer"

export default class extends Controller {
  static targets = ["result", "highlights", "toggleButton"]
  static values = { photoId: Number, initialHighlightData: Object }

  connect() {
    this.channel = consumer.subscriptions.create(
      { channel: "PhotoAnalysisChannel", photo_id: this.photoIdValue },
      {
        received: this.handleUpdate.bind(this)
      }
    )
    
    if (this.hasInitialHighlightDataValue) {
      this.updateHighlights(this.initialHighlightDataValue)
    }
  }

  disconnect() {
    this.channel.unsubscribe()
  }

  handleUpdate(data) {
    this.resultTarget.innerHTML = data.analysis_html
    if (data.highlight_data) {
      this.updateHighlights(JSON.parse(data.highlight_data))
    }
  }

  updateHighlights(highlightData) {
    if (highlightData && highlightData.highlights) {
      this.highlightsTarget.innerHTML = '' // Clear existing highlights

      // Sort highlights by area (largest first)
      const sortedHighlights = highlightData.highlights.sort((a, b) => {
        const areaA = a.width * a.height
        const areaB = b.width * b.height
        return areaB - areaA
      })

      sortedHighlights.forEach((highlight, index) => {
        const highlightElement = document.createElement('div')
        highlightElement.classList.add('highlight')
        highlightElement.style.position = 'absolute'
        highlightElement.style.border = '2px solid yellow'
        highlightElement.style.backgroundColor = 'rgba(255, 255, 0, 0.3)'
        highlightElement.style.left = `${highlight.x * 100}%`
        highlightElement.style.top = `${highlight.y * 100}%`
        highlightElement.style.width = `${highlight.width * 100}%`
        highlightElement.style.height = `${highlight.height * 100}%`
        highlightElement.style.zIndex = sortedHighlights.length - index

        const tooltip = document.createElement('div')
        tooltip.classList.add('tooltip')
        tooltip.textContent = highlight.tip
        tooltip.style.position = 'absolute'
        tooltip.style.backgroundColor = 'white'
        tooltip.style.padding = '5px'
        tooltip.style.borderRadius = '3px'
        tooltip.style.boxShadow = '0 2px 4px rgba(0,0,0,0.2)'
        tooltip.style.display = 'none'
        tooltip.style.zIndex = sortedHighlights.length + 1

        highlightElement.appendChild(tooltip)
        this.highlightsTarget.appendChild(highlightElement)

        highlightElement.addEventListener('mouseenter', () => {
          tooltip.style.display = 'block'
        })

        highlightElement.addEventListener('mouseleave', () => {
          tooltip.style.display = 'none'
        })
      })
    }
  }

  toggleHighlights() {
    this.highlightsTarget.classList.toggle('hidden')
    this.toggleButtonTarget.textContent = this.highlightsTarget.classList.contains('hidden') ? 'Show Highlights' : 'Hide Highlights'
  }
}
