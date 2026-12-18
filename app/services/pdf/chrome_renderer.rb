module Pdf
  # Prints a page with headless Chrome (Ferrum), so PDFs look exactly like the printable page,
  # Arabic shaping included. Returns nil (logged) when Chrome isn't available or the page fails.
  class ChromeRenderer
    def render(url)
      browser = Ferrum::Browser.new(timeout: 20, browser_options: { "no-sandbox" => nil })
      browser.go_to(url)
      Base64.decode64(browser.pdf(format: :A4, print_background: true, encoding: :base64))
    rescue Ferrum::Error, Ferrum::BinaryNotFoundError, Errno::ENOENT => error
      Rails.logger.error("PDF render failed for #{url}: #{error.message}")
      nil
    ensure
      browser&.quit
    end
  end
end
