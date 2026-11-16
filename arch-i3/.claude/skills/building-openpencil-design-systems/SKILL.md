---
name: building-openpencil-design-systems
description: Use when working with OpenPencil design systems, libraries, components and instances — deciding where components and tokens live, starting a product file, inserting library components, or setting instance text.
---

# Building OpenPencil Design Systems

OpenPencil 0.17.0-beta.5, 2026-11-16.

- Each project keeps its components, variables and modes in its own library `.fig`; that project's product files insert from it. Publishing and accepting updates happen in the app (Assets → Manage libraries); no MCP tool does them. Updates keep instances' property values.
- `insert_library_component` with `revision_id` (the `latestRevisionId` from `list_libraries`) enables the library in that document; without it, a document that has not enabled the library fails with "Library is not enabled". `list_components` shows a library's components only once it is enabled; the `asset_key` is the component name lowercased (`Button` → `button`). `variant_values` picks a variant. Once a library component is in the document, `<Instance of="Button" Style="Tonal" Label="Cancel" />` renders more. `get_jsx` writes library instances as plain `<Frame>`s, so screens copied through JSX lose their library link.
- On a layer bound to a component property (`text={property(…)}`), set an instance's text when rendering it. `set_text` on that layer stores an override that `get_jsx` drops, and no MCP tool sets the property on an existing instance.
