---@class Character : Character
local Character, super = HookSystem.hookScript(Character)

function Character:init(actor, x, y)
    super.init(self, actor, x, y)

    self.accessories = {
        ---@type CharacterAccessory[]
        armor = {},

        ---@type CharacterAccessory[]
        badges = {}
    }
end

function Character:getAccessories()
    return self.accessories
end

function Character:getArmorAccessories()
    return self.accessories.armor
end

function Character:getBadgeAccessories()
    return self.accessories.badges
end

function Character:isWearingArmor(accessory_id)
    local accessories = self:getArmorAccessories()

    local count = 0
    for _, characterAccessory in pairs(accessories) do
        local accessory = characterAccessory:getAccessory()
        if not accessory then goto continue end

        if accessory.id == accessory_id then
            count = count + 1
        end

        ::continue::
    end

    return count > 0, count
end

function Character:isWearingBadge(accessory_id)
    local accessories = self:getBadgeAccessories()

    local count = 0
    for _, characterAccessory in pairs(accessories) do
        local accessory = characterAccessory:getAccessory()
        if not accessory then goto continue end

        if accessory.id == accessory_id then
            count = count + 1
        end

        ::continue::
    end

    return count > 0, count
end

function Character:isWearing(accessory_id)
    local wearingArmor, count = self:isWearingArmor(accessory_id)
    if wearingArmor then
        return wearingArmor, count
    end

    local wearingBadge, count = self:isWearingBadge(accessory_id)
    if wearingBadge then
        return wearingBadge, count
    end

    return false, 0
end

function Character:resetArmorAccessories()
    local accessories = self:getArmorAccessories()

    for i = 1, 2 do
        local accessory = accessories[i]
        if accessory then
            accessory:remove()
        end

        accessories[i] = nil
    end
end

function Character:resetBadgeAccessories()
    local accessories = self:getBadgeAccessories()

    for i, _ in pairs(accessories) do
        local accessory = accessories[i]
        if accessory then
            accessory:remove()
        end
        
        accessories[i] = nil
    end
end

function Character:resetAccessories()
    self:resetArmorAccessories()
    self:resetBadgeAccessories()
end

return Character