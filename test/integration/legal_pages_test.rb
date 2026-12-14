require "test_helper"

class LegalPagesTest < ActionDispatch::IntegrationTest
  test "les pages légales sont lisibles sans être connecté" do
    get legal_mentions_path
    assert_response :success

    get privacy_policy_path
    assert_response :success
  end
end
