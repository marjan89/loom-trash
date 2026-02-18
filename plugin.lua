---@type PluginDefinition

-- Helper: Get trash path
local function get_trash_path()
	return os.getenv("HOME") .. "/.Trash/"
end

-- Helper: List trash items
local function list_trash_items()
	local output, code = syntropy.shell("ls -1 " .. get_trash_path())
	if code ~= 0 then
		return {}
	end

	local items = {}
	for line in output:gmatch("[^\n]+") do
		-- Filter out system files
		if line ~= "" and line ~= ".DS_Store" then
			table.insert(items, line)
		end
	end

	return items
end

return {
	metadata = {
		name = "trash",
		version = "1.0.0",
		icon = "",
		description = "Comprehensive trash management plugin for macOS that allows you to safely empty your entire trash directory or selectively browse and delete specific items with complete ease. Features interactive detailed previews showing file size and type information, multi-select support for batch operations, and built-in safety confirmations to prevent accidental data loss.",
		platforms = { "macos" },
	},

	tasks = {
		empty_trash = {
			name = "Empty Trash",
			description = "Permanently delete ALL items in trash",
			execution_confirmation_message = "Are you sure you want to empty the entire trash? This cannot be undone.",

			execute = function()
				local output, code = syntropy.shell("rm -rf " .. get_trash_path() .. "*")
				if code ~= 0 then
					return "Failed to empty trash: " .. output, 1
				end
				return "Trash emptied successfully", 0
			end,
		},

		delete_selected = {
			name = "Delete Selected Items",
			description = "Select specific items to permanently delete from trash",
			mode = "multi",
			execution_confirmation_message = "Are you sure you want to permanently delete:",

			item_sources = {
				files = {
					tag = "t",

					items = function()
						local items = list_trash_items()
						if #items == 0 then
							return { "Trash is empty" }
						end
						return items
					end,

					preview = function(item)
						if item == "Trash is empty" then
							return "Your trash is empty"
						end

						local path = get_trash_path() .. item
						local size_out, _ = syntropy.shell(string.format("du -sh '%s' 2>/dev/null | cut -f1", path))
						local type_out, _ = syntropy.shell(string.format("file -b '%s' 2>/dev/null", path))

						return string.format(
							"File: %s\n\nSize: %s\nType: %s",
							item,
							size_out:gsub("^%s*(.-)%s*$", "%1"),
							type_out:gsub("^%s*(.-)%s*$", "%1")
						)
					end,

					execute = function(items)
						if #items == 1 and items[1] == "Trash is empty" then
							return "Trash is empty - nothing to delete", 0
						end

						local deleted = 0
						local failed = 0

						for _, item in ipairs(items) do
							local path = get_trash_path() .. item
							local _, code = syntropy.shell(string.format("rm -rf '%s'", path))
							if code == 0 then
								deleted = deleted + 1
							else
								failed = failed + 1
							end
						end

						local result = string.format("Permanently deleted %d of %d items", deleted, #items)
						if failed > 0 then
							result = result .. string.format(" (%d failed)", failed)
						end

						return result, failed > 0 and 1 or 0
					end,
				},
			},
		},
	},
}
