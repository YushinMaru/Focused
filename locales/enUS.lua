-- English Localization File (enUS) for Focused
L_EN = L_EN or {} -- Use L_EN table name

-- =========================================================================
--  GENERAL & TITLES
-- =========================================================================
L_EN["ADDON_TITLE"] = "Focused!"
L_EN["VERSION_PREFIX"] = "Version"
L_EN["BUTTON_RESET"] = "Reset"
L_EN["BUTTON_CLOSE"] = "Close"
L_EN["BUTTON_UPDATE_MACRO"] = "Update / Generate"
L_EN["BUTTON_TARGET"] = "Target"
L_EN["BUTTON_SET"] = "Set"
L_EN["BUTTON_OPEN_SETTINGS"] = "Open Settings"

L_EN["DESC_ADDON_SUBTITLE"] = "Streamlined Focus Targeting and Management for Classic Era and Classic Anniversary"

-- =========================================================================
--  NEWS / WELCOME WINDOW
-- =========================================================================
L_EN["NEWS_WINDOW_TITLE_WELCOME"] = "Welcome to Focused!"
L_EN["NEWS_WINDOW_TITLE_UPDATE"] = "What's New"

-- =========================================================================
--  INTRO TAB
-- =========================================================================
L_EN["INTRO_WELCOME_HEADER"] = "Welcome to Focused!"
L_EN["INTRO_WELCOME_TEXT"] = "Focused! is the definitive focus management system for Classic Era and Classic Anniversary. Built from the ground up to overcome API limitations, it provides reliable focus tracking, dynamic macro generation, and essential Quality-of-Life features for high-stakes PvP and PvE environments."

L_EN["INTRO_CORE_HEADER"] = "The Core Experience"
L_EN["INTRO_CORE_TEXT_1"] = "At its core, this addon provides a fully interactive Focus Frame showing Name, Health, Resources, Cast Bars, and Raid Markers. The Portrait, Name, Health, and Resource bars are all clickable to target the unit directly. The 'Target of Focus' frame is also provided so you always know who your focus is attacking."
L_EN["INTRO_CORE_TEXT_2"] = "You can customize the look in the 'Appearance' tab (Modern vs Classic). The frame also features a smart 'Traffic Light' border system: Yellow for Threat, Red for Low Health, and Blue for Low Mana. Optional Raid Warning Text Alerts can also be enabled to keep you informed in the heat of battle."

L_EN["INTRO_MACROS_HEADER"] = "Smart Macros & The 'Unstable' Unit Problem"
L_EN["INTRO_MACROS_TEXT_1"] = "Standard mouseover macros work perfectly if your focus is a 'Stable' unit (Party, Raid, Pet). However, they will FAIL in combat if your focus is an 'Unstable' unit (hostile player or NPC) because Classic provides no persistent Unit ID for them."
L_EN["INTRO_MACROS_TEXT_2"] = "This is why the 'Macros' tab is essential. One of the add-ons most powerful features, the auto-generated class specific macros (e.g., 'FC Fear') use inline logic to securely target and cast on these Unstable units instantly, allowing you to interrupt your focus without ever dropping your primary target."

L_EN["INTRO_ONEBUTTON_HEADER"] = "The 'One-Button' Solution"
L_EN["INTRO_ONEBUTTON_TEXT_1"] = "You can configure these macros for a 'One-Button' solution to keep your keybinds clean:"
L_EN["INTRO_ONEBUTTON_TEXT_2"] = "• Normal Press: Casts on your current Target (or mouseover, if enabled)."
L_EN["INTRO_ONEBUTTON_TEXT_3"] = "• Modifier Press (Shift/Alt/Ctrl): Instantly targets and casts on your Focus."
L_EN["INTRO_ONEBUTTON_TEXT_4"] = "This eliminates the need for two separate keybinds for Target and Focus spells, giving you full control over both units."

L_EN["INTRO_TRACKING_HEADER"] = "Intelligent Tracking & Auras"
L_EN["INTRO_TRACKING_TEXT_1"] = "• Smart Auras: Critical spells like Crowd Control, Major Defensives, Buffs and Dispelable Debuffs are tracked and shown in the frame, with the highest priority of these shown first in the stack so that less important buffs and debuffs do not clutter the frame."
L_EN["INTRO_TRACKING_TEXT_2"] = "• Stable Tokens: The addon prioritizes stable tokens (e.g., 'party1', 'arena1') for maximum in-combat accuracy. If no stable token is available, it falls back to advanced tracking methods using nameplates, combat log data and broadcasted target information from other users of the add-on to maintain focus status as reliably as possible."
L_EN["INTRO_TRACKING_TEXT_3"] = "• Nameplates: Enabling Nameplates (V key) is strongly recommended! The addon uses advanced tracking methods and can 'see' your focus through their nameplate to update status even when not targeted (crucial for World PvP/Solo play)."

L_EN["INTRO_TEAMPLAY_HEADER"] = "Teamplay Features"
L_EN["INTRO_TEAMPLAY_TEXT_1"] = "• Adoption: Automatically adopt a focus set by your tank or leader (if they broadcast it)."
L_EN["INTRO_TEAMPLAY_TEXT_2"] = "• Helper Modes: Automatically place a Cross raid marker on your focus's target, or mark them when they have a dispelable debuff or cast a kickable spell. (Configurable in the 'Automation' tab)."

L_EN["INTRO_SETTINGS_HEADER"] = "Recommended Settings"
L_EN["INTRO_SETTINGS_TEXT_1"] = "For the best overall tracking reliability and essential quality-of-life:"
L_EN["INTRO_SETTINGS_TEXT_2"] = "• Nameplates: Set Visibility to 'Enemies Only' (Default) or 'All Units' (Automation tab). This drastically improves tracking in PvP/WPvP and solo play."
L_EN["INTRO_SETTINGS_TEXT_3"] = "• Auto Mark: Enable 'Helper Mode: Dispel' (Display tab). This marks your focus's target if they are a friend with a debuff you can dispel."

L_EN["INTRO_COMBAT_HEADER"] = "Important: Combat Restrictions"
L_EN["INTRO_COMBAT_TEXT_1"] = "Due to strict Classic API limitations, secure actions are locked during combat:"
L_EN["INTRO_COMBAT_TEXT_2"] = "• You CANNOT Set or Clear your focus while in combat (via buttons or slash commands)."
L_EN["INTRO_COMBAT_TEXT_3"] = "• You CANNOT generate or update macros while in combat (This must be done outside of combat)."
L_EN["INTRO_COMBAT_TEXT_4"] = "• Strategy Tip: Always set your focus before the engagement begins!"

L_EN["INTRO_SLASH_HEADER"] = "Slash Commands"
L_EN["INTRO_SLASH_TEXT_1"] = "/fc set - Set current target as focus"
L_EN["INTRO_SLASH_TEXT_2"] = "/fc clear - Clear focus"
L_EN["INTRO_SLASH_TEXT_3"] = "/fc macro - Generate/Update macros"
L_EN["INTRO_SLASH_TEXT_4"] = "/fc options - Open this menu"

L_EN["INTRO_CLIQUE_HEADER"] = "How it Works"

L_EN["INTRO_CLIQUE_WHAT_HEADER"] = "Seamless Clique Support"
L_EN["INTRO_CLIQUE_WHAT_TEXT"] = "Focused! is designed to coexist seamlessly with **Clique**. It automatically detects your Click-Cast bindings and gives them priority over standard frame targeting."
L_EN["INTRO_CLIQUE_BENEFIT_TEXT"] = "• Benefit: You do not need to fight with keybindings. Your Clique spells work instantly on the frame, while Focused! manages secure targeting for any unbound clicks."

L_EN["INTRO_CLIQUE_TEXT_1"] = "1. **Priority:** If you bind a spell to a mouse button in Clique, that spell will cast."
L_EN["INTRO_CLIQUE_TEXT_2"] = "2. **Targeting:** If no spell is bound, clicking the frame will Target the focus unit normally."
L_EN["INTRO_CLIQUE_TEXT_3"] = "3. **Safety:** If a unit is 'Unstable' (e.g. a world enemy without a raid token), Focused! will warn you via tooltip if click-casting isn't possible."
L_EN["INTRO_CLIQUE_TEXT_4"] = ""

L_EN["INTRO_CLIQUE_EXAMPLE_HEADER"] = "Example: Combine Casting & Targeting"
L_EN["INTRO_CLIQUE_EXAMPLE_1"] = "Goal: Cast a spell (e.g., Regrowth) on Left-Click, but keep the ability to Target the unit."
L_EN["INTRO_CLIQUE_EXAMPLE_2"] = "1. Go to the |cffffd100Frame|r tab. Set |cffffffffTarget Focus With|r to |cff00ff00Shift + Left Click|r."
L_EN["INTRO_CLIQUE_EXAMPLE_3"] = "2. Open |cffffd100Clique|r. Bind your spell to |cffffffffLeft Button|r."
L_EN["INTRO_CLIQUE_EXAMPLE_4"] = "• |cff00ff00Result:|r Normal Left-Click casts your spell. Shift + Left-Click targets the unit."

L_EN["DROPDOWN_SETTINGS_MODIFIER"] = "Open Settings Menu With:"
L_EN["SET_MOD_NONE"] = "Right Click (Default)"
L_EN["SET_MOD_SHIFT"] = "Shift + Right Click"
L_EN["SET_MOD_ALT"] = "Alt + Right Click"
L_EN["SET_MOD_CTRL"] = "Ctrl + Right Click"
L_EN["SET_MOD_DISABLED"] = "Disabled (Button/Minimap Only)"

L_EN["DROPDOWN_TARGET_MODIFIER"] = "Target Focus With:"
L_EN["TGT_MOD_NONE"] = "Left Click (Default)"
L_EN["TGT_MOD_SHIFT"] = "Shift + Left Click"
L_EN["TGT_MOD_ALT"] = "Alt + Left Click"
L_EN["TGT_MOD_CTRL"] = "Ctrl + Left Click"
L_EN["TGT_MOD_DISABLED"] = "Disabled (Clique/Passive)"

-- =========================================================================
--  OPTIONS: FRAME TAB
-- =========================================================================
L_EN["HEADER_FRAME_CONTROL"] = "Frame Control"
L_EN["CHECKBOX_LOCK_FRAME"] = "Lock Focus Frame (prevent dragging)"
L_EN["TOOLTIP_LOCKFRAME_LINE1"] = "When enabled, the Focus frame cannot be moved."
L_EN["TIP_DRAG_INSTRUCTION"] = "Tip: Hold Alt + Left-Click to drag the frame even when locked."
L_EN["CHECKBOX_CLICKTHROUGH"] = "Enable Click-Through (ignore mouse)"
L_EN["TOOLTIP_CLICKTHROUGH_LINE1"] = "When enabled, the Focus frame ignores mouse clicks.\nUseful if you want to click units/objects behind the frame."

L_EN["HEADER_VISIBILITY"] = "Visibility"
L_EN["CHECKBOX_HIDE_STALE"] = "Auto-Hide Lost Focus"
L_EN["TOOLTIP_HIDE_STALE"] = "Hide the focus frame if the unit status is 'Focus Lost' for the duration selected below.\n\nThe frame will automatically reappear if the unit is detected again."
L_EN["CHECKBOX_HIDE_CLEARED"] = "Auto-Hide Cleared Focus"
L_EN["TOOLTIP_HIDE_CLEARED"] = "Hide the focus frame if no focus is set for the duration selected below.\n\nThe frame will reappear immediately when a new focus is set."

L_EN["HEADER_INTERFACE_BUTTONS"] = "Interface Buttons"
L_EN["CHECKBOX_SHOW_SET_BUTTON"] = "Show Set/Clear Button"
L_EN["TOOLTIP_SHOW_SET_BUTTON"] = "Shows the 'Set/Clear' Focus button."
L_EN["CHECKBOX_SHOW_SETTINGS_BUTTON"] = "Show Settings Button"
L_EN["TOOLTIP_SHOW_SETTINGS_BUTTON"] = "Shows the 'Cogwheel' Settings button. If hidden, the Set/Clear button will expand to fill the space."
L_EN["CHECKBOX_SWAP_CLASSIC_BUTTONS"] = "Swap Buttons (Set & Settings)"
L_EN["TOOLTIP_SWAP_BUTTONS"] = "Swaps the position of the Set Focus and Settings buttons.\n\n|cffff0000Note: This option only applies to the Classic Layout.|r"
L_EN["CHECKBOX_HIDE_IN_COMBAT"] = "Hide Buttons in Combat"
L_EN["TOOLTIP_HIDE_IN_COMBAT"] = "Hides the 'Set/Clear' and 'Settings' buttons during combat.\n\n|cffff0000Note: This option only applies to the Classic Layout.|r"

L_EN["HEADER_CLICK_ZONES"] = "Click Targeting Zones"
L_EN["CHECKBOX_BAR_TARGETING"] = "Enable Bar Clicking (Target Focus)"
L_EN["TOOLTIP_BAR_TARGETING"] = "Allows clicking on the Health/Mana bars to target the focus."
L_EN["CHECKBOX_TOF_TARGETING"] = "Enable Target-of-Focus Clicking"
L_EN["TOOLTIP_TOF_TARGETING"] = "Shows a clickable button to target your Focus's Target."

-- =========================================================================
--  OPTIONS: DISPLAY TAB
-- =========================================================================
L_EN["HEADER_DISPLAY_OPTIONS"] = "Display Options"
L_EN["CHECKBOX_CLASSCOLOR_HEALTH"] = "Use Class Color on Health Bar"
L_EN["CHECKBOX_SHOW_CASTBAR"] = "Show Cast Bar"

L_EN["HEADER_TEXT_MARKERS"] = "Text & Markers"
L_EN["CHECKBOX_SHOW_NUMBERS"] = "Show Numeric Values"
L_EN["CHECKBOX_SHOW_PERCENT"] = "Show Percentage Values"
L_EN["TOOLTIP_SHOW_PERCENT"] = "Combine with Numeric Values to show both."
L_EN["CHECKBOX_SHOW_MARKERS"] = "Show Raid Markers"

L_EN["HEADER_MINIMAP"] = "Minimap"
L_EN["CHECKBOX_MINIMAP_ICON"] = "Show Minimap Icon"

-- Threshold / Warning Strings
L_EN["HEADER_THRESHOLDS"] = "Threshold Warnings"

-- Icon Controls
L_EN["CHECKBOX_WARN_ICON"] = "Show Critical Icon"
L_EN["CHECKBOX_WARN_ICON_TOOLTIP"] = "Displays a flashing '!' on the portrait when health or mana is critical."

L_EN["CHECKBOX_PULSE_ICON"] = "Pulse Icon on Critical"
L_EN["TOOLTIP_PULSE_ICON"] = "Enables the pulsing animation for the critical icon."

-- Border Controls
L_EN["CHECKBOX_PULSE_BORDER"] = "Pulse Border"
L_EN["TOOLTIP_PULSE_BORDER"] = "Enables pulsing animation for the colored border. If disabled, the border remains solid."

-- Speed Controls
L_EN["DROPDOWN_FLASH_SPEED"] = "Pulse Speed"
L_EN["SPEED_FAST"] = "0.5s (Fast)"
L_EN["SPEED_MEDIUM"] = "1.0s (Medium)"
L_EN["SPEED_SLOW"] = "2.0s (Slow)"

-- Health Thresholds
L_EN["CHECKBOX_WARN_HEALTH"] = "Enable Health Warning"
L_EN["CHECKBOX_WARN_HEALTH_TOOLTIP"] = "Enables Red Border and Red Icon when health is low."
L_EN["SLIDER_WARN_HEALTH"] = "Health Threshold"
L_EN["SLIDER_WARN_HEALTH_TOOLTIP"] = "Set the percentage at which the Low Health warning triggers."

-- Mana Thresholds
L_EN["CHECKBOX_WARN_MANA"] = "Enable Mana Warning"
L_EN["CHECKBOX_WARN_MANA_TOOLTIP"] = "Enables Blue Border and Blue Icon when mana is low."
L_EN["SLIDER_WARN_MANA"] = "Mana Threshold"
L_EN["SLIDER_WARN_MANA_TOOLTIP"] = "Set the percentage at which the Low Mana warning triggers."

-- Test Button
L_EN["BUTTON_TEST"] = "Test"
L_EN["BUTTON_STOP"] = "Stop"

L_EN["CHECKBOX_THREAT_WARN"] = "Enable Threat/Aggro Indicators"
L_EN["TOOLTIP_THREAT_WARN"] = "Enables Yellow Warnings for High Threat and Pulsing Yellow for Aggro."

L_EN["LEGEND_HEADER"] = "System Legend (Visual Priority):"
L_EN["LEGEND_AGGRO"] = "|cffffd1001. AGGRO (Pulsing Yellow):|r You have aggro. Border & '!' Icon pulse."
L_EN["LEGEND_WARNING"] = "|cffffd1002. WARNING (Solid Yellow):|r High threat. Approaches aggro."
L_EN["LEGEND_HEALTH"] = "|cffff00003. LOW HEALTH (Red):|r Below threshold. Red Border & '!' Icon."

-- =========================================================================
--  OPTIONS: APPEARANCE TAB
-- =========================================================================
L_EN["HEADER_THEME"] = "Theme"
L_EN["CHECKBOX_MODERN_STYLE"] = "Modern UI Style"

L_EN["HEADER_ORIENTATION"] = "Orientation"
L_EN["CHECKBOX_FLIP_MODERN"] = "Flip Modern Layout (Portrait on Right)"
L_EN["TOOLTIP_FLIP_MODERN_LINE1"] = "If checked, the Modern layout's portrait will be moved to the right side."
L_EN["CHECKBOX_FLIP_CLASSIC"] = "Flip Classic Layout (Portrait on Left)"
L_EN["TOOLTIP_FLIP_CLASSIC"] = "Moves the portrait to the Left side."

L_EN["HEADER_SCALING"] = "Scaling & Opacity"
L_EN["SLIDER_FRAME_SCALE"] = "Frame Scale"
L_EN["SLIDER_BG_OPACITY"] = "Background Opacity"
L_EN["SLIDER_BORDER_OPACITY"] = "Border Opacity"
L_EN["SLIDER_VALUE_FORMAT"] = "%d%% (Default: %d%%)"

-- =========================================================================
--  OPTIONS: MACROS TAB
-- =========================================================================
L_EN["HEADER_TARGETING_LOGIC"] = "Targeting Logic"
L_EN["CHECKBOX_ENABLE_FOCUS_MOUSEOVER"] = "Enable Focus Mouseover"
L_EN["TOOLTIP_FOCUS_MOUSEOVER_LINE1"] = "If enabled, Focus macros can cast on a valid mouseover unit instead of the stored Focus."
L_EN["CHECKBOX_ENABLE_TARGET_MOUSEOVER"] = "Enable Target Mouseover"
L_EN["TOOLTIP_TARGET_MOUSEOVER_LINE1"] = "If enabled, standard (non-focus) macros can cast on a mouseover unit instead of your current Target."

L_EN["TOOLTIP_FOCUS_MOUSEOVER_LINE2"] = "Mouseover takes priority over Focus when available."
L_EN["TOOLTIP_TARGET_MOUSEOVER_LINE2"] = "This does not change how Focus casting works."

L_EN["HEADER_FOCUS_MODIFIER"] = "Focus Key Modifier"
L_EN["DROPDOWN_MODIFIER_LABEL"] = "Focus Cast Key (for Macros):"
L_EN["MACRO_NO_MOD"] = "None (Always)"
L_EN["MACRO_MOD_ALT"] = "Alt"
L_EN["MACRO_MOD_SHIFT"] = "Shift"
L_EN["MACRO_MOD_CTRL"] = "Ctrl"

L_EN["TEXT_MODIFIER_EXPLAIN_1"] = "Select a modifier to enable 'One-Button' mode."
L_EN["TEXT_MODIFIER_EXPLAIN_2"] = "The macro will cast on your Target by default, and switch to your Focus only when the modifier is held."
L_EN["TEXT_MODIFIER_EXPLAIN_3"] = "Select 'None' to always cast on Focus (if set) or Target (if not), ignoring modifiers."

L_EN["TOOLTIP_MACRO_MODIFIER_TOOLTIP"] = "One-Button Macro Mode\n\nNormal press: casts on your Target (or Mouseover, if enabled).\nModifier held: casts on your Focus.\n\nImportant: Keybinding Conflicts\nIf the modifier + key is already bound to another action (for example Shift+F), that action will take precedence and this macro will not run.\n\nTip: Unbind the conflicting key, or bind this macro directly for reliable use."

L_EN["MACRO_HELP_HEADER"] = "How One-Button Macros Work"
L_EN["MACRO_HELP_LINE1"] = "• Normal key press casts on your Target."
L_EN["MACRO_HELP_LINE2"] = "• Holding the selected modifier casts on your Focus."
L_EN["MACRO_HELP_LINE3"] = "• If the modifier + key is already bound, that binding will take precedence."

L_EN["HEADER_MACRO_MANAGEMENT"] = "Macro Management"
L_EN["TOOLTIP_MODIFIER_CONFLICT"] = "Warning: If this key is set as your 'Self Cast Key' in WoW Interface options (Combat), these macros may not work.\n\nSet Self Cast to 'Auto' or 'None' to resolve conflicts."

-- =========================================================================
--  OPTIONS: AUTOMATION TAB
-- =========================================================================
L_EN["HEADER_AUTOMATION"] = "Game Settings & Automation"

L_EN["HEADER_GROUP_SYNC"] = "Group Sync"
L_EN["CHECKBOX_ADOPTION"] = "Enable Focus Adoption (receive from group)"
L_EN["TOOLTIP_ADOPTION_LINE1"] = "When enabled, you can adopt another player's Focus when they broadcast it to the group."

L_EN["NAMEPLATE_VISIBILITY_LABEL"] = "Nameplate Visibility (improves Focus tracking):"
L_EN["DISABLED"] = "Disabled"
L_EN["ENEMIES_ONLY"] = "Enemies Only"
L_EN["FRIENDS_ONLY"] = "Friends Only"
L_EN["ALL_UNITS"] = "All (Enemies + Friends)"

L_EN["TEXT_NAMEPLATE_CRITICAL"] = "CRITICAL: Enabling nameplates allows the addon to track your Focus using nameplate tokens. This drastically improves reliability in World PvP and ungrouped/solo gameplay."
L_EN["TEXT_NAMEPLATE_REC"] = "Recommendation: Set to 'All Units' for best results."

L_EN["HELPER_MODE_LABEL"] = "Helper Mode (Focus Target):"
L_EN["HELPER_MARK_TARGET"] = "Auto-Mark Target"
L_EN["HELPER_DISPEL"] = "Mark Dispelable"
L_EN["HELPER_INTERRUPT"] = "Mark Interrupts"

L_EN["HEADER_INTERRUPT_FILTERS"] = "Interrupt Filters"
L_EN["TEXT_INTERRUPT_EXPLAIN"] = "These settings control which spells trigger the 'Mark Interrupts' Helper Mode."
L_EN["CHECKBOX_PVP_SPELLS"] = "Include PVP Spells"
L_EN["TOOLTIP_PVP_SPELLS"] = "If enabled, Focus target will be marked when casting known PvP Crowd Control spells."
L_EN["CHECKBOX_PVE_SPELLS"] = "Include PVE Spells"
L_EN["TOOLTIP_PVE_SPELLS"] = "If enabled, Focus target will be marked when casting known PvE Interruptible spells."

L_EN["OPTION_SUPPRESS_WELCOME"] = "Suppress Welcome Message"
L_EN["OPTION_SUPPRESS_WELCOME_TOOLTIP"] = "Hide the version text in chat when logging in."

L_EN["OPTION_TEXT_ALERTS"] = "Enable Text Alerts"
L_EN["OPTION_TEXT_ALERTS_TOOLTIP"] = "Display a localized Raid Warning message on screen when focus Health/Mana/Threat is critical."

L_EN["BUTTON_TEST_MODE_OFF"] = "Test Mode: Off"
L_EN["BUTTON_TEST_MODE_FIXED"] = "Test Mode: Fixed"
L_EN["BUTTON_TEST_MODE_CYCLING"] = "Test Mode: Cycling"

L_EN["TOOLTIP_TEST_MODE_TITLE"] = "Test Mode"
L_EN["TOOLTIP_TEST_MODE_INSTRUCT"] = "Click to cycle modes:"
L_EN["TOOLTIP_TEST_MODE_FIXED_DESC"] = "- Fixed: Shows static Low Health data for UI adjustments."
L_EN["TOOLTIP_TEST_MODE_CYCLE_DESC"] = "- Cycling: Rotates through Health, Mana, and Aggro alerts."
L_EN["TOOLTIP_TEST_MODE_OFF_DESC"] = "- Off: Returns to normal."

L_EN["TEST_SCENARIO_NORMAL"] = "Test: Normal"
L_EN["TEST_SCENARIO_HEALTH"] = "Test: Low Health"
L_EN["TEST_SCENARIO_MANA"] = "Test: Low Mana"
L_EN["TEST_SCENARIO_AGGRO"] = "Test: Aggro!"
L_EN["TEST_SCENARIO_THREAT"] = "Test: High Threat"

L_EN["ALERT_AGGRO"] = "Focus: AGGRO!"
L_EN["ALERT_THREAT"] = "Focus: High Threat"
L_EN["ALERT_HEALTH"] = "Focus: Low Health!"
L_EN["ALERT_MANA"] = "Focus: Low Mana"

L_EN["WELCOME_MESSAGE"] = "Version %s loaded. Type /fc for options."


L_EN["OPTION_PORTRAIT_STYLE"] = "Portrait Style"
L_EN["OPTION_PORTRAIT_STYLE_3D"] = "3D Portrait"
L_EN["OPTION_PORTRAIT_STYLE_CLASS"] = "Class Icon (2D)"
L_EN["OPTION_CLASS_ICON_OVERLAY"] = "Show Class Icon Overlay"
L_EN["OPTION_CLASS_ICON_OVERLAY_TOOLTIP"] = "Show a small class icon in the corner of the 3D portrait."
-- =========================================================================
--  LDB & DROPDOWNS
-- =========================================================================
L_EN["NONE"] = "No Focus Set"
L_EN["STALE"] = "Stale"
L_EN["TOOLTIP_LDB_CURRENT_FOCUS"] = "Current Focus"
L_EN["TOOLTIP_LDB_FOCUS_TARGET"] = "Focus Target"
L_EN["TOOLTIP_LDB_NO_FOCUS"] = "No Focus Set"
L_EN["TOOLTIP_SETTINGS"] = "Settings"
L_EN["DROPDOWN_OPTIONS"] = "Options"
L_EN["L_CLICK"] = "Left-Click"
L_EN["R_CLICK"] = "Right-Click"

L_EN["DROPDOWN_CLEAR_FOCUS"] = "Clear Focus"
L_EN["DROPDOWN_CLEAR_MARKERS"] = "Clear Markers"
L_EN["DROPDOWN_AUTOMARK_PREFIX"] = "Auto Mark"
L_EN["DROPDOWN_MACROS"] = "Macros"
L_EN["DROPDOWN_MACROS_CREATE_NEEDED"] = "(Generate)"
L_EN["DROPDOWN_MACROS_SHOW_MANAGER"] = "(Show)"
L_EN["DROPDOWN_HIDE"] = "Hide UI"

-- =========================================================================
--  UI & INTERACTION STRINGS
-- =========================================================================
L_EN["CANNOT_CLEAR_FOCUS_COMBAT"] = "Cannot clear focus in combat"
L_EN["TOOLTIP_SETFOCUS_HEADER"] = "Set Target as Focus"
L_EN["TOOLTIP_SETFOCUS_LINE1"] = "This works instantly, like the /fc set command."
L_EN["TOOLTIP_RIGHT_CLICK_OPTIONS"] = "Right-Click: View Settings"
L_EN["TOOLTIP_CLEAR_FOCUS"] = "Click to clear Focus"
L_EN["TOOLTIP_TARGET_FOCUS"] = "Target your Focus"
L_EN["TOOLTIP_TARGET_TOF"] = "Target Focus's Target"
L_EN["INVALID_LOST"] = "Focus Lost"
L_EN["NO_TARGET"] = "No target"

L_EN["FOCUS_PREFIX"] = "Focus :"
L_EN["TARGET_PREFIX"] = "Target :"
L_EN["STATUS_TEXT_FORMAT"] = "%d / %d (%.0f%%)"
L_EN["POWER_TEXT_FORMAT"] = "%d / %d"

L_EN["TOOLTIP_MACRO_EXISTS"] = "Macros already exist!"
L_EN["TOOLTIP_MACRO_OPEN"] = "Click to open Macro panel"
L_EN["TOOLTIP_MACRO_CREATE"] = "Click to create Set Focus, Target Focus, and Class macros"
L_EN["TOOLTIP_AUTOMARK_HEADER"] = "Auto-Mark (Cross)"
L_EN["TOOLTIP_AUTOMARK_ON"] = "[On]"
L_EN["TOOLTIP_AUTOMARK_OFF"] = "[Off]"
L_EN["DROPDOWN_AUTOMARK_ON_STATUS"] = "On"
L_EN["DROPDOWN_AUTOMARK_OFF_STATUS"] = "Off"
L_EN["TOOLTIP_OPTIONS"] = "Options"
L_EN["TOOLTIP_HIDE_FRAME"] = "Hide Focus Frame"
L_EN["TOOLTIP_LDB_CLICK_ACTION"] = "Click:"
L_EN["TOOLTIP_LDB_ACTION_OPTIONS"] = "Open Options"

-- =========================================================================
--  COMMANDS & MESSAGES
-- =========================================================================
L_EN["CANNOT_SET_FOCUS_COMBAT"] = "Cannot set focus during combat."
L_EN["NO_TARGET_ERROR"] = "Error: No target selected."
L_EN["FOCUS_SET_MSG"] = "Focus set on:"
L_EN["UNKNOWN"] = "Unknown"
L_EN["ERROR_CLEAR_FUNC_MISSING"] = "Error: Focused_ClearData not available."
L_EN["CANNOT_CREATE_MACROS_COMBAT"] = "Cannot create macros during combat."
L_EN["MACRO_CREATED_MSG"] = "Macro created:"
L_EN["MACRO_EXISTS_MSG"] = "Macro already exists:"
L_EN["COMMANDS_HEADER"] = "Commands"
L_EN["HELP_OPTIONS"] = "Open options menu"
L_EN["HELP_SET"] = "Set your current target as Focus"
L_EN["HELP_TOGGLE"] = "Show or hide the Focus frame"
L_EN["HELP_LOCK"] = "Toggle frame locking"
L_EN["HELP_CLEAR"] = "Clear your current Focus"
L_EN["HELP_RESET"] = "Reset frame position and defaults"
L_EN["HELP_MACRO"] = "Create or open Focus macros"
L_EN["FRAME_SHOWN_MSG"] = "Focus frame shown."
L_EN["FRAME_HIDDEN_MSG"] = "Focus frame hidden."
L_EN["FRAME_LOCK_PREFIX"] = "Frame"
L_EN["FRAME_LOCKED_SUFFIX"] = "locked."
L_EN["FRAME_UNLOCKED_SUFFIX"] = "unlocked."
L_EN["SETTINGS_RESET_MSG"] = "Settings reset to defaults."
L_EN["OPTIONS_UNAVAILABLE_MSG"] = "Options menu unavailable."
L_EN["UNKNOWN_COMMAND_MSG"] = "Unknown command:"
L_EN["NO_FOCUS_SET"] = "No Focus Set"
L_EN["FOCUS_CLEARED_MSG"] = "Focus cleared."
L_EN["INVALID_UNIT"] = "Invalid unit."
L_EN["MENU_SET_FOCUS"] = "Set as Focus"
L_EN["MENU_CLEAR_FOCUS"] = "Clear Focus"
L_EN["CAST_INTERRUPTED"] = "Interrupted!"
L_EN["ADDON_LOADED_MSG"] = "Addon loaded! Type /fc help for commands."
L_EN["MSG_MISSING_MACROS_DETECTED"] = "Missing Macros Detected:"
L_EN["MSG_OPEN_SETTINGS_TO_FIX"] = "Open Settings > Update Macros to fix."
L_EN["MSG_COMMANDS_HEADER"] = "Focused! Commands:"
L_EN["MSG_TARGETING_NOT_LOADED"] = "Targeting module not loaded."
L_EN["MSG_SETFOCUS_NOT_FOUND"] = "Error: SetFocus function not found!"
L_EN["MSG_CLASS_MACROS_UPDATED"] = "Class Macros Updated."
L_EN["MACRO_NAME_SET_FOCUS"] = "Set Focus"
L_EN["MACRO_NAME_TARGET_FOCUS"] = "Target Focus"

-- [Clique & Test Mode Support]
L_EN["TEST_UNIT_NAME"] = "Test Unit"
L_EN["TEST_TARGET_NAME"] = "Target Unit"
L_EN["WARN_CLIQUE_UNSTABLE"] = "Clique cannot cast on this focus; clicks may cast on self."
L_EN["WARN_CLIQUE_BINDING"] = "Clique bindings may consume Left Click; use the + button or /fc set to set focus."

L_EN["MIGRATION_MSG"] = "Migrating settings to Profile system..."

-- Add these to locales/enUS.lua

-- Profiles
L_EN["HEADER_PROFILES"] = "Profile Management"
L_EN["LABEL_CURRENT_PROFILE"] = "Current Profile"
L_EN["BUTTON_RESET_PROFILE"] = "Reset Profile"
L_EN["HEADER_CREATE_PROFILE"] = "Create New Profile"
L_EN["EDITBOX_NEW_PROFILE"] = "New Profile Name"
L_EN["BUTTON_CREATE"] = "Create"
L_EN["HEADER_DELETE_PROFILE"] = "Delete Profile"
L_EN["SELECT_TO_DELETE"] = "Select Profile to Delete"
L_EN["BUTTON_DELETE"] = "Delete"
L_EN["DELETE_PROFILE_TOOLTIP"] = "You cannot delete the active profile.\nSwitch to another profile to delete this one."
L_EN["NO_PROFILES_TO_DELETE"] = "No eligible profiles"
L_EN["SWITCH_TO_DELETE"] = "(Switch profiles to delete)"
L_EN["RESET_PROFILE_DESC"] = "Reverts the current profile to the original addon defaults.\n|cffff0000This action cannot be undone.|r"
L_EN["CREATE_PROFILE_DESC"] = "Creates a new profile copying your CURRENT settings.\nUse this to 'Save As' or clone a setup."
L_EN["CONFIRM_DELETE_PROFILE"] = "|cffffd100Confirm Deletion|r\n\nAre you sure you want to delete profile:\n|cffffffff%s|r?"
L_EN["BUTTON_DELETE_TOOLTIP"] = "Permanently remove the selected profile."

L_EN["DROPDOWN_RAID_MARKERS"] = "Set Raid Icon"
L_EN["CHECKBOX_SHOW_PVP"] = "Show PVP Icon"
L_EN["CHECKBOX_SHOW_PVP_TOOLTIP"] = "Displays a faction icon next to the portrait if the focus unit is PVP flagged."

-- =========================================================================
--  AUTOMATION TAB & RAID ICONS
-- =========================================================================
L_EN["LOCKED"] = "Locked"
L_EN["DROPDOWN_RAID_MARKERS"] = "Set Raid Icon"

L_EN["HEADER_AUTOMARK_HELPER"] = "Auto-Mark Target Helper"
L_EN["DESC_AUTOMARK_HELPER"] = "Marks the unit your Focus is targeting. Designed to help your group stay on the correct target without manual marking."
L_EN["CHECKBOX_ENABLE_AUTOMARK"] = "Enable Focus Target Auto-Mark"
L_EN["TOOLTIP_AUTOMARK_ENABLED"] = "Automatically assigns a raid icon to the target of your Focus."
L_EN["CHECKBOX_AUTOMARK_CLEAR"] = "Auto-Clear Icon on Target Switch"
L_EN["TOOLTIP_AUTOMARK_CLEAR"] = "Removes the marker from a unit as soon as your Focus changes their target."
L_EN["DROPDOWN_HELPER_ICON"] = "Helper Mark Icon"
L_EN["TOOLTIP_HELPER_ICON"] = "Select the icon used to mark the unit your Focus is attacking."

L_EN["HEADER_AUTOFOCUS_MARK"] = "Auto-Focus on Mark"
L_EN["DESC_AUTOFOCUS_MARK"] = "Automatically sets your Focus frame to any unit you target that has the specified icon. Useful for following a Tank or Raid Leader's marks."
L_EN["CHECKBOX_ENABLE_AUTOFOCUS"] = "Enable Auto-Focus on Mark"
L_EN["TOOLTIP_AUTOFOCUS_ENABLED"] = "Automatically updates your Focus unit when you target a unit with the trigger icon."
L_EN["DROPDOWN_TRIGGER_ICON"] = "Auto-Focus Trigger Icon"
L_EN["TOOLTIP_TRIGGER_ICON"] = "Select the icon that triggers an automatic Focus update."

L_EN["WARNING_ICON_CONFLICT"] = "WARNING: Both features use the same icon. Targeting your Focus's target will cause a targeting loop."

L_EN["ICON_STAR"] = "Star"
L_EN["ICON_CIRCLE"] = "Circle"
L_EN["ICON_DIAMOND"] = "Diamond"
L_EN["ICON_TRIANGLE"] = "Triangle"
L_EN["ICON_MOON"] = "Moon"
L_EN["ICON_SQUARE"] = "Square"
L_EN["ICON_CROSS"] = "Cross"
L_EN["ICON_SKULL"] = "Skull"

L_EN["ON"] = "ON"
L_EN["OFF"] = "OFF"

L_EN["QUARTZ_DETECTED"] = "Quartz detected. Disabling internal Focus Cast Bar."

L_EN["CHECKBOX_SHOW_LEADER"] = "Show Group Leader Icon"
L_EN["CHECKBOX_SHOW_LEADER_TOOLTIP"] = "Displays a crown icon on the frame if the focus unit is the leader of their group."