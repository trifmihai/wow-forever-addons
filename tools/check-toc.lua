-- Checks that each .toc file matches its folder and lists exactly the Lua files there.
local problems = 0
local function problem(...)
    problems = problems + 1
    print(string.format(...))
end

for _, group in ipairs({ "addons", "boilerplate" }) do
    for path in io.popen("find " .. group .. " -mindepth 1 -maxdepth 1 -type d"):lines() do
        local name = path:match("[^/]+$")
        local toc = io.open(path .. "/" .. name .. ".toc")
        if not toc then
            problem("%s has no %s.toc", path, name)
        else
            local fields, listed = {}, {}
            for line in toc:lines() do
                local key, value = line:match("^## ([%w%-]+): (.+)$")
                if key then
                    fields[key] = value
                elseif line:match("%S") and not line:match("^#") then
                    listed[line] = true
                    local file = io.open(path .. "/" .. line)
                    if file then file:close() else problem("%s lists a missing file: %s", name, line) end
                end
            end
            toc:close()
            for _, key in ipairs({ "Interface", "Title", "Notes", "Version" }) do
                if not fields[key] then problem("%s has no %s", name, key) end
            end
            for number in (fields.Interface or ""):gmatch("%d+") do
                if not number:match("^16%d%d%d$") then problem("%s: %s is not a Forever version", name, number) end
            end
            for file in io.popen("find " .. path .. " -name '*.lua'"):lines() do
                local relative = file:sub(#path + 2)
                if not listed[relative] then problem("%s does not list %s", name, relative) end
            end
        end
    end
end

print(problems == 0 and "toc files ok" or problems .. " problems")
os.exit(problems == 0 and 0 or 1)
