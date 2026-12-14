import { concat } from "@ember/helper";
import DButton from "discourse/ui-kit/d-button";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";

export default <template>
  <DButton
    @action={{@onClick}}
    class="w-topic-type-selection-card"
    data-topic-type={{@type}}
  >
    {{dIcon @icon}}
    <span class="w-topic-type-selection-card__title">
      {{i18n
        (concat "wiblio_topic_type_selection.select_topic_type." @type ".title")
      }}
      {{#if @extension}}
        <span
          class="w-topic-type-selection-card__extension"
        >{{@extension}}</span>
      {{/if}}
    </span>
    <span class="w-topic-type-selection-card__description">
      {{i18n
        (concat
          "wiblio_topic_type_selection.select_topic_type." @type ".description"
        )
      }}
    </span>
  </DButton>
</template>
