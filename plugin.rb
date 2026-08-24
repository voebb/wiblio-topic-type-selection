# frozen_string_literal: true

# name: zlb-topic-type-selection
# about: Opens a type selector modal when creating a new topic
# meta_topic_id: TODO
# version: 0.0.1
# authors: bitcrowd
# url: https://github.com/bitcrowd/zlb-topic-type-selection
# required_version: 2026.7.0

enabled_site_setting :zlb_topic_type_selection_enabled

register_asset "stylesheets/common/index.scss"

module ::ZlbTopicTypeSelection
  PLUGIN_NAME = "zlb-topic-type-selection"
end

require_relative "lib/zlb_topic_type_selection/engine"

after_initialize do
  # Code which should run after Rails has finished booting
end
