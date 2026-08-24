import { withPluginApi } from "discourse/lib/plugin-api";
import topicTypeCard from "../components/styleguide/molecules/topic-type-card";
import selectTopicTypeModal from "../components/styleguide/organisms/select-topic-type-modal";

export default {
  name: "zlb-topic-type-selection-styleguide",
  initialize() {
    withPluginApi((api) => {
      api.addStyleguideSection?.({
        component: topicTypeCard,
        id: "zlb-topic-type-selection-topic-type-card",
        category: "molecules",
      });
      api.addStyleguideSection?.({
        component: selectTopicTypeModal,
        id: "zlb-topic-type-selection-select-topic-type-modal",
        category: "organisms",
      });
    });
  },
};
