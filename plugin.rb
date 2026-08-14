# frozen_string_literal: true

# name: zlb-topic-type-selection
# about: TODO
# meta_topic_id: TODO
# version: 0.0.1
# authors: Discourse
# url: TODO
# required_version: 2.7.0

enabled_site_setting :zlb_topic_type_selection_enabled

module ::ZlbTopicTypeSelection
  PLUGIN_NAME = "zlb-topic-type-selection"
end

require_relative "lib/zlb_topic_type_selection/engine"

after_initialize do
  # Code which should run after Rails has finished booting
end
