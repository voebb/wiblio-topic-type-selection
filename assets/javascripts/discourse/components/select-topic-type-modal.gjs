import Component from "@glimmer/component";
import { fn } from "@ember/helper";
import { action } from "@ember/object";
import { service } from "@ember/service";
import moment from "moment";
import DModal from "discourse/ui-kit/d-modal";
import { i18n } from "discourse-i18n";
import PollUiBuilder from "discourse/plugins/poll/discourse/components/modal/poll-ui-builder" with {
  discourseImport: "optional",
};
import openEventComposer from "discourse/plugins/discourse-events/discourse/lib/open-event-composer" with {
  discourseImport: "optional",
};
import TopicTypeCard from "./topic-type-card";

const OFFICE_OPTIONS = [
  { key: "docx", icon: "far-file" },
  { key: "xlsx", icon: "table" },
  { key: "pptx", icon: "laptop" },
].map((option) => ({ ...option, extension: option.key }));

export default class SelectTopicTypeModal extends Component {
  @service composer;
  @service currentUser;
  @service dialog;
  @service modal;
  @service site;
  @service siteSettings;

  get canCreateOffice() {
    // The moderators-only API requires an existing topic or post.
    return Boolean(
      this.currentUser &&
      this.siteSettings.nextcloud_office_enabled &&
      this.site.nextcloud_office_ready &&
      !this.siteSettings.nextcloud_office_category_moderators_only &&
      !(
        this.site.shared_drafts_category_id &&
        this.site.shared_drafts_category_id === this.args.model?.category?.id
      )
    );
  }

  get options() {
    const options = [{ key: "topic", icon: "far-pen-to-square" }];
    if (
      openEventComposer &&
      this.siteSettings.discourse_post_event_enabled &&
      this.currentUser?.can_create_discourse_post_event
    ) {
      options.push({ key: "event", icon: "far-calendar-days" });
    }
    if (
      PollUiBuilder &&
      this.siteSettings.poll_enabled &&
      (this.currentUser?.staff || this.currentUser?.can_create_poll)
    ) {
      options.push({ key: "poll", icon: "list-ol" });
    }
    if (this.canCreateOffice) {
      options.push(...OFFICE_OPTIONS);
    }
    return options;
  }

  @action
  async select(type) {
    const { category, tags, openTopic } = this.args.model ?? {};
    this.args.closeModal();

    if (type === "topic") {
      return openTopic
        ? openTopic()
        : this.composer.openNewTopic({ category, tags });
    }
    if (type === "event") {
      return openEventComposer({
        category,
        composer: {
          openNewTopic: (options) =>
            this.composer.openNewTopic({ ...options, tags }),
        },
        currentUser: this.currentUser,
        siteSettings: this.siteSettings,
        info: { startStr: moment().format(), allDay: true },
      });
    }

    const previous = this.composer.model;
    await this.composer.openNewTopic({ category, tags });
    const model = this.composer.model;
    // A user can cancel the switch away from a dirty composer.
    if (
      !model?.viewOpenOrFullscreen ||
      (!model.creatingTopic && !model.creatingSharedDraft) ||
      (previous === model && model.replyDirty)
    ) {
      return;
    }
    if (type === "poll") {
      const toolbarEvent = {
        addText: (text) => {
          if (this.composer.model === model) {
            model.set("reply", (model.reply || "") + text);
          }
        },
        getText: () => model.reply || "",
      };
      return this.modal.show(PollUiBuilder, { model: { toolbarEvent } });
    }

    // Use Office's own dialog so password, retry and draft handling stay identical.
    const option = this.composer.popupMenuOptions?.find(
      (item) => item.name === `nextcloud-office-${type}`
    );
    if (!this.canCreateOffice || !option?.condition || !model.creatingTopic) {
      return this.dialog.alert(
        i18n("wiblio_topic_type_selection.office_unavailable")
      );
    }
    return this.composer.onPopupMenuAction(option);
  }

  <template>
    <DModal
      @inline={{@inline}}
      @closeModal={{@closeModal}}
      @title={{i18n "wiblio_topic_type_selection.select_topic_type.title"}}
      class="w-topic-type-selection-modal"
    >
      <:body>
        <div class="w-topic-type-selection-modal__options">
          {{#each this.options key="key" as |option|}}
            <TopicTypeCard
              @type={{option.key}}
              @extension={{option.extension}}
              @icon={{option.icon}}
              @onClick={{fn this.select option.key}}
            />
          {{/each}}
        </div>
      </:body>
    </DModal>
  </template>
}
