# Focused! – Changelog

## [1.0.10] - 2026-02-09

### ***New Feature: Welcome and What's New Screen**
* **Welcome Screen:** Upon updating to v1.0.10, you will be greeted with a welcome screen that provides an overview of the new features and improvements in this release. This screen will only appear once after the update, ensuring you are informed about the latest changes without being intrusive.

### ***New Feature: Profiles & Database Overhaul**
We have performed a comprehensive database merge and update to introduce a robust profile system.
* **Profile Support:** You can now create, save, and switch between distinct settings profiles (e.g., "Healer", "PvP", "Solo"). This allows for instant layout and behavior changes based on your current role.
* **Database Merge:** The internal database structure has been unified to support these new profile capabilities, ensuring settings are saved reliably across characters.

### ***New Feature: Advanced Automation**
New tools have been added to streamline targeting and group management during combat.
* **Auto Focus:** Introduced intelligent **Auto Focus** functionality that automatically targets priority units based on specific criteria, reducing the need for manual focus macros.
* **Raid Marker Assignment:** You can now handle **Raid Marker assignments** (Skull, X, Square, etc.) directly through the addon interface.
* **Auto Mark Logic:** The **Auto Mark** algorithm has been significantly refined. It is now faster and more accurate at identifying high-priority targets in crowded pulls.

### ***New Feature: Visual System Updates**
* **Cast Bar Rework:** The focus cast bar has been redesigned to align with the native UI aesthetic.
    * **Native Styling:** The bar now utilizes the standard Blizzard border texture for a cohesive look.
    * **Spell Icons:** Added a spell icon display to the cast bar for immediate visual recognition of the spell being cast.
* **Auras Rework (Crowding):** The Auras system has been completely rewritten to support **crowding**. Buffs and debuffs now stack intelligently and display cleanly when UI space is limited, preventing overlap. ***(Special thanks to Overthere on Classic Era for helping me test this!)***
* **PvP Icon:** Added a dedicated **PvP Icon** (Faction Emblem) to clearly indicate if your focus target is flagged for PvP combat.
* **Group Leader Icon:** You can now see if your focus target is a party or group leader via a new "Crown" icon.

### ***Clique Integration (Rework & Fixes)**
Addressed critical issues from the previous release to ensure fully functional Clique support.
* **Stabilization:** Fully stabilized Clique integration. The addon now correctly respects your click-cast bindings while ensuring secure targeting works without errors.
* **Click Ownership:** Fixed conflicts regarding mouse clicks. Click-casting now functions reliably on supported units, while standard targeting activates only on your configured combinations.

### Compatibility & Stability
* **Quartz Compatibility:** The addon now automatically detects if you are using **Quartz**. If found, it intelligently disables the built-in Focus Cast Bar to prevent duplicate bars and overlap.
* **Combat Safety:** Added specific protections ("Combat Lockdown") to prevent layout changes from triggering Lua errors if attempted during combat.

### Bug Fixes
* **Layout Consistency:** Fixed Cast Bar and Icon positioning issues that occurred specifically when using the "Flipped" Classic layout.

---

## [1.0.9] - 2026-01-27

### ***New Feature: Portrait Customization**
You can now fully customize the visual style of the Focus Frame portrait to better suit your UI preferences.
* **Portrait Style:** Choose between the classic 3D Model or a streamlined 2D Class Icon.
* **Class Icon Overlay:** Added an optional overlay that displays the unit's class icon in the corner of the 3D portrait, providing quick class identification at a glance.

### ***New Feature: Text Alerts**
* **Raid Warnings:** Added an opt-in feature to display Raid Warning-style text alerts in the center of your screen for critical status events (Low Health, Low Mana, and Aggro).

### ***New Feature: Enhanced Test Mode**
The Test Mode has been overhauled to make configuration easier and more reliable.
* **3-Stage Cycle:** Replaced the simple Test Mode toggle with a 3-stage system: **Off** → **Fixed Mode** (Static) → **Cycling Mode** (Animates through various threshold indicators).
* **Reliability:** Test Mode now resets cleanly and never leaks test data into normal tracking. Visuals, thresholds, and alerts update correctly in all test modes.

### Clique Compatibility (Major Improvements)
* **Seamless Integration:** Fully stabilized Clique integration without overwriting or breaking user click-cast bindings.
* **Click Ownership:** Focused now respects Clique’s ownership of mouse clicks:
    * Click-casting continues to function on supported (stable) units.
    * Focused targeting activates only on configured click/modifier combinations.
* **Contextual Tooltips:** Added explanations when:
    * Clique consumes mouse clicks.
    * The focused unit is an unstable unit type that Clique cannot cast on.
* **Workflow:** Focus changes (set, clear, stale, lost) no longer require reassigning Clique bindings.

### Focus Interaction & Click Behavior
* **Refined Inputs:** Refined left- and right-click targeting logic to coexist cleanly with third-party click-casting addons.
* **Settings Access:** Ensured right-click reliably opens the Settings menu without also targeting or casting.
* **Clean Reset:** Clearing focus now fully resets the UI state (no lingering name, health, mana, or portrait data).
* **Macro Safety:** Prevented "Target Focus" macros from continuing to target a previously cleared focus.

### Focus State & Tracking Reliability
* **Cross-Realm Targeting:** Added support for cross-realm unit names (e.g., "Player-Server") to ensure macros target the correct enemy in Battlegrounds.
* **Smart Transitions:** Improved handling of Active → Stale → Lost focus transitions.
* **Auto-Hide Fix:** Auto-hidden frames now remain correctly hidden when a focus becomes invalid.
* **State Clarity:** Eliminated "half-alive" UI states where partial elements remained visible.
* **Lost Portrait:** Displays a dimmed question-mark portrait when focus is lost and no valid unit information is available.

### Macro System & UX Improvements
* **Welcome Message:** Provided an option in the "Intro" tab to suppress the add-on welcome message shown in the chat log.
* **Clarifications:** Improved in-UI explanations for One-Button (modifier-based) macro behavior and keybinding precedence.
* **Help Text:** Added concise help text in the Macros tab to set correct expectations regarding Mouseover differences between Target and Focus.

### UI Layout & Visual Integrity
* **Classic Layout Fix:** Adjusted aura frame strata to prevent buffs/debuffs from appearing on top of other UI windows (e.g., Character Pane).
* **Modern Layout Polish:** Fixed 2D Class Icon portraits being clipped by circular masks; they now correctly display as square icons.
* **Consistency:** Ensured Classic and Modern layouts behave consistently across all focus states.

### Performance & Stability
* Reduced unnecessary work in render and scan paths.
* Improved scan responsiveness outside of group play.
* Localized high-frequency WoW API calls for better performance.

---

### Known Limitations
*These behaviors are limitations of the WoW Classic API and input system, not bugs.*

**Modifier-Based "One-Button" Macros**
* Modifier macros (e.g. Shift + F) rely on keybindings.
* If the modifier + key is already bound to another action (such as an action-bar slot), that binding will take precedence and the Focus macro will not run.
* **Solution:** Unbind conflicting key combinations or bind the Focus macro directly to a dedicated key.

**Clique & Unstable Focus Units**
* Clique cannot click-cast on unstable units (e.g. world enemies or ungrouped players without a stable unit ID).
* When a focus is unstable:
    * Clique may cast on yourself instead of the focus.
    * **Focused!** macros can still reliably target and cast on these units.
    * The addon will display tooltip warnings when this situation occurs.

---

## [1.0.8] - 2025-12-26

### **New Feature: Threat & Aggro Indicators**

The frame now supports a robust **"Traffic Light"** style threat and aggro system that uses the existing threshold framework to keep you aware of your focus unit's threat relevant to their target, and your threat to that target.

* **Aggro (Pulsing Yellow):** Visual alert when you have aggro (Unit is targeting **YOU**). This overrides all other health/mana warnings to prioritize your survival.
* **Warning (Solid Yellow):** Indicates high threat levels before you pull aggro (Warning stage).
* **Opt-In Design:** To prevent visual fatigue during casual leveling, Threat Indicators are **disabled by default**. You can enable them in **Options -> Display -> Thresholds**.

### **Improvements**

* **Dynamic Aura Stack (Modern UI):** The aura list now dynamically expands to show **6 auras** (previously 5) whenever the **Settings Button** is hidden, maximizing available screen real estate.
* **Buff Priority:** The **"Supercharged Chronoboon Displacer"** buff is now automatically deprioritized to the very bottom of the list, ensuring it does not displace combat-critical buffs.
* **Layout Polish:** Adjusted the vertical positioning of the aura stack when in "compact mode" (Settings hidden) to ensure consistent padding with the top and bottom frame borders.
* **System Legend:** Added a "Visual Legend" to the Options menu explaining the priority system and the behavior of the **"!"** status icon:
* **Yellow Pulse:** Aggro (Highest Priority - Border and "!" Icon pulse)
* **Yellow Solid:** High Threat Warning (Solid Border only)
* **Red:** Low Health (Border and "!" Icon)
* **Blue:** Low Mana (Border and "!" Icon)

---

## [1.0.7] - 2025-12-23

### New Features: Threshold Warnings

* **Critical Status Alerts:** The Focused! frame now visually reacts when your Focus target drops below critical Health or Mana levels, ensuring you never miss a moment to heal, peel, interrupt or execute. The frame will glow or pulse to draw your attention.
* **Low Health:** The focus frame border glows **Red** and displays a red "!" icon when health drops below your defined threshold (Default: 25%).
* **Low Mana:** The focus frame border glows **Blue** with a blue "!" icon when mana drops below your defined threshold (Default: 20%).

* **Smart Prioritization:** If a unit is both low on health *and* mana, the **Low Health warning takes priority** to ensure survival needs are addressed first.
* **Customization:** Added a new **"Thresholds"** section to the **Display** tab. You can adjust the percentage triggers, toggle pulsing animations, or disable specific warnings entirely.

### Visual Enhancements

* **Opacity Controls:** The **Background** and **Border Opacity** sliders are now automatically disabled (greyed out) when using the **Classic** layout—which relies on static artwork with a fixed opacity, and re-enable for the **Modern** layout which uses a custom frame and adjustable opacity.

### Bug Fixes

* **Localization:** Fixed a critical Lua error (`attempt to index global 'L_BR'`) that caused the addon to fail on login for users with the **Portuguese (Brazil)** client.
* **Defaults:** Fixed an issue where the Modern background could appear transparent even when the slider was set to 100%.

---

## [1.0.6] - 2025-12-14

### New Features: Clique Support
* **Full Clique Integration:** The Focused! frame is now fully compatible with the **Clique** addon for click-casting.
    * **Stable Units:** You can now bind spells (e.g., *Flash Heal*, *Dispel Magic*) directly to the Focus frame and its buttons when the focus is a Party member, Raid member, or Pet.
    * **Unstable Units:** Added protection logic for "Unstable" units (enemies in the open world). Due to Classic API limitations, these units cannot be click-cast upon directly; the addon now handles this gracefully.

### Improvements
* **Interaction Configuration:** Added powerful new options to the **Frame** tab to resolve conflicts with other addons:
    * **Target Focus With:** Choose how you select the focus (Left Click, Shift + Left, Alt + Left, Ctrl + Left, or Disabled).
    * **Open Settings With:** Choose how you open the menu (Right Click, Shift + Right, Alt + Right, Ctrl + Right, or Disabled).
* **User Guide:** Added a detailed **"Clique & Addon Compatibility"** section to the **Intro** tab, explaining the difference between Stable and Unstable units and providing setup examples.
* **Performance:** Optimized the **Raid Marker** tracking system. It now piggybacks on the main UI loop instead of running its own timer, significantly reducing CPU usage during idle states.

### Bug Fixes
* Fixed an issue where dropdown menus in the Options panel would appear blank on the very first load until a selection was made.
* Fixed a potential conflict where binding "Left Button" in Clique would break the ability to target "Unstable" focus units (solved via the new Modifier options).

---

## [1.0.5] – 2025-12-10

**Enhanced Visibility Controls & Options Polish**

This update replaces the previously hardcoded visibility timers with fully configurable controls, allowing for precise customization of when the frame should fade out.

### New Features

* **Configurable Auto-Hide Durations:**
    * **Lost Focus:** You can now customize how long the frame waits before hiding when a unit becomes "Lost" (Stale). Replaces the fixed 30-second timer with a selectable dropdown (e.g., Instant, 15s, 30s, 1m).
    * **Cleared Focus:** You can now customize how long the frame persists after the focus is cleared. Replaces the fixed 2-minute timer with a selectable dropdown.
	* *Thanks to SwebTheGreat for requesting this, despite my better judgement to hardcode the timeouts!.*
* **Smart Dependencies:** The new duration dropdown menus automatically disable and gray out if their corresponding "Auto-Hide" checkbox is unchecked, providing clearer visual feedback on your active settings.

### Improvements

* **Options Interface Polish:**
    * **Window Reset:** The **Reset** button now correctly restores the Options window to its default dimensions in addition to resetting all values.
* **Localization Updates:** Updated tooltips across all supported languages (including the newly added Korean and Russian) to reflect that timeouts are now user-selected rather than hardcoded.

---

# [1.0.4] – 2025-12-08
## Full Configuration Overhaul and Macro Management Rework

This update delivers a complete architectural rewrite of the Options interface, introduces essential quality-of-life controls for frame visibility, and significantly enhances the reliability and functionality of dynamic class macro generation.

### Options Interface Overhaul
* **Tabbed Configuration System:** The entire Options screen has been reorganized into a comprehensive six-tab panel (*Intro, Frame, Display, Appearance, Macros, Automation*). This provides a much more intuitive and streamlined interface for managing the addon's extensive settings.
* **New Visibility Controls:**
    * **Auto-Hide Lost Focus:** Added a new option to automatically hide the Focus Frame after **30 seconds** if the targeted unit is lost (e.g., out of range or phased), ensuring the frame doesn't clutter the screen with stale data.
    * **Auto-Hide Cleared Focus:** Added a new option to automatically hide the Focus Frame after **2 minutes** if the focus has been cleared (e.g., using `/fc clear`). This prevents the empty frame from remaining on the screen indefinitely. ***(Eggntoast gave me a solid push in the right direction to get this feature in!)***
    * **Interface Button Controls:** Introduced new controls in the Options panel allowing users to independently toggle visibility for the **Set/Clear Focus** button and the **Settings** button. Additionally, the option to **Hide Buttons in Combat** is now fully functional, ensuring buttons disappear when combat starts for a cleaner UI.

### Class Macro Generation Enhancement
* **Added Mouseover Support:** Whilst standard mouseover macros worked as expected on the focus frame with stable units (party, raid, target), they did not work on unstable unit types (hostile/ungrouped players and NPCs). Players can now target unstable units using class-generated macros. Added conditional toggles to enable mouseover targeting on target and/or focus units for class-specific macros.
* **One Button Modifier Support:** Added an option to configure a modifier key (such as `Alt`, `Shift`, `Ctrl`) for focus targeting. This allows users to replace their standard action bar keybinding with the class macro:
    * *Normal Press:* Acts as the standard ability.
    * *Modifier Hold:* Targets the focus unit.
    * *Benefit:* Eliminates the need for two separate buttons for power users.
* **Localization Support:** Class-generated macros now support all localized languages through a smart spell assignment system. Whether the client is in English or German, the macros will correctly find and use the right spell.
* **Macro Creation and Updating:** Provided a bolstered checking system to ensure macros remain updated. If macros are deleted, the user is informed they are missing upon login or when the Settings menu is displayed.
* **Low-level Ability/Spell Support:** Reworked macro generation so that only class abilities available to the current character level are generated. This avoids bloating the macro book with unavailable abilities. Low-level abilities will have supported macros until replaced by higher-level variants (e.g., *Purify > Cleanse*).

> **Note:** If you have previously generated class macros, these will automatically be updated on use; you do not need to make any changes. However, you should **re-generate macros via the Settings menu** to ensure that any new additional "Helpful" or "Dual Use" macros are generated for your class. Feel free to delete all add-on macros and re-generate them if you are in doubt.

### Interaction Improvements
* **Classic Layout Flipping:** Added a new option under the **Appearance** tab to flip the entire Classic UI layout, moving the portrait from the default left side to the right side.
* **Click-to-Set Focus:** The entire focus frame area (Portrait, Health/Mana Bars, and Target-of-Focus zone) is now clickable to immediately perform the **Set Focus** action when no focus is currently defined. This aids power users who hide interface buttons.
* **Settings Access:** Added **Right Click** support to access the settings menu on both Modern and Classic UI layouts. The option to Clear Focus is now positioned at the top of the Settings menu. ***(Thanks to Eggntoast for highlighting the need for an alternative means to clear the Focus outside of the "/fc clear" macro or the "X" Clear UI button when it is disabled.)***
    * *Note:* It is only possible to access the Settings menu via right-clicking the frame whilst **out of combat**.
* **Lock Frame Drag Override:** Holding `Alt` + `Left Click` now correctly overrides the **Lock Focus Frame** setting, allowing the user to reposition the frame without unlocking it in the Options menu.
* **Additional Localization:** Added support for Korean and Traditional Chinese.

### Bug Fixes
* **Set/Clear Frame Strata:** Resolved an issue where the Set/Clear and Settings buttons would appear over the standard UI frame strata level. ***(Thanks to Eggntoast for catching this!)***
* **Mini-Map Icon:** Fixed an issue where the option to hide the mini-map icon was not being displayed in the mini-map context menu. Created a toggle for the mini-map icon in the **Display** tab to prevent menu clutter. ***(Thanks to Sahviere for bringing this to attention!)***
* **Reliable Options Access:** Resolved a persistent timing issue where the Options Configuration Panel failed to open on the first click. The panel now opens instantly and reliably from all entry points (Settings button, right-click menu, LDB icon).
* **Portrait Focus Button:** Fixed a bug where the Portrait target button would retain focus information for the previous unit after the focus was cleared, leading to incorrect targeting.

---


## [1.0.3] – 2025-11-24

**Visual Fidelity & Interaction Polish**

This update makes efforts to perfect the Classic UI layout visuals and refines the click-targeting behaviors introduced in the previous version.

### Interaction Improvements

* **Drag Functionality:** Added **Alt + Left Click** support to drag the frame even when clicking on interactive bars (Health/Mana), this was to remedy the reduced UI frame space afforded by the Classic UI layout.
* **Classic Button Swapping:** Added an option to swap the positions of the "Set Focus" and "Settings" buttons in the Classic layout to suit different UI preferences.

### Bug Fixes

* **Drag Functionality:** Added **Alt + Left Click** support to drag the frame even when clicking on interactive bars (Health/Mana).
* **Dropdown Logic:** Fixed an issue where the "Auto-Mark" toggle in the settings menu could get out of sync with the main options panel.
* **Classic UI Texture Layering:** Fixed a bug related to the Z-Order rendering of the main Focus Frame, which prevented the Health and Mana bars correctly rendering *behind* the frame's border art.
* **Clear Raid Markers:** Fixed a bug that prevented the Auto-Mark mode from re-applying raid markers to targets after the user had removed raid markers via the "Clear Raid Markers" option in the Settings dropdown.
* **Target-of-Focus Classic Layout:**
    * **Texture Fix:** Made corrections to the ToF frame dimensions and position to remedy the "stretched" look and pixelated borders.
    * **Color Clarity:** Adjusted bar layering and sizing to ensure health/mana colors appear correctly formatted against the ToF frame art.

---


## [1.0.2] – 2025-11-21

**Interaction & Targeting Overhaul**

This update transforms the frame into a fully interactive unit frame and refines the Auto-Mark system for better usability.

### New Features

* **Full Frame Interaction:**
    * **Click-to-Target:** You can now click the **Name**, **Health Bar**, or **Resource Bar** of the Focus unit to target them directly. This resolves the previous limitation where only the portrait was interactive in both the Modern and Classic UI layouts.
    * **Target-of-Focus Support:** The Target-of-Focus frame (Name/Health/Mana) is now also clickable in both the Modern and Classic UI layouts.
        * *Stable Units (Party/Raid):* Instantly targets the specific unit token (e.g., `party1target`).
        * *Unstable Units (World PvP):* Uses a smart macro fallback to target the unit by name and assist them.
* **Auto-Mark Logic Refinement:**
    * **Clear Markers:** Added a "Clear Raid Markers" option to the Settings dropdown to quickly remove icons from your Focus and its target.

### Bug Fixes

* **Settings Menu:** Fixed an error that occurred when toggling Auto-Mark from the dropdown menu.

---

## [1.0.1] – 2025-11-20

**Aura Support & UI Refinements**

This update officially introduces **Aura Tracking** to the addon, alongside refinements to the Modern UI geometry to accommodate this new data.

### New Features

* **Aura Tracking (Buffs & Debuffs):**
    * **Smart Priority System:** Both layouts now utilize an intelligent sorting system designed for PvP and high-level PvE. Instead of simply showing the most recent buffs, the addon automatically prioritizes **High-Value** auras. Critical spells—such as Crowd Control (e.g., Polymorph, Fear), major Defensive Cooldowns (e.g., Shield Wall, Ice Block), and debuffs your class can Dispel—will always float to the top of the list, ensuring important information is never buried by "trash" buffs.
    * **Modern Layout:** Introduced a compact, single-column vertical stack for auras located below the settings button. This list combines both buffs and debuffs into one efficient stream, sorted by the priority system described above.
    * **Classic Layout:** Added full support for standard Blizzard-style buff and debuff rows, using authentic templates for a native look and feel.

### Improvements & Changes

* **Modern Layout Refinements:**
    * **Cast Bar Re-positioning:** The Cast Bar has been moved out of the main resource group in the Modern UI (where it previously sat below the Mana Bar) and anchored to the bottom of the frame. This provides greater visual separation and allows the bar to dynamically shift to the side *opposite* the Aura stack when flipping the UI to prevent overlap.
    * **Target of Focus:** Adjusted the layout and positioning of the Focus's Target health and resource bars for better alignment with the new frame geometry.

### Bug Fixes

* **Cast Bar Ghosting:** Fixed a bug where the Cast Bar could mistakenly appear or persist even after the Focus unit had been cleared or lost in both Modern and Classic layouts.

---

## [1.0.0] – 2025-11-18

**Initial Release of Focused! (Classic)**

This is the first public release of **Focused! (Classic)**, a complete rewrite and rebrand designed to provide the ultimate focus frame experience for WoW Classic Era, Season of Discovery, and WotLK Classic.

### Key Features

#### Dual Layouts & Modern UI
* **Classic Style:** An authentic recreation of the Blizzard Target-of-Target frame, repurposed as a Focus frame.
* **Modern Style:** A highly customizable, compact frame featuring:
    * **3D Portrait** support.
    * **Flippable Layout:** Move the portrait to the left or right side.
    * **Dynamic Data:** Health, Mana, and Cast bars for the focus *and* the focus's target.
* **State-Based Button:** A single, smart button that switches between "Set Focus" (+) and "Clear Focus" (X) automatically.

#### Secure Targeting & Macros
* **Dynamic Macro System:** Running `/focusmacro` auto-generates secure macros for your class (e.g., `FC Kick`, `FC Polymorph`).
* **Secure Updates:** These macros are automatically updated out-of-combat to use the most reliable targeting path available (`@party1` if possible, falling back to `/targetexact`).
* **Click Casting:** The frame supports secure click-to-target logic.

#### "Helper" Modes (Auto-Marking)
A new, flexible **Helper Mode** system (configurable in Options) that can automatically apply a **Cross {X}** raid marker to your focus's target based on specific conditions:
* **Auto-Mark Target:** Automatically marks the unit your focus is targeting.
* **Mark Dispelable:** Marks the focus's target *only* if they have a debuff your class can dispel.
* **Mark Interrupts:** Marks the focus's target *only* if they are casting a dangerous spell (includes PVP and PVE spell lists).

#### Combat & Tracking
* **Hybrid Cast Bar:** Uses event-based tracking for instant updates on party members and reliable polling for other units.
* **Raid Marker Persistence:** Raid icons on your focus remain visible ("frozen") even if the unit goes out of range.
* **Nameplate Integration:** Intelligently uses nameplates to maintain tracking when stable unit tokens (`partyX`) aren't available.

#### Social
* **Focus Sharing:** Automatically broadcasts your focus target to other group members using the addon.
* **Adoption:** Optionally allows you to automatically "adopt" a focus target shared by a party member.

### Options
* Full configuration panel (`/fc options`).
* Frame Scale slider (50% - 200%).
* Click-Through and Frame Lock toggles.
* Toggle visibility for Health/Mana/Cast bars and Raid Markers.
