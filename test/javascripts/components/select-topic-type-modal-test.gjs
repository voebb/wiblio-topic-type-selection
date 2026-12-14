import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import SelectTopicTypeModal from "discourse/plugins/wiblio-topic-type-selection/discourse/components/select-topic-type-modal";

const noop = () => {};
const model = {};

module(
  "Wiblio New Topic Type Selection | Component | SelectTopicTypeModal",
  function (hooks) {
    setupRenderingTest(hooks);

    hooks.beforeEach(function () {
      this.siteSettings.nextcloud_office_enabled = false;
      this.siteSettings.poll_enabled = false;
      this.siteSettings.discourse_post_event_enabled = false;
    });

    test("all three formats appear together when Office is ready", async function (assert) {
      this.siteSettings.nextcloud_office_enabled = true;
      this.siteSettings.nextcloud_office_category_moderators_only = false;
      this.site.set("nextcloud_office_ready", true);
      await render(
        <template>
          <SelectTopicTypeModal
            @inline={{true}}
            @model={{model}}
            @closeModal={{noop}}
          />
        </template>
      );
      assert.dom(".w-topic-type-selection-card").exists({ count: 4 });
      for (const type of ["docx", "xlsx", "pptx"]) {
        assert.dom(`[data-topic-type="${type}"]`).includesText(type);
      }
    });

    for (const [enabled, ready, restricted] of [
      [false, true, false],
      [true, false, false],
      [true, true, true],
    ]) {
      test(`hide unavailable formats (enabled=${enabled}, ready=${ready}, restricted=${restricted})`, async function (assert) {
        this.siteSettings.nextcloud_office_enabled = enabled;
        this.siteSettings.nextcloud_office_category_moderators_only =
          restricted;
        this.site.set("nextcloud_office_ready", ready);
        await render(
          <template>
            <SelectTopicTypeModal
              @inline={{true}}
              @model={{model}}
              @closeModal={{noop}}
            />
          </template>
        );
        assert.dom(".w-topic-type-selection-card").exists({ count: 1 });
      });
    }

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

      assert.dom(".w-topic-type-selection-card").exists({ count: 1 });
      assert
        .dom(".w-topic-type-selection-modal__options")
        .includesText("No template");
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

      assert.dom(".w-topic-type-selection-card").exists({ count: 2 });
      assert
        .dom(".w-topic-type-selection-modal__options")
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

      assert.dom(".w-topic-type-selection-card").exists({ count: 1 });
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

      assert.dom(".w-topic-type-selection-card").exists({ count: 1 });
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

      assert.dom(".w-topic-type-selection-card").exists({ count: 2 });
      assert.dom(".w-topic-type-selection-modal__options").includesText("Poll");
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

      assert.dom(".w-topic-type-selection-card").exists({ count: 2 });
      assert.dom(".w-topic-type-selection-modal__options").includesText("Poll");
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

      assert.dom(".w-topic-type-selection-card").exists({ count: 1 });
    });
  }
);
