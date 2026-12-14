# frozen_string_literal: true

# name: wiblio-topic-type-selection
# about: Choose a topic template or start a Nextcloud Office document in the composer.
# version: 1.0.0
# authors: Wiblio, bitcrowd (original authors)
# required_version: 2026.11.0

enabled_site_setting :wiblio_topic_type_selection_enabled

register_asset "stylesheets/common/index.scss"

%w[far-pen-to-square far-calendar-days list-ol far-file table laptop].each do |icon|
  register_svg_icon icon
end
