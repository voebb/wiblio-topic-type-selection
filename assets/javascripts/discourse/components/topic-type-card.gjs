import { on } from "@ember/modifier";
import dEmoji from "discourse/ui-kit/helpers/d-emoji";

export default <template>
  <button
    type="button"
    class="zlb-topic-type-selection-card"
    {{on "click" @onClick}}
  >
    <span class="zlb-topic-type-selection-card__emoji">
      {{dEmoji @emoji alt="" skipTitle=true}}
    </span>
    <span class="zlb-topic-type-selection-card__title">{{@title}}</span>
    <span
      class="zlb-topic-type-selection-card__description"
    >{{@description}}</span>
  </button>
</template>
