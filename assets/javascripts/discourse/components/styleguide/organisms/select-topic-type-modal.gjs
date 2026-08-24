import Component from "@glimmer/component";
import { action } from "@ember/object";
import StyleguideComponent from "discourse/plugins/styleguide/discourse/components/styleguide/component" with {
  discourseImport: "optional",
};
import StyleguideExample from "discourse/plugins/styleguide/discourse/components/styleguide-example" with {
  discourseImport: "optional",
};
import SelectTopicTypeModal from "../../select-topic-type-modal";

export default class StyleguideSelectTopicTypeModal extends Component {
  @action
  closeModal() {}

  <template>
    {{#if StyleguideExample}}
      <StyleguideExample @title="<SelectTopicTypeModal>">
        <StyleguideComponent>
          <SelectTopicTypeModal
            @inline={{true}}
            @closeModal={{this.closeModal}}
            @model={{null}}
          />
        </StyleguideComponent>
      </StyleguideExample>
    {{/if}}
  </template>
}
