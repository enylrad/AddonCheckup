--[[----------------------------------------------------------------------------
    AddonCheckup - Groups
    Joins addons by family or by creator, to see what they cost all together.
------------------------------------------------------------------------------]]

local _, ns = ...
local Filter, History = ns.Filter, ns.History

local Groups = {
    NONE = "NONE",
    FAMILY = "family", -- these two are the field of an addon that says its group: see Report:Describe
    CREATOR = "creator",
}
ns.Groups = Groups

--- A family of one is that addon, without a group around it. A creator is always a group, also with a single addon.
local function Close(group, kind)
    if kind == Groups.FAMILY and #group.addons == 1 then
        return group.addons[1]
    end
    local sum = Filter:Sum(group.addons)
    group.freeze, group.load, group.memory = sum.freeze, sum.load, sum.memory
    group.logins = History:Join(group.addons)
    group.score = History:Rate(History:GetUsual(group))
    return group
end

--- @param addons table[] described and with their scores
--- @param kind string Groups.NONE, Groups.FAMILY or Groups.CREATOR
--- @return table[] entries addons, and groups: like an addon, with its `addons` inside and the logins of all together
function Groups:Build(addons, kind)
    if kind == self.NONE then
        return addons
    end
    local entries, byName = {}, {}
    for _, addon in ipairs(addons) do
        local name = addon[kind]
        if not byName[name] then
            byName[name] = { name = name, addons = {} }
            entries[#entries + 1] = byName[name]
        end
        table.insert(byName[name].addons, addon)
    end
    for i, group in ipairs(entries) do
        entries[i] = Close(group, kind)
    end
    return entries
end
