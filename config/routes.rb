# frozen_string_literal: true

ZlbTopicTypeSelection::Engine.routes.draw do
  # get "/examples" => "examples#index"
end

Discourse::Application.routes.draw do
  mount ::ZlbTopicTypeSelection::Engine, at: "zlb-topic-type-selection"
end
