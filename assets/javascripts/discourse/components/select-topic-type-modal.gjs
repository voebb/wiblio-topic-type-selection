import Component from "@glimmer/component";
import { action } from "@ember/object";
import { service } from "@ember/service";
import moment from "moment";
import DModal from "discourse/ui-kit/d-modal";
import { i18n } from "discourse-i18n";
import PollUiBuilder from "discourse/plugins/poll/discourse/components/modal/poll-ui-builder" with {
  discourseImport: "optional",
};
import { openEventComposer } from "../lib/events-plugin";
import TopicTypeCard from "./topic-type-card";

class SelectTopicTypeModal extends Component {
  @service composer;
  @service currentUser;
  @service modal;
  @service siteSettings;

  get canCreateEvent() {
    return (
      this.siteSettings.discourse_post_event_enabled &&
      this.currentUser?.can_create_discourse_post_event
    );
  }

  get canCreatePoll() {
    return (
      this.siteSettings.poll_enabled &&
      (this.currentUser?.staff || this.currentUser?.can_create_poll)
    );
  }

  @action
  async selectTopic() {
    this.args.closeModal();
    await this.composer.openNewTopic({
      category: this.args.model.category,
      tags: this.args.model.tags,
    });
  }

  @action
  async selectEvent() {
    this.args.closeModal();
    await openEventComposer({
      category: this.args.model.category,
      composer: this.composer,
      currentUser: this.currentUser,
      siteSettings: this.siteSettings,
      tags: this.args.model.tags,
      info: { startStr: moment().format(), allDay: true },
    });
  }

  @action
  async selectPoll() {
    this.args.closeModal();
    await this.composer.openNewTopic({
      category: this.args.model.category,
      tags: this.args.model.tags,
    });

    if (!PollUiBuilder) {
      return;
    }

    const composerModel = this.composer.model;
    const toolbarEvent = {
      addText(text) {
        composerModel.set("reply", (composerModel.reply || "") + text);
      },
      getText() {
        return composerModel.reply || "";
      },
    };

    this.modal.show(PollUiBuilder, { model: { toolbarEvent } });
  }

  <template>
    <DModal
      @inline={{@inline}}
      @closeModal={{@closeModal}}
      @title={{i18n "zlb_topic_type_selection.select_topic_type.title"}}
      class="zlb-topic-type-selection-modal"
    >
      <:body>
        <div class="zlb-topic-type-selection-modal__options">
          <TopicTypeCard
            @emoji="memo"
            @title={{i18n
              "zlb_topic_type_selection.select_topic_type.topic.title"
            }}
            @description={{i18n
              "zlb_topic_type_selection.select_topic_type.topic.description"
            }}
            @onClick={{this.selectTopic}}
          />
          {{#if this.canCreateEvent}}
            <TopicTypeCard
              @emoji="calendar"
              @title={{i18n
                "zlb_topic_type_selection.select_topic_type.event.title"
              }}
              @description={{i18n
                "zlb_topic_type_selection.select_topic_type.event.description"
              }}
              @onClick={{this.selectEvent}}
            />
          {{/if}}
          {{#if this.canCreatePoll}}
            <TopicTypeCard
              @emoji="bar_chart"
              @title={{i18n
                "zlb_topic_type_selection.select_topic_type.poll.title"
              }}
              @description={{i18n
                "zlb_topic_type_selection.select_topic_type.poll.description"
              }}
              @onClick={{this.selectPoll}}
            />
          {{/if}}
        </div>
      </:body>
    </DModal>
  </template>
}

export default SelectTopicTypeModal;
