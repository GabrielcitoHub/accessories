---@class PartyMember : PartyMember
local PartyMember, super = HookSystem.hookScript(PartyMember)

-- *(Override)* Whenever the partyMember should wear accessories or not, defaults to true
---@return boolean?
function PartyMember:shouldWearAccessories()
end

-- *(Override)* Whenever the partyMember should wear an accessory or not, overriding the display table preference
---@param accessoryId string The id of the accessory to try to wear
---@return boolean?
function PartyMember:shouldWearAccessory(accessoryId)
end

-- *(Override)* Called when a character accessory has successfully spawned in
---@param characterAccessory CharacterAccessory
---@param accessory Accessory
function PartyMember:onAccessoryCreate(characterAccessory, accessory)
end

return PartyMember