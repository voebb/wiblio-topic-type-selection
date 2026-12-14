import { apiInitializer } from "discourse/lib/api";
import SelectTopicTypeModal from "../components/select-topic-type-modal";

export default apiInitializer((api) => {
  const settings = api.container.lookup("service:site-settings");
  const modal = api.container.lookup("service:modal");
  const router = api.container.lookup("service:router");

  api.registerBehaviorTransformer(
    "create-topic-button-click",
    ({ context, next }) => {
      if (
        !settings.wiblio_topic_type_selection_enabled ||
        !api.getCurrentUser()
      ) {
        return next();
      }

      let { category, tag } = context;
      if (
        category &&
        !category.canCreateTopic &&
        settings.default_subcategory_on_read_only_category
      ) {
        category = category.subcategoryWithCreateTopicPermission ?? category;
      }
      const additionalTags = tag
        ? router.currentRoute?.attributes?.additionalTags
        : [];
      const tags = [tag?.name, ...(additionalTags ?? [])]
        .filter((name) => name && name !== "none" && name !== "all")
        .join(",");

      return modal.show(SelectTopicTypeModal, {
        model: { category, tags, openTopic: next },
      });
    }
  );
});
