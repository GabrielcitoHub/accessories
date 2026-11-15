---@class Accessory : Class
---
---@field display_in string
---
---@field display table<string, boolean>
---
---@field back string
---
---@field offset table<number, number>
---@field offsets table<string, table<number, number>>
---
---@field actor string
---
---
---@field getBack fun(self : Accessory) : FacingDirection
---@field setBack fun(self : Accessory, dir : FacingDirection)
---@field shouldDisplay fun(self : Accessory, id : string) : boolean

---@overload fun(...) : Accessory
local Accessory = Class()

function Accessory:init()
    -- Where this accessory can be displayed (world, battle, all, or none)
    self.display_in = "all"

    -- Display characters (false by default)
    self.display = {}

    -- If chara is facing this way, move the accesory back
    ---@type FacingDirection
    self.back = "down"
end

---@return FacingDirection
function Accessory:getBack()
    return self.back
end

---@param dir FacingDirection
function Accessory:setBack(dir)
    self.back = dir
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