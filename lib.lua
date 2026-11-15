local Accessory = {
    paths = {}
}

Accessory.paths["data"] = "data/accessories"

function Accessory:preInit()
    if not Registry.paths["accessories"] then
        Registry.paths["accessories"] = self.paths.data
    end

    ---@type Accessory
    _G.Accessory = libRequire("accessories", "scripts.objects.accessory")
end

function Accessory:hookDarkBadgeMenu()
    if not DarkBadgeMenu then return end
    HookSystem.hook(DarkBadgeMenu, "update", function(orig, menu)
        orig(menu)

        if Kristal.getLibConfig("accessories", "only_update_on_map_spawn") then return end
        if not Input.pressed("confirm") or (menu.state ~= "ALL" and menu.state ~= "EQUIPPED") then return end

        local characters = Game.world:gatherCharacters()
        for i, chara in ipairs(characters) do
            local party = Game:getPartyMember(chara.party)
            if not party then goto continue end

            chara:resetBadgeAccessories()

            local shouldWearAccessories = true
            if party.shouldWearAccessories then
                local shouldWear = party:shouldWearAccessories()
                if shouldWear ~= nil then
                    shouldWearAccessories = shouldWear
                end
            end

            if not shouldWearAccessories then goto continue end

            Game.world:spawnBadgeAccessories(chara, party)

            ::continue::
        end
    end)
end

function Accessory:init()
    self:hookDarkBadgeMenu()
end

function Accessory:onRegistered()
    Registry.initAccessories()
end

function Accessory:unload()
    if Registry.paths["accessories"] == self.paths.data then
        Registry.paths["accessories"] = nil
    end
end

return Accessory