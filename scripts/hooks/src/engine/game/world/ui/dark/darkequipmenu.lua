---@class DarkEquipMenu : DarkEquipMenu
---@overload fun(...) : DarkEquipMenu
local DarkEquipMenu, super = HookSystem.hookScript(DarkEquipMenu)

function DarkEquipMenu:updateDescription()
    super.updateDescription(self)

    if Kristal.getLibConfig("accessories", "only_update_on_map_spawn") then return end
    if not Input.pressed("confirm") or self.state ~= "SLOTS" then return end

    local party = self.party:getSelected()
    local chara = Game.world:getCharacter(party.id)
    
    chara:resetArmorAccessories()
    Game.world:spawnArmorAccessories(chara, party)
end

return DarkEquipMenu