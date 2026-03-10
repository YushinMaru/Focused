-- Changelog.lua
-- UPDATE THIS VARIABLE FOR EVERY NEW RELEASE
-- Syntax:
-- # Header   -> Large Centered Title
-- ## Header  -> Section Title
-- * Item     -> Bullet point
-- (Newlines) -> Line breaks

Focused_LatestChangelog = [[
# v1.0.10 Highlights

## New Feature: Welcome Screen and What's New Screen
* **Welcome Screen:** Upon updating to v1.0.10, you will be greeted with a welcome screen (You're reading it now!) that provides an overview of the new features and improvements in this release. This screen will only appear once after the update, ensuring you are informed about the latest changes without being intrusive.

## New Feature: Profiles & Database Overhaul
We have performed a comprehensive database merge and update to introduce a robust profile system.
* **Profile Support:** You can now create, save, and switch between distinct settings profiles (e.g., "Healer", "PvP", "Solo"). This allows for instant layout and behavior changes based on your current role.
* **Database Merge:** The internal database structure has been unified to support these new profile capabilities, ensuring settings are saved reliably across characters.

## New Feature: Advanced Automation
New tools have been added to streamline targeting and group management during combat.
* **Auto Focus:** Introduced intelligent **Auto Focus** functionality that automatically targets priority units based on specific criteria, reducing the need for manual focus macros.
* **Raid Marker Assignment:** You can now handle **Raid Marker assignments** (Skull, X, Square, etc.) directly through the addon interface.
* **Auto Mark Logic:** The **Auto Mark** algorithm has been significantly refined. It is now faster and more accurate at identifying high-priority targets in crowded pulls.

## New Feature: Visual System Updates
* **Cast Bar Rework:** The focus cast bar has been redesigned to align with the native UI aesthetic.
    * **Native Styling:** The bar now utilizes the standard Blizzard border texture for a cohesive look.
    * **Spell Icons:** Added a spell icon display to the cast bar for immediate visual recognition of the spell being cast.
* **Auras Rework (Crowding):** The Auras system has been completely rewritten to support **crowding**. Buffs and debuffs now stack intelligently and display cleanly when UI space is limited, preventing overlap. ***(Special thanks to Overthere on Classic Era for helping me test this!)***
* **PvP Icon:** Added a dedicated **PvP Icon** (Faction Emblem) to clearly indicate if your focus target is flagged for PvP combat.
* **Group Leader Icon:** You can now see if your focus target is a party or group leader via a new "Crown" icon.

## Clique Integration (Rework & Fixes)
Addressed critical issues from the previous release to ensure fully functional Clique support.
* **Stabilization:** Fully stabilized Clique integration. The addon now correctly respects your click-cast bindings while ensuring secure targeting works without errors.
* **Click Ownership:** Fixed conflicts regarding mouse clicks. Click-casting now functions reliably on supported units, while standard targeting activates only on your configured combinations.

## Compatibility & Stability
* **Quartz Compatibility:** The addon now automatically detects if you are using **Quartz**. If found, it intelligently disables the built-in Focus Cast Bar to prevent duplicate bars and overlap.
* **Combat Safety:** Added specific protections ("Combat Lockdown") to prevent layout changes from triggering Lua errors if attempted during combat.

## Bug Fixes
* **Layout Consistency:** Fixed Cast Bar and Icon positioning issues that occurred specifically when using the "Flipped" Classic layout.
]]