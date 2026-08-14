# frozen_string_literal: true

ZlbTopicTypeSelection::Engine.routes.draw do
  get "/examples" => "examples#index"
  # define routes here
end

Discourse::Application.routes.draw { mount ::ZlbTopicTypeSelection::Engine, at: "zlb-topic-type-selection" }
