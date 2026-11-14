---@class Accessory : Class
---
---@field display_in string
---
---@field display table<string, boolean>
---
---@field offset table<number, number>
---@field offsets table<string, table<number, number>>
---
---@field actor string
---
---
---@field shouldDisplay fun(self : Accessory, id : string) : boolean

---@overload fun(...) : Accessory
local Accessory = Class()

function Accessory:init()
    -- Where this accessory can be displayed (world, battle, all, or none)
    self.display_in = "all"

    -- Display characters (false by default)
    self.display = {}
end

---@param id string
---@return boolean
function Accessory:shouldDisplay(id)
    return (self.display[id] ~= nil and self.display[id]) or false
end

---@return string
function Accessory:getTypeName()
    return "ACCESSORY"
end

return Accessory