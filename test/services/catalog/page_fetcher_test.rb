require "test_helper"

class Catalog::PageFetcherTest < ActiveSupport::TestCase
  test "refuses internal addresses and non-http links" do
    [ "http://127.0.0.1/admin", "http://10.0.0.5", "http://169.254.169.254/latest/meta-data", "file:///etc/passwd" ].each do |url|
      assert_raises(Catalog::PageFetcher::Error, url) { Catalog::PageFetcher.call(url) }
    end
  end
end
