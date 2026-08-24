import openEventComposerFromCalendar from "discourse/plugins/discourse-calendar/discourse/lib/open-event-composer" with {
  discourseImport: "optional",
};
import openEventComposerFromEvents from "discourse/plugins/discourse-events/discourse/lib/open-event-composer" with {
  discourseImport: "optional",
};

// TODO: turn this into a version check once there is a new tag on Discourse core
// that includes 629c919eb2801202f513fefa6dd781caeca2f0df
export const openEventComposer =
  openEventComposerFromEvents ?? openEventComposerFromCalendar;
