---@class AccessoryRegistry : Registry
---@class Registry : AccessoryRegistry
local AccessoryRegistry, super = HookSystem.hookScript(Registry)
---@class Registry : Registry
local self = Registry

---@param id string
---@return Accessory?
function AccessoryRegistry.getAccessory(id)
    return self.accessories[id]
end

---@param id string
---@param ... any
---@return Accessory
function AccessoryRegistry.createAccessory(id, ...)
    if self.accessories[id] then
        return self.accessories[id](...)
    else
        error("Attempt to create non existent accessory \"" .. tostring(id) .. "\"")
    end
end

---@param id string
---@param class Accessory
function AccessoryRegistry.registerAccessory(id, class)
    self.accessories[id] = class
end

function AccessoryRegistry.initAccessories()
    self.accessories = {}

    for _, path, accessory in self.iterScripts(Registry.paths["accessories"]) do
        assert(accessory ~= nil, '"accessories/' .. path .. '.lua" does not return value')
        accessory.id = accessory.id or path
        self.registerAccessory(accessory.id, accessory)
    end

    Kristal.callEvent(KRISTAL_EVENT.onRegisterAccessories)
end

return AccessoryRegistry