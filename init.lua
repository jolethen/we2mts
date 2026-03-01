local we_folder = minetest.get_worldpath() .. "/schems/"

minetest.register_chatcommand("convert_we_big", {
    params = "<input.we> <output.mts>",
    description = "Convert .we to .mts (in-memory)",
    privs = {server = true},
    func = function(name, param)

        local input, output = param:match("^(%S+)%s+(%S+)$")
        if not input or not output then
            return false, "Usage: /convert_we_big file.we file.mts"
        end

        local filepath = we_folder .. input
        local file = io.open(filepath, "r")
        if not file then
            return false, "File not found: " .. filepath
        end

        local content = file:read("*all")
        file:close()

        -- THIS is correct for your file
        local schematic = minetest.deserialize(content)
        if not schematic then
            return false, "Failed to deserialize .we file"
        end

        if not schematic.size or not schematic.data then
            return false, "Invalid schematic structure"
        end

        local output_path = we_folder .. output

        local ok = minetest.serialize_schematic(
            schematic,
            "mts",
            output_path
        )

        if not ok then
            return false, "Failed to write .mts"
        end

        return true, "Conversion successful: " .. output
    end
})
