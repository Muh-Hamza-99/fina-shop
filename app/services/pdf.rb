# Renders a page of the app to PDF. The renderer is set per environment (config.x.pdf_renderer):
# headless Chrome normally, a stub in tests.
module Pdf
  def self.render(url)
    Rails.configuration.x.pdf_renderer.constantize.new.render(url)
  end
end
