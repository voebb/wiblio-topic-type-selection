import { click, fillIn, findAll, visit, waitFor } from "@ember/test-helpers";
import { test } from "qunit";
import {
  acceptance,
  updateCurrentUser,
} from "discourse/tests/helpers/qunit-helpers";

acceptance(
  "ZLB New Topic Type Selection | NewTopicTypeButton",
  function (needs) {
    needs.user();

    test("renders the new topic type button and opens the topic type selection modal", async function (assert) {
      await visit("/");

      assert.dom("#zlb-topic-type-selection-new").exists();
      assert.dom("button.topic-drafts-menu-trigger").doesNotExist();

      await click("#zlb-topic-type-selection-new");

      assert.dom(".zlb-topic-type-selection-modal").exists();
    });

    test("renders the draft button when user has drafts", async function (assert) {
      updateCurrentUser({ draft_count: 1 });

      await visit("/");

      assert.dom("#zlb-topic-type-selection-new").exists();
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

    assert.dom("#zlb-topic-type-selection-new").doesNotExist();
  });
});

acceptance("NewTopicTypeButton: card actions", function (needs) {
  needs.user();

  test("clicking Topic card opens the composer", async function (assert) {
    await visit("/");
    await click("#zlb-topic-type-selection-new");

    await click(".zlb-topic-type-selection-card");

    assert.dom(".zlb-topic-type-selection-modal").doesNotExist();
    await waitFor(".composer-action-create-topic");
    assert.dom(".composer-action-create-topic").exists();
  });

  test("clicking Poll card opens the composer", async function (assert) {
    this.siteSettings.poll_enabled = true;
    updateCurrentUser({ moderator: true });

    await visit("/");
    await click("#zlb-topic-type-selection-new");

    const [, pollCard] = findAll(".zlb-topic-type-selection-card");
    await click(pollCard);

    assert.dom(".zlb-topic-type-selection-modal").doesNotExist();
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
    await click("#zlb-topic-type-selection-new");

    const [, eventCard] = findAll(".zlb-topic-type-selection-card");
    await click(eventCard);

    assert.dom(".zlb-topic-type-selection-modal").doesNotExist();
    assert
      .dom(".d-editor-input")
      .hasValue(
        /^\[event start="\d{4}-\d{2}-\d{2} 09:00" status="public" timezone="[^"]+" end="\d{4}-\d{2}-\d{2} 10:00" allDay=true\]\n\[\/event\]\n$/,
        "opens the composer with an all-day event starting today at 9am"
      );
  });
});
