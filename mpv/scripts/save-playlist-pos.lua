mp.register_event("shutdown", function()
    local pos = mp.get_property_number("playlist-pos")
    local path = (os.getenv("TEMP") or os.getenv("TMP")) .. "\\mpv-playlist-pos.txt"
    local f = io.open(path, "w")
    if f then
        f:write(tostring(math.floor(pos)))
        f:close()
    end
end)
