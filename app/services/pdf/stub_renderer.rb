module Pdf
  # Test renderer: a tiny placeholder PDF, and the URLs asked for.
  class StubRenderer
    def self.urls = @urls ||= []

    def render(url)
      self.class.urls << url
      "%PDF-1.4\n% stub for #{url}\n%%EOF"
    end
  end
end
