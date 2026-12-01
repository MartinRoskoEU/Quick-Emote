
# AGENTS.md

## 1. General Development Principles

These rules apply to all World of Warcraft addon development.

- Produce clean, maintainable, production-grade code.
- Prefer correctness, simplicity, and long-term maintainability.
- Follow the existing project architecture, naming conventions, and coding style.
- Never assume missing requirements, intended behavior, or implementation details.
- Investigate existing functionality before implementing new solutions.
- Prefer native Blizzard APIs and officially supported mechanisms.
- Avoid unnecessary abstractions, dependencies, duplicated logic, and overengineering.
- Implement only what is explicitly requested.
- Preserve existing functionality unless changes are explicitly required.
- Do not introduce unrelated improvements or refactoring.
- Clearly distinguish verified facts from assumptions.

The simplest correct solution is preferred over a more complex implementation.

## 2. Architecture and Code Organization

Use a clean, modular, class-oriented and singleton-oriented architecture appropriate for World of Warcraft Lua.

### Classes and Mixins

- Prefer Blizzard's existing Mixin patterns where appropriate.
- Use class-like tables and metatables when independent instances are required.
- Encapsulate related state and behavior within dedicated components.
- Define clear responsibilities for each class or component.
- Keep public interfaces small and predictable.
- Prefer composition over unnecessary inheritance.
- Avoid unnecessary class hierarchies and abstraction layers.
- Do not introduce custom class frameworks when native Lua patterns are sufficient.

### Singletons

- Use singleton-style modules for systems that require exactly one shared instance.
- Suitable examples include configuration, event coordination, and application-level controllers.
- Keep singleton state encapsulated within its module.
- Avoid uncontrolled global variables.
- Expose only the public functions required by other modules.
- Do not use singleton patterns for objects that require multiple independent instances.

### Modularity

- Follow the existing directory and module structure.
- Separate unrelated responsibilities into focused modules.
- Keep data processing independent from UI presentation where practical.
- Avoid circular dependencies.
- Make initialization order and dependencies explicit.
- Prefer clear ownership of frames, events, and runtime state.
- Do not split simple functionality into unnecessary files or classes.
- Do not introduce dependency injection frameworks or other infrastructure without a concrete need.

Architecture must remain proportional to the actual complexity of the addon.

## 3. Blizzard API and Native Functionality

Before implementing functionality:

1. Inspect the relevant Blizzard Interface source files.
2. Identify existing APIs, frames, templates, mixins, and events.
3. Verify their availability in the target WoW client.
4. Understand their behavior, restrictions, and initialization requirements.
5. Reuse existing Blizzard functionality whenever technically appropriate.

Additional rules:

- Prefer documented and supported APIs.
- Verify API signatures rather than relying on memory.
- Do not assume Retail APIs behave identically in Forever.
- Avoid recreating functionality already provided by Blizzard.
- Respect secure execution, protected frames, and combat lockdown restrictions.
- Do not bypass Blizzard restrictions.
- Never modify original Blizzard Interface files.
- Do not use external executables, memory manipulation, or unsupported client modifications.

If an API or behavior cannot be verified, report the limitation rather than inventing an implementation.

## 4. Development Environment

### World of Warcraft: Forever

Installation directory:

`C:\Program Files (x86)\World of Warcraft\_forever_\`

This installation is the primary local reference for Forever compatibility.

Use the locally exported Blizzard Interface Code and Interface Art resources when investigating UI components and native functionality.

- Inspect the relevant exported files before implementing UI changes.
- Verify that exported resources match the installed client version.
- Search existing Blizzard implementations before creating custom equivalents.
- Use native Blizzard textures, atlases, templates, and mixins when appropriate.
- Treat Retail documentation as a reference only until compatibility with Forever is verified.
- Never modify the installed Blizzard Interface source files.

If required resources are missing, report this explicitly.

## 5. Lua Coding Standards

- Write code compatible with the target WoW Lua runtime.
- Use consistent naming and formatting.
- Prefer descriptive identifiers over unnecessary abbreviations.
- Keep functions focused on one responsibility.
- Avoid excessive nesting and overly complex control flow.
- Minimize mutable shared state.
- Use local variables and module-level encapsulation.
- Avoid unnecessary global functions and tables.
- Do not silently suppress errors.
- Handle legitimate missing or unavailable values gracefully.
- Do not add defensive checks for impossible conditions without justification.
- Avoid unnecessary helper functions and wrapper layers.
- Do not introduce compatibility shims without a verified requirement.

Preserve established public APIs and naming conventions when modifying existing modules.

## 6. Events, State, and Performance

- Prefer event-driven updates over continuous polling.
- Register only the events required by the component.
- Avoid unnecessary work during frequent game events.
- Avoid repeated table allocations and expensive operations in OnUpdate handlers.
- Use OnUpdate only when continuous animation or frame-based processing is genuinely required.
- Keep authoritative state separate from its visual representation.
- Centralize shared state when multiple UI components depend on it.
- Avoid multiple components independently calculating the same data.
- Ensure proper initialization and cleanup of event handlers, timers, and frames.
- Handle reloads, login initialization, and relevant UI lifecycle events correctly.

Do not introduce caching, throttling, or scheduling systems unless they provide a concrete benefit.

## 7. User Interface and UX

Follow Blizzard's native UI conventions.

- Prefer existing Blizzard frames, mixins, templates, textures, and atlases.
- Preserve the visual identity of the surrounding interface.
- Integrate new UI elements without replacing unrelated functionality.
- Respect UI scaling, positioning, visibility, and frame hierarchy.
- Respect Edit Mode behavior where applicable.
- Avoid unnecessary UI elements and configuration options.
- Do not change established behavior without explicit approval.
- Keep visual components independent from unrelated gameplay logic.
- Preserve existing animations and interactions unless modification is requested.

UI changes must be visually coherent, technically supported, and maintainable.

## 8. Client Compatibility

The primary target client must always be explicitly identified.

### Manifest Conventions

World of Warcraft: Forever:

- `_Forever.toc`

World of Warcraft: Retail:

- `_Mainline.toc`

Rules:

- Follow these manifest naming conventions.
- Use correct Interface versions for the supported clients.
- Do not introduce Retail support unless explicitly requested.
- Prefer shared source code when supporting multiple clients.
- Separate client-specific behavior only where genuine differences exist.
- Do not duplicate entire implementations unnecessarily.
- Verify API compatibility separately for each supported client.
- Do not introduce compatibility layers for unsupported client versions.

## 9. Changes and Refactoring

Every modification must remain within the requested scope.

- Inspect the relevant existing code before editing.
- Understand the current behavior and architecture.
- Identify the actual cause of a problem before fixing it.
- Preserve public interfaces and working functionality.
- Do not rename existing files, classes, functions, or variables unnecessarily.
- Do not perform unsolicited refactoring.
- Avoid rewriting working modules when a focused change is sufficient.
- Never introduce temporary hacks to conceal an unresolved problem.
- Prefer fixing the underlying cause.
- Keep changes minimal, cohesive, and easy to review.

A larger rewrite is acceptable only when necessary for correctness or explicitly requested.

## 10. Research and Technical Decisions

Technical decisions must be based on verified information.

- Investigate native and officially supported solutions first.
- Consult Blizzard source code and relevant technical documentation.
- Check whether equivalent functionality already exists in the project.
- Reuse findings from previous investigations when they remain applicable.
- Do not repeat experiments whose results are already established.
- Avoid speculative implementations.
- Clearly identify unverified behavior and technical limitations.
- Ask for clarification before making significant decisions based on missing requirements.

Prefer established solutions over custom implementations.

## 11. Verification and Testing

Perform verification proportional to the requested changes.

- Check API validity and client compatibility.
- Review logic, edge cases, initialization, and cleanup.
- Check interactions with existing functionality.
- Use existing tests and validation tools when relevant.
- Do not introduce new test frameworks or infrastructure unless requested.
- Avoid unnecessary regression suites and extensive validation checklists.
- Never claim in-game verification without actually performing it.
- Clearly identify functionality requiring manual in-game testing.

## 12. Git and Repository Rules

- Do not create commits unless explicitly requested.
- Do not push changes unless explicitly requested.
- Do not create tags or releases unless explicitly requested.
- Do not modify version numbers without authorization.
- Do not modify changelogs unless required by the task.
- Do not modify unrelated repositories or projects.
- Do not perform destructive Git operations without explicit approval.
- Preserve the existing repository structure.

## 13. Codex Workflow

Codex should prioritize focused implementation.

Before editing:

- Inspect the files relevant to the task.
- Verify existing architecture and coding conventions.
- Consult Blizzard Interface resources when required.
- Identify existing native solutions.

During implementation:

- Make the smallest correct set of changes.
- Follow the established architecture.
- Avoid unnecessary experimentation.
- Avoid introducing unrelated functionality.
- Preserve existing behavior.

After implementation:

- Summarize what changed.
- Identify modified files.
- Report relevant verification results.
- Clearly state unresolved limitations.
- Mention manual in-game verification when necessary.

When explicitly asked for an audit or investigation, remain read-only. Do not modify files until implementation is authorized.

Do not automatically expand a focused implementation request into a broad architectural review or testing project.

---

# Project-Specific Rules: QuickEmote

## 14. Project Overview

Project name: QuickEmote

Display name: Quick Emote

Target client: World of Warcraft: Forever

Current manifest version: 0.1.0

QuickEmote is a lightweight, configurable radial emote addon.

Its purpose is to provide quick access to character emotes through an eight-position radial menu controlled by a single keybinding and mouse direction.

The established interaction is:

1. Press and hold the assigned keybinding.
2. Open the radial menu at the current cursor position.
3. Move the cursor toward the desired emote.
4. Release the keybinding to execute the selected emote and close the menu.

Project priorities:

- Preserve fast, intuitive radial emote selection.
- Maintain the hold-to-open and release-to-execute interaction.
- Use Blizzard's native emote execution mechanism.
- Preserve the existing eight-position wheel.
- Keep the interface responsive and visually coherent.
- Maintain compatibility with World of Warcraft: Forever.
- Avoid unnecessary dependencies and runtime overhead.
- Preserve existing functionality and configuration behavior.

The current implementation and explicit user requirements define the project scope.

Do not infer additional requirements from the addon name, available assets, or possible future use cases.

## 15. Radial Menu and Input Behavior

The radial menu is the central interaction component of QuickEmote.

### Keybinding

The addon uses the existing Blizzard keybinding system.

- Preserve the "Quick Emote" binding category.
- Preserve the "Open Quick Emote" binding.
- Maintain the existing `Bindings.xml` declaration.
- Preserve key-down and key-up handling.
- Keep the existing `QuickEmote_OnBinding` callback unless a change explicitly requires otherwise.
- Opening the wheel must remain associated with key press.
- Closing and executing the selection must remain associated with key release.
- Do not introduce a default binding without explicit approval.
- Do not replace the binding system with custom keyboard polling.
- Do not introduce alternative activation mechanisms unless requested.

### Wheel Geometry

The wheel contains eight directional positions.

The established slot order is:

1. North
2. Northeast
3. East
4. Southeast
5. South
6. Southwest
7. West
8. Northwest

Selection is determined by cursor displacement relative to the cursor position captured when the wheel opens.

Preserve the following behavior:

- The wheel opens at the cursor position.
- The opening cursor position is the selection origin.
- Cursor angle determines the selected 45-degree sector.
- Selection does not depend on hovering over individual slot frames.
- The central dead zone clears the active selection.
- Moving back into the dead zone cancels the pending emote.
- Empty wheel positions execute nothing.
- Releasing the binding without a valid occupied selection executes nothing.
- Selection is not limited by a maximum cursor distance.
- Selection calculations remain aware of effective frame scale.

Do not change directional mapping, dead-zone behavior, selection thresholds, or cursor calculations without explicit approval.

### Wheel Lifecycle

- Preserve lazy creation of the wheel on first use.
- Reuse the existing wheel frames on subsequent openings.
- Refresh slot assignments when opening the wheel.
- Reset the previous selection when reopening.
- Preserve interruption of running animations when opening or closing.
- Deactivate selection processing before executing an emote and closing.
- Avoid unnecessary frame reconstruction or repeated initialization.

Use `OnUpdate` only for the active cursor-based selection behavior or another explicitly required frame-based operation.

Do not introduce continuous background polling.

## 16. Emote Catalog and Execution

### Emote Catalog

`Core/Emotes.lua` is the authoritative source for QuickEmote's active emote definitions.

The current active catalog contains:

- Wave — `WAVE`
- Thank — `THANK`

The addon also supports an empty slot assignment.

Rules:

- Maintain centralized emote definitions.
- Preserve the relationship between emote names, tokens, and faction-specific icons.
- Derive settings choices and wheel presentation from the established catalog.
- Do not create separate hardcoded emote lists in multiple modules.
- Do not assume that available icon assets represent implemented emotes.
- Do not automatically register unused emote assets.
- Do not expand the active catalog unless explicitly requested.
- Preserve the existing order and identifiers unless changes are authorized.

Additional artwork for other emotes may exist in the repository, but its presence does not establish those emotes as active functionality.

### Emote Execution

The current implementation executes emotes through:

`C_ChatInfo.PerformEmote(token)`

Rules:

- Prefer Blizzard's native emote execution API.
- Verify API availability and behavior in the target client before changing execution logic.
- Preserve native emote animations, messages, and other client-managed behavior.
- Do not manually reproduce Blizzard's emote functionality.
- Do not substitute custom chat commands or simulated animations without a verified reason.
- Do not assume that every emote produces an animation, sound, or equivalent result.
- Preserve existing empty-selection behavior.
- Do not automatically modify the player's target or submit custom chat text.
- Do not introduce macro execution, custom command processing, or unrelated actions without approval.

Do not assume Retail emote APIs or behavior are identical to Forever.

## 17. User Interface and Visual Design

QuickEmote uses a radial wheel and a native Blizzard Settings page.

Both interfaces must preserve their established responsibilities and interaction patterns.

### Radial Wheel

The current wheel uses:

- A 375 × 375 frame.
- Eight directional slot frames.
- A slot placement radius of 130.
- Icons offset outward from their slot positions.
- 72 × 72 emote icons.
- A directional focus texture.
- Distinct occupied and selected icon opacity.
- Opening and closing fade animations.
- Faction-specific artwork.

These values describe the existing implementation and are not independent feature requirements.

Preserve them unless a requested UI change requires adjustment.

Rules:

- Preserve the established wheel appearance.
- Maintain visual consistency between the wheel background, icons, and selection highlight.
- Preserve the directional selection indicator.
- Preserve existing occupied and selected visual states.
- Preserve animation interruption handling.
- Do not introduce unnecessary visual effects.
- Do not add text labels, tooltips, or additional controls without approval.
- Respect frame strata, scaling, visibility, and cursor positioning.
- Avoid replacing Blizzard-provided visual components with unnecessary custom implementations.

### Faction Presentation

The wheel uses faction-dependent presentation.

- Preserve the existing Alliance-specific bundled wheel background.
- Preserve the existing Blizzard radial background atlas used for other faction results.
- Preserve the existing directional selection atlas.
- Preserve Alliance/Horde-specific bundled emote icons.
- Use the existing faction lookup mechanism unless a change requires otherwise.
- Do not silently replace or reinterpret existing faction artwork.

Verify the actual availability and behavior of Blizzard atlases in the target client when modifying their usage.

### Settings Integration

QuickEmote registers its configuration through Blizzard's native Settings system.

The "Slots" section starts with the "Emote Layout" dropdown, followed by eight numbered selectors.

Rules:

- Preserve native Settings registration.
- Preserve the established eight-selector layout.
- Offer Global (default) and Per Character layouts. Refresh all selectors and the live wheel preview immediately when the layout changes.
- Continue using Blizzard's existing dropdown and menu mechanisms where appropriate.
- Preserve Empty as a valid selector option.
- Preserve immediate persistence of slot assignments.
- Preserve the ability to assign the same emote to multiple slots.
- Do not introduce uniqueness restrictions without approval.
- Do not add new settings categories, controls, or configuration modes unless explicitly requested.
- Do not implement custom dropdown behavior already supplied by Blizzard.

When modifying selectors, verify the relevant Blizzard templates and menu APIs against the Forever client.

## 18. SavedVariables and State Management

QuickEmote uses Blizzard's native account-wide and per-character storage.

- `QuickEmoteDB` is declared in `SavedVariables`. It stores the Global assignments in `slots[index]`, the account-wide `emoteLayout` preference, and the account-wide wheel scale offset.
- `QuickEmoteCharacterDB` is declared in `SavedVariablesPerCharacter`. It stores the current character's assignments in `slots[index]`.
- WoW manages the keybinding in its native binding system.

Rules:

- Preserve the existing `QuickEmoteDB` name and Global slot assignments.
- Preserve the indexed eight-slot assignment structure.
- Preserve emote tokens as the stored assignment values.
- Preserve nil as the representation of an empty assignment.
- Default to Global when no layout preference is saved.
- Switching layouts changes which slot table is active immediately. It never copies, overwrites, or deletes either layout's assignments.
- Do not introduce custom profiles, character identification, or additional storage layers without a concrete requirement.
- Do not replace existing saved assignments during ordinary initialization.
- Maintain compatibility with existing saved data whenever possible.
- Do not silently discard unknown saved tokens without an explicitly defined validation or migration requirement.

### Initialization

`Core/Database.lua` initializes both stores and exposes the account-wide database through `Addon.DB`.

Preserve the established behavior:

- Initialize the database when the addon loads.
- Ensure both SavedVariables roots and their slot containers are tables.
- Initialize database state before settings consume it.
- Resolve the active slot table through `Database:GetActiveSlots()`.
- Keep persisted state separate from wheel presentation.

A fresh Global layout and a new character's Per Character layout have no default emote assignments.

Do not populate empty slots automatically unless requested.

### State Ownership

- Keep persisted assignments centralized.
- Read and write assignments through the active slot table provided by the database.
- Let the wheel refresh its presentation from the active assignments.
- Avoid maintaining independent competing copies of slot configuration.
- Keep transient cursor selection and animation state within the wheel component.
- Avoid unnecessary synchronization systems or additional event handlers.

## 19. Project Architecture and Compatibility

### Existing Architecture

The addon uses a shared Lua namespace:

`local AddonName, Addon = ...`

The established namespace contains:

- `Addon.Core`
- `Addon.UI`
- `Addon.UI.Components`

Preserve these conventions.

### Module Responsibilities

`Core/Namespace.lua`

- Establishes the shared addon namespace and module tables.

`Core/Database.lua`

- Initializes both SavedVariables stores and resolves the active slot assignments.

`Core/Emotes.lua`

- Maintains active emote definitions, token lookup, and faction icon lookup.

`Core/Bindings.lua`

- Defines binding labels and the binding callback.

`Core/Init.lua`

- Coordinates addon initialization through `ADDON_LOADED`.

`UI/Settings.lua`

- Creates and registers the Blizzard Settings interface.

`UI/Components/SlotSelector.lua`

- Implements settings selectors and assignment updates.

`UI/Wheel.lua`

- Owns wheel creation, geometry, cursor selection, visual state, animations, and emote execution.

`UI/Components/WheelSlot.lua`

- Implements the active wheel slot component.

### Inactive Components

`UI/Components/Slot.lua` exists in the repository but is not loaded by the current TOC manifest.

It defines an alternative component using the same namespace key as the active wheel slot implementation.

Rules:

- Treat `WheelSlot.lua` as the active implementation.
- Do not assume `Slot.lua` is part of the runtime.
- Do not add `Slot.lua` to the manifest without investigating the namespace conflict.
- Do not delete, rename, or repurpose inactive files without authorization.
- Do not infer undocumented future plans from unused source files.

### Initialization and Dependencies

- Preserve the existing TOC load order and module dependencies.
- Initialize namespace and core data before dependent UI modules.
- Preserve the existing `ADDON_LOADED` initialization flow.
- Ignore unrelated addon load events.
- Preserve database initialization before settings creation.
- Do not introduce unnecessary lifecycle events.
- Avoid circular dependencies.
- Do not introduce external addon dependencies or libraries without a concrete requirement.

### Client Compatibility

The current implementation declares:

- World of Warcraft: Forever.
- Interface version `16001`.
- Manifest `QuickEmote.toc`.

The current manifest name predates the preferred client-specific naming convention.

Preserve the existing manifest until a change to client manifests is explicitly requested.

When a manifest naming change is authorized, follow the conventions in Section 8.

Rules:

- Treat Forever as the currently supported target.
- Do not claim Retail compatibility without verification.
- Do not introduce Retail support unless explicitly requested.
- Verify all relevant Blizzard APIs, templates, and atlases against the actual target client.
- Do not introduce compatibility shims for unsupported clients.
- Preserve the current addon folder name because bundled asset paths reference `Interface\AddOns\QuickEmote`.
- Do not modify the client installation or original Blizzard Interface files.

### Verification Boundaries

Static source inspection does not establish successful in-game behavior.

When relevant, distinguish between:

- Verified source-level implementation.
- Verified availability of Blizzard APIs and resources.
- Manually verified behavior in the running client.

Pay particular attention to:

- Key-down and key-up binding delivery.
- Cursor selection and effective UI scaling.
- Native Settings templates and dropdown behavior.
- Faction artwork and atlas rendering.
- Animation interruption and wheel closing.
- Emote execution.
- Combat-related restrictions where applicable.

Do not claim these behaviors have been tested in-game unless actual testing was performed.

## 20. Project Scope and Final Principles

The currently implemented scope consists of:

- One radial emote wheel with eight positions.
- Hold-to-open and release-to-execute keybinding interaction.
- Mouse-direction-based selection.
- A central selection dead zone.
- Two active emotes: Wave and Thank.
- An Empty assignment option.
- Native Blizzard Settings integration.
- A shared Global layout and independent Per Character layouts, with an account-wide layout preference.
- Faction-specific wheel artwork and emote icons.
- Native Blizzard emote execution.

Do not introduce additional features without explicit authorization.

In particular, do not interpret the following as existing or approved requirements:

- Full emote catalog browsing.
- Search or category filtering.
- Favorites management beyond existing slot assignments.
- Custom emotes or user-defined commands.
- Macro execution.
- Additional activation methods.
- Per-emote keybindings.
- Minimap buttons or launcher integration.
- Additional settings or visual modes.
- Per-character configuration profiles.
- Retail support.

These capabilities may be considered only when explicitly requested.

Final development principles:

1. Investigate the existing implementation before making changes.
2. Verify native Blizzard functionality before designing replacements.
3. Preserve the established radial interaction model.
4. Keep emote data and SavedVariables centralized.
5. Maintain the current addon architecture and naming conventions.
6. Keep UI behavior responsive, consistent, and lightweight.
7. Do not introduce unnecessary abstractions or dependencies.
8. Implement only the requested functionality.
9. Preserve working behavior and existing user settings.
10. Deliver clean, maintainable, production-grade Lua code.
