import Component from "@glimmer/component";
import { action } from "@ember/object";
import { service } from "@ember/service";
import TopicDraftsDropdown from "discourse/components/topic-drafts-dropdown";
import { applyValueTransformer } from "discourse/lib/transformer";
import dConcatClass from "discourse/ui-kit/helpers/d-concat-class";
import SelectTopicTypeModal from "../../components/select-topic-type-modal";

export default class NewTopicTypeButton extends Component {
  static shouldRender(args) {
    return args.canCreateTopic;
  }

  @service modal;
  @service currentUser;
  @service router;
  @service site;
  @service siteSettings;

  get showDrafts() {
    return (this.currentUser?.draft_count ?? 0) > 0;
  }

  get btnTypeClass() {
    return this.siteSettings.modernize_foundation_theme
      ? "btn-primary"
      : "btn-default";
  }

  get icon() {
    const defaultIcon = "far-pen-to-square";

    return applyValueTransformer("create-topic-icon", defaultIcon, {
      site: this.site,
      defaultIcon,
      category: this.router.currentRoute?.attributes?.category,
      currentUser: this.currentUser,
    });
  }

  get transformerContext() {
    return {
      canCreateTopic: this.args.outletArgs.canCreateTopic,
      disabled: this.args.outletArgs.createTopicDisabled,
      category: this.router.currentRoute?.attributes?.category,
      tag: this.router.currentRoute?.attributes?.tag,
    };
  }

  get btnClasses() {
    const additionalClasses = applyValueTransformer(
      "create-topic-button-class",
      [],
      this.transformerContext
    );
    return dConcatClass(this.btnTypeClass, ...additionalClasses);
  }

  get draftMenuClasses() {
    const additionalClasses = applyValueTransformer(
      "create-topic-button-draft-menu-class",
      [],
      this.transformerContext
    );
    return dConcatClass(this.btnTypeClass, ...additionalClasses);
  }

  @action
  openTypeSelector() {
    const { category, tag, additionalTags } = this.args.outletArgs;
    const tags = [tag?.name, ...(additionalTags ?? [])]
      .filter(Boolean)
      .filter((t) => !["none", "all"].includes(t))
      .join(",");

    this.modal.show(SelectTopicTypeModal, {
      model: { category, tags },
    });
  }

  <template>
    <TopicDraftsDropdown
      @action={{this.openTypeSelector}}
      @label="topic.create"
      @icon={{this.icon}}
      @btnId="zlb-topic-type-selection-new"
      @btnClasses={{this.btnClasses}}
      @draftMenuClasses={{this.draftMenuClasses}}
      @showDrafts={{this.showDrafts}}
    />
  </template>
}
