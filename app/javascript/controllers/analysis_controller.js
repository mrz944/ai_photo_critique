import { Controller } from "@hotwired/stimulus"
import consumer from "channels/consumer"
import ExifReader from "exifreader"

export default class extends Controller {
  static targets = ["result", "highlights", "toggleButton", "photoInput", "photoPreview", "photoPlaceholder", "exifData", "analyzeButton"]

  connect() {
    this.photoPlaceholderTarget.addEventListener("click", () => this.photoInputTarget.click())
    this.photoPlaceholderTarget.addEventListener("dragover", this.handleDragOver.bind(this))
    this.photoPlaceholderTarget.addEventListener("drop", this.handleDrop.bind(this))
  }

  handleFileUpload(event) {
    const file = event.target.files[0]
    if (file) {
      this.previewFile(file)
    }
  }

  handleDragOver(event) {
    event.preventDefault()
    event.stopPropagation()
  }

  handleDrop(event) {
    event.preventDefault()
    event.stopPropagation()
    const file = event.dataTransfer.files[0]
    if (file) {
      this.previewFile(file)
    }
  }

  previewFile(file) {
    const reader = new FileReader()
    reader.onload = (e) => {
      this.photoPreviewTarget.src = e.target.result
      this.photoPreviewTarget.classList.remove("hidden")
      this.photoPlaceholderTarget.classList.add("hidden")
      this.analyzeButtonTarget.classList.remove("hidden")
      this.extractExifData(file)
    }
    reader.readAsDataURL(file)
  }

  async extractExifData(file) {
    try {
      const exifData = await ExifReader.load(file)
      this.displayExifData(exifData)
    } catch (error) {
      console.error('Error extracting EXIF data:', error)
      this.displayExifData({ error: 'Failed to extract EXIF data' })
    }
  }

  displayExifData(exifData) {
    const relevantExifData = {
      'Camera Make': exifData.Make?.description,
      'Camera Model': exifData.Model?.description,
      'Lens Make': exifData.LensMake?.description,
      'Lens Model': exifData.LensModel?.description,
      'Exposure Time': this.formatExposureTime(exifData.ExposureTime?.description),
      'Exposure Bias': this.formatExposureBias(exifData.ExposureBiasValue?.description),
      'F Number': exifData.FNumber?.description,
      'ISO': exifData.ISOSpeedRatings?.description,
      'Focal Length': exifData.FocalLength?.description,
      'Focal Length In 35mm Film': `${exifData.FocalLengthIn35mmFilm?.description} mm`,
      'Date Time': exifData.DateTimeOriginal?.description
    }

    let formattedExif = ""
    for (const [key, value] of Object.entries(relevantExifData)) {
      if (value !== undefined) {
        formattedExif += `${key}: ${value}\n`
      }
    }

    this.exifDataTarget.querySelector("#exif-content").textContent = formattedExif
    this.exifDataTarget.classList.remove("hidden")
  }

  formatExposureBias(exposureBias) {
    if (!exposureBias) return exposureBias
    const value = parseFloat(exposureBias)
    if (value === 0) return "0 EV"

    const sign = value > 0 ? "+" : "-"
    const absValue = Math.abs(value)

    if (absValue === 1) {
      return `${sign}1 EV`
    } else if (Math.round(absValue * 3) === 1) {
      return `${sign}1/3 EV`
    } else if (Math.round(absValue * 3) === 2) {
      return `${sign}2/3 EV`
    } else {
      return `${sign}${absValue} EV`
    }
  }

  formatExposureTime(exposureTime) {
    if (!exposureTime) return exposureTime
    if (typeof exposureTime === 'string' && exposureTime.includes('/')) {
      return `${exposureTime} s`
    } else {
      return `${this.formatFraction(exposureTime)} s`
    }
  }

  formatFraction(fraction) {
    if (typeof fraction === 'string' && fraction.includes('/')) {
      const [numerator, denominator] = fraction.split('/').map(parseFloat)
      return (numerator / denominator).toFixed(3).replace(/\.?0+$/, '')
    }
    return fraction
  }

  analyzePhoto() {
    this.resultTarget.classList.remove("hidden")
    this.resultTarget.innerHTML = this.loadingHTML()

    const formData = new FormData()
    formData.append('photo[image]', this.photoInputTarget.files[0])

    fetch('/photos', {
      method: 'POST',
      body: formData,
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
      }
    })
    .then(response => response.json())
    .then(data => {
      if (data.id) {
        this.subscribeToAnalysis(data.id)
      } else {
        this.resultTarget.innerHTML = '<p>Error uploading photo. Please try again.</p>'
      }
    })
    .catch(error => {
      console.error('Error:', error)
      this.resultTarget.innerHTML = '<p>Error uploading photo. Please try again.</p>'
    })
  }

  subscribeToAnalysis(photoId) {
    this.channel = consumer.subscriptions.create(
      { channel: "PhotoAnalysisChannel", photo_id: photoId },
      {
        received: this.handleUpdate.bind(this)
      }
    )
  }

  handleUpdate(data) {
    this.resultTarget.innerHTML = data.analysis_html
    if (data.highlight_data) {
      this.updateHighlights(JSON.parse(data.highlight_data))
      this.toggleButtonTarget.classList.remove("hidden")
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

  loadingHTML() {
    return `
      <div id="analysis-loader" class="flex flex-col items-center" data-controller="loading-text">
        <div class="loader mb-4"></div>
        <div class="h-16 overflow-hidden">
          <p data-loading-text-target="text" class="text-gray-500">Analyzing pixels with AI magic...</p>
        </div>
      </div>
    `
  }
}
