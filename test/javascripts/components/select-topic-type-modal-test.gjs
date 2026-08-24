import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import SelectTopicTypeModal from "discourse/plugins/zlb-topic-type-selection/discourse/components/select-topic-type-modal";

const noop = () => {};
const model = {};

module(
  "ZLB New Topic Type Selection | Component | SelectTopicTypeModal",
  function (hooks) {
    setupRenderingTest(hooks);

    test("always shows the topic card", async function (assert) {
      await render(
        <template>
          <SelectTopicTypeModal
            @inline={{true}}
            @model={{model}}
            @closeModal={{noop}}
          />
        </template>
      );

      assert.dom(".zlb-topic-type-selection-card").exists({ count: 1 });
      assert
        .dom(".zlb-topic-type-selection-modal__options")
        .includesText("Topic");
    });

    test("shows event card when discourse post event is enabled and user has permission", async function (assert) {
      this.siteSettings.discourse_post_event_enabled = true;
      this.currentUser.set("can_create_discourse_post_event", true);

      await render(
        <template>
          <SelectTopicTypeModal
            @inline={{true}}
            @model={{model}}
            @closeModal={{noop}}
          />
        </template>
      );

      assert.dom(".zlb-topic-type-selection-card").exists({ count: 2 });
      assert
        .dom(".zlb-topic-type-selection-modal__options")
        .includesText("Event");
    });

    test("does not show event card when discourse post event is disabled", async function (assert) {
      this.siteSettings.discourse_post_event_enabled = false;
      this.currentUser.set("can_create_discourse_post_event", true);

      await render(
        <template>
          <SelectTopicTypeModal
            @inline={{true}}
            @model={{model}}
            @closeModal={{noop}}
          />
        </template>
      );

      assert.dom(".zlb-topic-type-selection-card").exists({ count: 1 });
    });

    test("does not show event card when user lacks permission", async function (assert) {
      this.siteSettings.discourse_post_event_enabled = true;
      this.currentUser.set("can_create_discourse_post_event", false);

      await render(
        <template>
          <SelectTopicTypeModal
            @inline={{true}}
            @model={{model}}
            @closeModal={{noop}}
          />
        </template>
      );

      assert.dom(".zlb-topic-type-selection-card").exists({ count: 1 });
    });

    test("shows poll card when poll is enabled and user is staff", async function (assert) {
      this.siteSettings.poll_enabled = true;
      this.currentUser.set("moderator", true);

      await render(
        <template>
          <SelectTopicTypeModal
            @inline={{true}}
            @model={{model}}
            @closeModal={{noop}}
          />
        </template>
      );

      assert.dom(".zlb-topic-type-selection-card").exists({ count: 2 });
      assert
        .dom(".zlb-topic-type-selection-modal__options")
        .includesText("Poll");
    });

    test("shows poll card when poll is enabled and user has can_create_poll", async function (assert) {
      this.siteSettings.poll_enabled = true;
      this.currentUser.set("can_create_poll", true);

      await render(
        <template>
          <SelectTopicTypeModal
            @inline={{true}}
            @model={{model}}
            @closeModal={{noop}}
          />
        </template>
      );

      assert.dom(".zlb-topic-type-selection-card").exists({ count: 2 });
      assert
        .dom(".zlb-topic-type-selection-modal__options")
        .includesText("Poll");
    });

    test("does not show poll card when poll is disabled", async function (assert) {
      this.siteSettings.poll_enabled = false;
      this.currentUser.set("can_create_poll", true);

      await render(
        <template>
          <SelectTopicTypeModal
            @inline={{true}}
            @model={{model}}
            @closeModal={{noop}}
          />
        </template>
      );

      assert.dom(".zlb-topic-type-selection-card").exists({ count: 1 });
    });
  }
);
