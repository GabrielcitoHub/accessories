local Accessory = {}

function Accessory:preInit()
    if not Registry.paths["accessories"] then
        Registry.paths["accessories"] = "data/accessories"
    end

    ---@type Accessory
    _G.Accessory = libRequire("accessories", "scripts.objects.accessory")
end

function Accessory:init()
end

function Accessory:onRegistered()
    Registry.initAccessories()
end

function Accessory:unload()
    if Registry.paths["accessories"] then
        Registry.paths["accessories"] = nil
    end
end

return Accessory