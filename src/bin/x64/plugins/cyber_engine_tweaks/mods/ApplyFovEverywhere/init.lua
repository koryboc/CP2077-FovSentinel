--[[
==============================================
This file is distributed under the MIT License
==============================================

Apply FOV Everywhere - YAML Creator + Debugger

Open the CET overlay to live-toggle the FOV
parameters via `TweakDB:SetFlat` for testing,
then click "Save YAML" to export the current
target values as a TweakXL YAML (overwrites
any existing file).

Live toggles are not persisted across sessions.
The generated YAML must be manually copied to
`r6\tweaks`. After that, this CET mod should
be deleted.

Filename: init.lua
Version: 2026-10-28, 18:05 UTC+01:00 (MEZ)

Copyright (c) 2026, Roy Bock aka koryboc
All rights reserved.
______________________________________________
--]]


--Aliases for commonly used standard library functions to simplify code.
local format, concat, insert, sort, floor, min =
	string.format, table.concat, table.insert, table.sort, math.floor, math.min

---Builds the map of FOV parameters and their target values used by the YAML
---export. The UI iterates the same keys to expose live toggles.
---@return table<string, boolean>|nil # Param → target value, or nil if TweakDB is not ready.
local function collectFovParams()
	local params = {
		["cameraPlaneSettings.weapon.mimicPlayerFov"] = true
	}
	local setList = TweakDB:GetFlat("fppCameraParamSets.setList")
	if type(setList) ~= "table" then return nil end

	--All relevant `fppCameraParamSets` variables and target values.
	local valuePairs = {
		overrideFovSetting = false,
		planeOverrideEnable = false,

		--May be bugged since a recent game version.
		toggleOverrideFovSetting = false
	}
	for _, item in ipairs(setList) do
		for var, value in pairs(valuePairs) do
			params[format("fppCameraParamSets.%s.%s", item, var)] = value
		end
	end
	return params
end

---Ordered pairs iterator (deterministic lexicographic by key).
---@param t table # Table to iterate.
---@return fun(): string?, any # Iterator yielding key-value pairs in sorted order.
local function opairs(t)
	local keys = {}
	for k in pairs(t) do
		keys[#keys + 1] = k
	end
	sort(keys)
	local i = 0
	return function()
		i = i + 1
		local k = keys[i]
		if k ~= nil then
			return k, t[k]
		end
	end
end

---UI state.
local gui = {
	isOverlayOpen = false,
}

---Converts a camelCase identifier into a human-readable title
---(e.g. "mimicPlayerFov" -> "Mimic Player FOV").
---@param s string
---@return string
local function humanize(s)
	local out = s:sub(1, 1):upper() .. s:sub(2):gsub("(%l)(%u)", "%1 %2")
	out = out:gsub("(%f[%w])Fov(%f[%W])", "%1FOV%2")
	return out
end

---Snapshot of the initial TweakDB values, persisted to disk on first launch
---(see `onInit` below). Used by the "Defaults" button to revert changes.
local defaults = {}

---File name of the on-disk defaults snapshot.
local defaultsPath = "defaults.json"

---UI categories. Each entry defines a collapsible section grouping parameters
---by the suffix of their TweakDB key.
local categories = {
	{
		id = "mimicPlayerFov",
		icon = "\u{f0100}",
		alwaysOpen = true,
		match = function(k) return k == "cameraPlaneSettings.weapon.mimicPlayerFov" end,
	},
	{
		id = "overrideFovSetting",
		icon = "\u{f01a4}",
		match = function(k) return k:match("%.overrideFovSetting$") ~= nil end,
	},
	{
		id = "planeOverrideEnable",
		icon = "\u{f02f1}",
		match = function(k) return k:match("%.planeOverrideEnable$") ~= nil end,
	},
	{
		id = "toggleOverrideFovSetting",
		icon = "\u{f0a1a}",
		match = function(k) return k:match("%.toggleOverrideFovSetting$") ~= nil end,
	},
}

---Prints a formatted log message with a standardized prefix and section tag.
---If additional arguments are provided, they are formatted into the message string.
---@param section string # The log section or category label (e.g., "Info", "Warning", "Error").
---@param message string # The log message, optionally containing format specifiers.
---@vararg any # Optional arguments for string formatting.
local function write(section, message, ...)
	if type(section) ~= "string" or type(message) ~= "string" then return end
	print(format("[ApplyFovEverywhere]  [%s]  %s", section, select("#", ...) > 0 and format(message, ...) or message))
end

---Writes the TweakXL YAML for parameters whose current TweakDB value differs
---from the target value. Overwrites any existing file at the target path.
---@return boolean # True on success.
local function saveYaml()
	local path = "ApplyFovEverywhere.yaml"

	local file = io.open(path, "w")
	if not file then
		write("Error", "Failed to open '%s' for writing.", path)
		return false
	end

	local params = collectFovParams()
	if not params then
		file:close()
		write("Error", "TweakDB is not ready — YAML not written.")
		return false
	end

	--Export the current TweakDB values (i.e. whatever the user has toggled in
	--the UI), not the internal target defaults from `collectFovParams`.
	local yaml = {}
	for param in pairs(params) do
		local current = TweakDB:GetFlat(param)
		if type(current) == "boolean" then
			insert(yaml, format("%s: %s", param, tostring(current)))
		end
	end
	sort(yaml)

	file:write(concat(yaml, "\n"))
	file:close()

	write("Info", "YAML saved (%d entries).", #yaml)
	write("Info", "'%s' can be moved to '<GameDir>\\r6\\tweaks', and this entire CET mod can then be safely removed.", path)
	return true
end

--On first launch, snapshot the current TweakDB values so the "Defaults" button
--can always revert to them. If the snapshot file already exists, load it and
--keep whatever was captured previously (never overwrite).
registerForEvent("onInit", function()
	local file = io.open(defaultsPath, "r")
	if file then
		local raw = file:read("*a")
		file:close()
		local ok, decoded = pcall(json.decode, raw)
		if ok and type(decoded) == "table" then
			defaults = decoded
			return
		end
		write("Warning", "Failed to parse '%s'; regenerating snapshot.", defaultsPath)
	end

	local params = collectFovParams()
	if not params then
		write("Error", "TweakDB is not ready — defaults snapshot not written.")
		return
	end
	for k in pairs(params) do
		local v = TweakDB:GetFlat(k)
		if type(v) == "boolean" then defaults[k] = v end
	end

	--Encode first so a failure doesn't leave a truncated file behind.
	local ok, encoded = pcall(json.encode, defaults)
	if not ok then
		write("Error", "Failed to encode defaults: %s", tostring(encoded))
		return
	end

	file = io.open(defaultsPath, "w")
	if not file then
		write("Error", "Failed to write '%s'.", defaultsPath)
		return
	end
	file:write(encoded)
	file:close()
	write("Info", "Defaults snapshot saved to '%s'.", defaultsPath)
end)

--Detects when the CET overlay is opened.
registerForEvent("onOverlayOpen", function()
	gui.isOverlayOpen = true
end)

--Detects when the CET overlay is closed.
registerForEvent("onOverlayClose", function()
	gui.isOverlayOpen = false
end)

--Renders the live-toggle UI while the CET overlay is open.
registerForEvent("onDraw", function()
	if not gui.isOverlayOpen then return end

	local scale = ImGui.GetFontSize() / 18
	local maxW, maxH = GetDisplayResolution()
	maxW, maxH = floor(maxW * 0.8), floor(maxH * 0.8)
	local minW = min(floor(580 * scale), maxW)
	local minH = min(floor(300 * scale), maxH)
	ImGui.SetNextWindowSizeConstraints(minW, minH, minW, maxH)

	if not ImGui.Begin("Apply FOV Everywhere") then return end

	--Export the current target values as a TweakXL YAML (overwrites existing).
	if ImGui.Button("\u{f102e} Save YAML") then
		saveYaml()
	end
	ImGui.Separator()

	local params = collectFovParams()
	if params then
		for _, cat in ipairs(categories) do
			--Gather all params belonging to this category with their current values.
			local group = {}
			local count = 0
			for k in pairs(params) do
				if cat.match(k) then
					local current = TweakDB:GetFlat(k)
					if type(current) == "boolean" then
						group[k] = current
						count = count + 1
					end
				end
			end

			if count > 0 then
				if cat.alwaysOpen then
					ImGui.SetNextItemOpen(true, ImGuiCond.Always)
				else
					ImGui.SetNextItemOpen(true, ImGuiCond.Once)
				end
				local header = format("%s  %s##%s", cat.icon, humanize(cat.id), cat.id)
				if ImGui.CollapsingHeader(header) then
					--Restore the snapshot taken on first sight for each param.
					if ImGui.Button("\u{f099b} Defaults##" .. cat.id) then
						for k in pairs(group) do
							local def = defaults[k]
							if def ~= nil then
								TweakDB:SetFlat(k, def)
								group[k] = def
							end
						end
					end

					--Bulk actions only make sense with more than one entry.
					if count > 1 then
						ImGui.SameLine()
						if ImGui.Button("\u{f012d} Enable all##" .. cat.id) then
							for k in pairs(group) do
								TweakDB:SetFlat(k, true)
								group[k] = true
							end
						end
						ImGui.SameLine()
						if ImGui.Button("\u{f015a} Disable all##" .. cat.id) then
							for k in pairs(group) do
								TweakDB:SetFlat(k, false)
								group[k] = false
							end
						end
					end

					--Individual checkboxes, sorted for stable order.
					for k, value in opairs(group) do
						local recent = ImGui.Checkbox(k, value)
						if recent ~= value then
							TweakDB:SetFlat(k, recent)
						end
					end
				end
			end
		end
	end

	ImGui.End()
end)
