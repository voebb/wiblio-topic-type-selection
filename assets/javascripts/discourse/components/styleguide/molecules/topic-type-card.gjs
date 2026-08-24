import StyleguideComponent from "discourse/plugins/styleguide/discourse/components/styleguide/component" with {
  discourseImport: "optional",
};
import StyleguideExample from "discourse/plugins/styleguide/discourse/components/styleguide-example" with {
  discourseImport: "optional",
};
import TopicTypeCard from "../../topic-type-card";

export default <template>
  {{#if StyleguideExample}}
    <StyleguideExample @title="<TopicTypeCard>">
      <StyleguideComponent>
        <TopicTypeCard
          @emoji="memo"
          @title="Topic"
          @description="Share some news or start a discussion"
          @onClick={{null}}
        />
      </StyleguideComponent>
    </StyleguideExample>
  {{/if}}
</template>
