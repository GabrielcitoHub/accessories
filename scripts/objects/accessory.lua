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

    -- Wheter to offset the accessory by bump amount or not
    self.should_bump = true

    -- Move accessory {x, y} pixels when facing this way
    self.bump = {
        ["up"]    = {0, 1},
        ["down"]  = {0, 1},
        ["left"]  = {0, 1},
        ["right"] = {0, 1}
    }

    -- Bump multiplier
    self.bumpscosity = 1

    -- Frames to bump the accessory at
    self.bumpFrames = {
        [2] = true,
        [4] = true
    }

    -- Wheter to sync this accessory's sprite frame with the current chara's frame (you probably shouln't use this)
    self.sync = false
end

---@return FacingDirection
function Accessory:getBack()
    return self.back
end

function Accessory:shouldBump()
    return self.should_bump
end

function Accessory:getBump()
    return self.bump
end

function Accessory:getBumpscosity()
    return self.bumpscosity
end

function Accessory:getBumpFrames()
    return self.bumpFrames
end

function Accessory:getSync()
    return self.sync
end

---@param dir FacingDirection
function Accessory:setBack(dir)
    self.back = dir
end

---@param shouldBump boolean
function Accessory:setShouldBump(shouldBump)
    self.should_bump = shouldBump
end

---@param bump table<string, table<number, number>>
function Accessory:setBump(bump)
    self.bump = bump
end

---@param bumpscosity number
function Accessory:setBumpscosity(bumpscosity)
    self.bumpscosity = bumpscosity
end

---@param bumpFrames table<integer, boolean>
function Accessory:setBumpFrames(bumpFrames)
    self.bumpFrames = bumpFrames
end

---@param sync boolean
function Accessory:setSync(sync)
    self.sync = sync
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