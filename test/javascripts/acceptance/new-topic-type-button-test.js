import { click, fillIn, visit, waitFor } from "@ember/test-helpers";
import { test } from "qunit";
import sinon from "sinon";
import {
  acceptance,
  updateCurrentUser,
} from "discourse/tests/helpers/qunit-helpers";

acceptance(
  "Wiblio New Topic Type Selection | NewTopicTypeButton",
  function (needs) {
    needs.user();
    needs.settings({ wiblio_topic_type_selection_enabled: true });

    test("disabling the selector leaves the original composer in place", async function (assert) {
      this.siteSettings.wiblio_topic_type_selection_enabled = false;
      await visit("/");
      await click("#create-topic");
      assert.dom(".w-topic-type-selection-modal").doesNotExist();
      assert.dom("#reply-control.open").exists();
    });

    const formats = ["docx", "xlsx", "pptx"];

    for (const format of formats) {
      test(`the ${format} shortcut uses the matching Office action in the selected category`, async function (assert) {
        this.siteSettings.nextcloud_office_enabled = true;
        this.siteSettings.nextcloud_office_category_moderators_only = false;
        this.owner.lookup("service:site").set("nextcloud_office_ready", true);
        const composer = this.owner.lookup("service:composer");
        sinon.stub(composer, "popupMenuOptions").get(() =>
          formats.map((type) => ({
            name: `nextcloud-office-${type}`,
            condition: true,
            action: () => assert.step(type),
          }))
        );
        await visit("/c/bug/1");
        await click("#create-topic");
        await click(`[data-topic-type="${format}"]`);
        assert.strictEqual(composer.model.categoryId, 1);
        assert.verifySteps([format]);
      });
    }

    test("a shared draft does not offer Office creation", async function (assert) {
      this.siteSettings.nextcloud_office_enabled = true;
      this.siteSettings.nextcloud_office_category_moderators_only = false;
      this.owner.lookup("service:site").setProperties({
        nextcloud_office_ready: true,
        shared_drafts_category_id: 1,
      });
      await visit("/c/bug/1");
      await click("#create-topic");
      assert.dom('[data-topic-type="topic"]').exists();
      assert.dom(".w-topic-type-selection-card__extension").doesNotExist();
    });

    test("renders the new topic type button and opens the topic type selection modal", async function (assert) {
      await visit("/");

      assert.dom("#create-topic").exists({ count: 1 });
      assert.dom("button.topic-drafts-menu-trigger").doesNotExist();

      await click("#create-topic");

      assert.dom(".w-topic-type-selection-modal").exists();
    });

    test("renders the draft button when user has drafts", async function (assert) {
      updateCurrentUser({ draft_count: 1 });

      await visit("/");

      assert.dom("#create-topic").exists({ count: 1 });
      assert.dom("button.topic-drafts-menu-trigger").exists();

      await click("button.topic-drafts-menu-trigger");
      await waitFor(".topic-drafts-menu-content");

      assert
        .dom(".topic-drafts-menu-content .topic-drafts-item:first-child button")
        .hasText("This here is a new topic, friend");
    });
  }
);

acceptance("NewTopicTypeButton: anonymous user", function () {
  test("does not render when user cannot create topics", async function (assert) {
    await visit("/");

    assert.dom("#create-topic").doesNotExist();
  });
});

acceptance("NewTopicTypeButton: card actions", function (needs) {
  needs.user();
  needs.settings({ wiblio_topic_type_selection_enabled: true });

  test("clicking Topic card opens the composer", async function (assert) {
    await visit("/");
    await click("#create-topic");

    await click(".w-topic-type-selection-card");

    assert.dom(".w-topic-type-selection-modal").doesNotExist();
    await waitFor(".composer-action-create-topic");
    assert.dom(".composer-action-create-topic").exists();
  });

  test("clicking Poll card opens the composer", async function (assert) {
    this.siteSettings.poll_enabled = true;
    updateCurrentUser({ moderator: true });

    await visit("/");
    await click("#create-topic");

    const pollCard = '[data-topic-type="poll"]';
    await click(pollCard);

    assert.dom(".w-topic-type-selection-modal").doesNotExist();
    await waitFor(".composer-action-create-topic");
    assert.dom(".composer-action-create-topic").exists();
    await waitFor(".poll-ui-builder");
    assert.dom(".poll-ui-builder").exists();

    await fillIn(".poll-option-value input", "Option 1");
    await click(".insert-poll");
    assert.dom(".poll-ui-builder").doesNotExist();
    assert
      .dom(".d-editor-input")
      .hasValue(/\[poll/, "poll markup is inserted into the composer");
  });

  test("clicking Event card invokes the event composer", async function (assert) {
    this.siteSettings.discourse_post_event_enabled = true;
    updateCurrentUser({ can_create_discourse_post_event: true });

    await visit("/");
    await click("#create-topic");

    const eventCard = '[data-topic-type="event"]';
    await click(eventCard);

    assert.dom(".w-topic-type-selection-modal").doesNotExist();
    assert
      .dom(".d-editor-input")
      .hasValue(
        /^\[event start="\d{4}-\d{2}-\d{2} 09:00" status="public" timezone="[^"]+" end="\d{4}-\d{2}-\d{2} 10:00" allDay=true\]\n\[\/event\]\n$/,
        "opens the composer with an all-day event starting today at 9am"
      );
  });
});
