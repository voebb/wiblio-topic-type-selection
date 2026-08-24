# frozen_string_literal: true

RSpec.describe "Create topic" do
  fab!(:category)
  fab!(:active_user)

  let(:composer) { PageObjects::Components::Composer.new }

  before do
    enable_current_plugin
    sign_in(active_user)
    visit "/"
  end

  it "creates a new topic via the topic type selection modal" do
    find("#zlb-topic-type-selection-new", visible: true).click
    find(".zlb-topic-type-selection-card", text: "Topic", visible: true).click
    composer.fill_title("This is a new topic")
    composer.fill_content("This is a long enough sentence.")
    expect(page).to have_css(".d-editor-preview p", visible: true)
    within(".save-or-cancel") { click_button("Create Topic") }
    expect(page).to have_content("This is a new topic")
    expect(page).to have_content("This is a long enough sentence.")
  end
end
