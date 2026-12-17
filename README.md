# Wiblio Topic Type Selection

Wiblio Topic Type Selection is a fork of [ZLB Topic Type Selection](https://github.com/voebb/zlb-topic-type-selection),
originally developed by bitcrowd and the ZLB Topic Type Selection contributors.
The Git history retains the original contributions through `b594d9f1` and the
ongoing Wiblio work.

## Setup

Install as `wiblio-topic-type-selection` on Discourse 2026.11 or later.
Replace the original selector and enable `wiblio_topic_type_selection_enabled`.
The original setting is independent. The plugin does not migrate site data.

The standard New Topic action, the Wiblio dashboard and the sidebar share
Discourse's `create-topic-button-click` hook. Choosing **No template** continues
the original action. Events and polls appear when enabled and permitted.
The standard drafts menu remains available.

## Optional Wiblio Office support

With [Wiblio Office](https://github.com/voebb/wiblio-office/tree/main) enabled and configured, authors can
start a Word document (.docx), Excel spreadsheet (.xlsx) or PowerPoint
presentation (.pptx). Each shortcut opens the Office dialog in the new topic.
Enter a file name and optionally a password, then confirm to insert the link.
With private drafts enabled, the editor receives a private draft reference.
Office publishes the share when the post is submitted.

The selector delegates file creation and access checks to Office. Shared drafts
and configurations requiring moderation of an existing post or topic do not
offer these shortcuts. No Nextcloud account or Office plugin is required for
the normal topic, event and poll actions.
