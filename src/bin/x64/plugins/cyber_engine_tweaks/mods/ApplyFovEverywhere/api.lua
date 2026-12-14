--[[
==============================================
This file is distributed under the MIT License
==============================================

Standard API Definitions for IntelliSense

All definitions included here are used in the
main code.

These definitions have no functionality. They
are already provided by Lua or CET and exist
only for documentation and coding convenience.

Filename: api.lua
Version: 2026-10-28, 18:05 UTC+01:00 (MEZ)

Copyright (c) 2026, Roy Bock aka koryboc
All rights reserved.
______________________________________________
--]]


---Provides functions to create graphical user interface elements within the Cyber Engine Tweaks overlay.
---@class ImGui
---@field Begin fun(title: string, flags?: integer): boolean # Begins a new ImGui window with optional flags. Must be closed with `ImGui.End()`. Returns true if the window is open and should be rendered.
---@field End fun() # Ends the creation of the current ImGui window. Must always be called after `ImGui.Begin()`.
---@field GetFontSize fun(): number # Returns the height in pixels of the currently used font. Useful for vertical alignment calculations.
---@field SetNextWindowSizeConstraints fun(minWidth: number, minHeight: number, maxWidth?: number, maxHeight?: number) # Sets minimum and optional maximum size constraints for the next window. Must be called before `ImGui.Begin()`.
---@field SetNextItemOpen fun(open: boolean, cond?: integer) # Sets the collapsed/open state of the next tree node or collapsing header. Optional `cond` from `ImGuiCond` controls when the value is applied.
---@field CollapsingHeader fun(label: string, flags?: integer): boolean # Creates a collapsible header that can be opened or closed. Returns true if the header is open.
---@field Separator fun() # Draws a horizontal line to visually separate UI sections.
---@field SameLine fun(offsetX?: number, spacing?: number) # Places the next UI element on the same line. Optionally adds horizontal offset and spacing.
---@field Button fun(label: string, width?: number, height?: number): boolean # Creates a clickable button with optional width and height. Returns true if the button was clicked.
---@field Checkbox fun(label: string, value: boolean): (boolean, boolean) # Creates a toggleable checkbox. Returns `changed` (true if state has changed) and `value` (the new state).
ImGui = ImGui

---Condition flags controlling when state-setter functions like `ImGui.SetNextItemOpen`
---should apply their value.
---@class ImGuiCond
---@field None integer # No condition — behaves like `Always`.
---@field Always integer # Sets the value every frame, overriding any user interaction.
---@field Once integer # Sets the value only once per runtime session.
---@field FirstUseEver integer # Sets the value only if no persisted state exists (e.g., from `imgui.ini`).
---@field Appearing integer # Sets the value when the window or item is appearing after being hidden or inactive.
ImGuiCond = ImGuiCond

---Provides access to game data stored in the database, including camera offsets and various other game settings.
---@class TweakDB
---@field GetFlat fun(self: TweakDB, key: string): any? # Retrieves a value from the database based on the provided key.
---@field SetFlat fun(self: TweakDB, key: string, value: any) # Sets or modifies a value in the database for the specified key.
TweakDB = TweakDB

---Returns the current screen resolution as width and height in pixels.
---@class GetDisplayResolution # Not a class — provided by CET.
---@field GetDisplayResolution fun(): integer, integer # Returns width and height of the active display in pixels.
GetDisplayResolution = GetDisplayResolution

---Allows the registration of functions to be executed when certain game events occur, such as initialization or shutdown.
---@class registerForEvent # Not a class — provided by CET.
---@field registerForEvent fun(eventName: string, callback: fun(...)) # Registers a callback function for a specified event (e.g., `onInit`, `onDraw`, `onOverlayOpen`, `onOverlayClose`).
registerForEvent = registerForEvent

---JSON codec (rxi/json.lua) exposed as a global by CET.
---@class json # Not a class — provided by CET.
---@field encode fun(value: any): string # Serializes a Lua value to a JSON string. Errors on unsupported types, circular references, or sparse/mixed-key tables.
---@field decode fun(source: string): any # Parses a JSON string and returns the resulting Lua value. Errors on invalid JSON.
json = json
