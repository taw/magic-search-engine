describe "Naturally big card types" do
  include_context "db"

  it "is:bigtype" do
    assert_search_equal "is:bigtype", "layout:planar or layout:scheme or layout:vanguard"
    # playtest types:
    # * t:rank
    # * t:phenome-nom (That's Enough Slices) - it previously existed but got erratad to t:phenomenon on reprint
    # * t:pLAnE (sAnS mERcY) - no special check needed as it's case insensitive anyway
    assert_search_equal "is:bigtype", "t:plane or t:scheme or t:vanguard or t:phenomenon or t:rank"
    assert_search_equal "not:bigtype", "-(is:bigtype)"
  end
end
