---@class World : World
local World, super = HookSystem.hookScript(World)

---@param chara Character
---@param party PartyMember
---@param id string
---@param actor_id string
function World:tryCreateAccessory(chara, party, id, actor_id)
    local shouldWearAccessory

    if party.shouldWearAccessory then
        shouldWearAccessory = party:shouldWearAccessory(id)
    end

    ---@type Accessory
    local accessory = Registry.getAccessory(id)
    if not accessory then return end

    ---@type Accessory
    local accessoryInstance = accessory()

    local wear = false
    if shouldWearAccessory ~= nil then
        wear = shouldWearAccessory
    else
        wear = accessoryInstance:shouldDisplay(chara.party)
    end

    if not wear then return end

    local actor_id = accessory.actor or actor_id

    ---@type CharacterAccessory
    local characterAccessory = CharacterAccessory(accessoryInstance, actor_id, chara) -- we already have the accessory instance so lets pass it, passing the accessory id here would work too
    if characterAccessory then
        local w, h = chara.actor:getSize()
        characterAccessory:move(w / 2, h / 2)
    end

    return characterAccessory, accessory
end

---@param chara Character
---@param party PartyMember
function World:spawnArmorAccessories(chara, party)
    local equipped = party.equipped
    local armors = equipped.armor

    if not equipped or not armors then return end

    local accessories = chara.accessories

    for i, armor in ipairs(armors) do
        local id = armor.accessory_id or armor.id
        local actor_id = armor.accessory_actor or ("accessory/" .. id)

        local characterAccessory, accessory = self:tryCreateAccessory(chara, party, id, actor_id)
        if not characterAccessory then goto continue end

        if i > 1 then
            characterAccessory.dupe = true
        end

        characterAccessory.dupe_index = i
        accessories.armor[i] = characterAccessory
        
        chara:addChild(characterAccessory)

        if party.onAccessoryCreate then
            party:onAccessoryCreate(characterAccessory, accessory)
        end

        ::continue::
    end
end

---@param chara Character
---@param party PartyMember
function World:spawnBadgeAccessories(chara, party)
    local storage = Game.inventory:getStorage("badges")

    if (not storage) then
        return
    end

    local accessories = chara.accessories

    for i, badge in ipairs(storage) do
        if not badge.equipped then goto continue end

        local id = badge.accessory_id or badge.id
        local actor_id = badge.accessory_actor or ("accessory/" .. id)

        local characterAccessory, accessory = self:tryCreateAccessory(chara, party, id, actor_id)
        if not characterAccessory then goto continue end

        if i > 1 then
            characterAccessory.dupe = true
        end

        characterAccessory.dupe_index = i
        accessories.badges[i] = characterAccessory
        
        chara:addChild(characterAccessory)

        if party.onAccessoryCreate then
            party:onAccessoryCreate(characterAccessory, accessory)
        end

        ::continue::
    end
end

function World:gatherCharacters()
    ---@type Character[]
    local characters = {}

    local player = self.player
    if player then
        table.insert(characters, player)
    end

    local followers = self.followers
    if followers then
        for i, follower in ipairs(followers) do
            table.insert(characters, follower)
        end
    end

    local temp_followers = Game.temp_followers
    if temp_followers then
        for i, temp_follower in ipairs(temp_followers) do
            table.insert(characters, temp_follower)
        end
    end

    return characters
end

function World:spawnAccessories()
    local characters = self:gatherCharacters()
    for i, chara in ipairs(characters) do
        local party = Game:getPartyMember(chara.party)
        if not party then goto continue end

        chara:resetAccessories()

        local shouldWearAccessories = true
        if party.shouldWearAccessories then
            local shouldWear = party:shouldWearAccessories()
            if shouldWear ~= nil then
                shouldWearAccessories = shouldWear
            end
        end

        if not shouldWearAccessories then goto continue end

        self:spawnArmorAccessories(chara, party)
        self:spawnBadgeAccessories(chara, party)

        ::continue::
    end
end

--- Spawns characters in the world for the current party
---@param marker?   string|KristalObjectRef|Position                            The marker or coordinates to spawn the player at
---@param party?    (PartyMember|string)[]                                      A table of party members to spawn (Defaults to [`Game.party`](lua://Game.party))
---@param extra?    (Follower|Actor|string|[Follower|Actor|string,integer])[]   Additional followers to add that are not in the party (defaults to [`Game.temp_followers`](lua://Game.temp_followers))
---@param facing?   FacingDirection                                             The direction the party should be facing when they spawn
function World:spawnParty(marker, party, extra, facing)
    super.spawnParty(self, marker, party, extra, facing)

    if Registry.paths and Registry.paths["accessories"] and Registry.accessories then
        self:spawnAccessories()
    else
        self.timer:afterCond(function ()
            return Registry.paths ~= nil and Registry.paths["accessories"] ~= nil and Registry.accessories ~= nil
        end, function ()
            self:spawnAccessories()
        end)
    end
end

return World