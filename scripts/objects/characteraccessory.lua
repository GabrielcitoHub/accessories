---@class CharacterAccessory : Object
---@overload fun(accessory: string|Accessory, actor: string|Actor, chara: string|Character, x?: number, y?: number) : Accessory
---@field unique_id string?
---@field object_id string?
local CharacterAccessory, super = Class(Object, "CharacterAccessory")

function CharacterAccessory:init(accessory, actor, chara, x, y)
    if type(accessory) == "string" then
        accessory = Registry.createAccessory(accessory)
    end

    if type(actor) == "string" then
        actor = Registry.createActor(actor)
        self.owns_actor = true
    end

    if type(chara) == "string" then
        chara = Game.world:getCharacter(chara)
    end

    super.init(self, x, y, actor:getSize())

    -- The party member id represented inside this accessory
    self.party = chara and chara.party

    self.facing = "down"

    self:setAccessory(accessory)
    self:setChara(chara)
    self:setActor(actor)

    self:setOrigin(0.5, 0.5)

    self.spin_timer = 0
    self.spin_speed = 0

    if chara then
        local party = Game:getPartyMember(chara.party)
        self.color = party.color
    end

    self.dupe = false
    self.dupe_index = 0
end

function CharacterAccessory:getAccessory()
    return self.accessory
end

function CharacterAccessory:getDebugInfo()
    local info = super.getDebugInfo(self)

    table.insert(info, "Actor: " .. self.actor.id)

    if self.party then
        table.insert(info, "Party Member: " .. self.party)
    end

    return info
end

function CharacterAccessory:onAdd(parent)
    if parent:includes(World) then
        ---@diagnostic disable-next-line: assign-type-mismatch
        local world = parent ---@type World
        self.world = world
    end
end

function CharacterAccessory:getUniqueID()
    if self.unique_id then
        return self.unique_id
    else
        return (self.world or Game.world).map:getUniqueID() .. "#" .. self.object_id
    end
end

function CharacterAccessory:setFlag(flag, value)
    local uid = self:getUniqueID()
    Game:setFlag(uid .. ":" .. flag, value)
end

function CharacterAccessory:getFlag(flag, default)
    local uid = self:getUniqueID()
    return Game:getFlag(uid .. ":" .. flag, default)
end

function CharacterAccessory:getPartyMember()
    if self.party then
        return Game:getPartyMember(self.party)
    end

    for _, party in pairs(Game.party_data) do
        local actor = party:getActor()
        if actor and actor.id == self.actor.id then
            return party
        end
    end
end

function CharacterAccessory:getCharaFacing()
    return self.chara.facing
end

function CharacterAccessory:getBack()
    return self.accessory:getBack()
end

function CharacterAccessory:getCharaLayer()
    return self.chara.layer
end

function CharacterAccessory:setAccessory(accessory)
    if type(accessory) == "string" then
        accessory = Registry.createAccessory(accessory)
    end

    self.accessory = accessory
end

function CharacterAccessory:setChara(chara)
    if type(chara) == "string" then
        chara = Game.world:getCharacter(chara)
    end

    self.chara = chara
end

function CharacterAccessory:setActor(actor)
    if type(actor) == "string" then
        actor = Registry.createActor(actor)
    end

    self.actor = actor

    self.width = actor:getWidth()
    self.height = actor:getHeight()

    if self.sprite then
        self.sprite:remove()
    end
    
    if self.chara then
        local actor_path = self.actor.path

        self.actor.accessory_path = actor_path
        self.actor.path = self.chara.actor.path .. "/" .. self.actor.path

        function self.actor:onSpriteInit(sprite)
            sprite.accessory_path = actor_path

            ---@param name string  The relative path of the sprite to get the full path of.
            function sprite:getPath(name)
                local path
                if self.path ~= "" and name ~= "" then
                    path = self.path .. "/" .. name
                else
                    path = self.path .. name
                end
                
                if Assets.getFramesOrTexture(path) or not self.accessory_path then
                    return path
                else
                    local accessoryPath
                    if self.accessory_path ~= "" and name ~= "" then
                        accessoryPath = self.accessory_path .. "/" .. name
                    else
                        accessoryPath = self.accessory_path .. name
                    end

                    return accessoryPath
                end
            end
        end

        self.sprite = self.actor:createSprite()
    end

    self.sprite:setFacing(self:getFacing())
    self.sprite.inherit_color = true
    self:addChild(self.sprite)
end

--- Gets the character's current facing direction.
---@return FacingDirection
function CharacterAccessory:getFacing()
    return self.facing
end

--- Makes the character face in the direction specified by `dir`.
---@param dir FacingDirection The direction the character should face. Must be "up", "down", "left", or "right".
function CharacterAccessory:setFacing(dir)
    self.facing = dir
    self.sprite:setFacing(dir)
end

function CharacterAccessory:faceTowards(target)
    self:setFacing(Utils.facingFromAngle(MathUtils.angle(self.x, self.y, target.x, target.y)))
end

function CharacterAccessory:facePlayer()
    if Game.world and Game.world.player then
        self:faceTowards(Game.world.player)
    end
end

function CharacterAccessory:shakeSelf(x, y, friction, delay)
    super.shake(self, x, y, friction, delay)
end

function CharacterAccessory:stopShakeSelf()
    super.stopShake(self)
end

function CharacterAccessory:shake(x, y, friction, delay)
    if self.sprite then
        self.sprite:shake(x, y, friction, delay)
    else
        self:shakeSelf(x, y, friction, delay)
    end
end

function CharacterAccessory:stopShake()
    if self.sprite then
        self.sprite:stopShake()
    else
        self:stopShakeSelf()
    end
end

function CharacterAccessory:flash(sprite, offset_x, offset_y, layer)
    local sprite_to_use = sprite or self.sprite
    return sprite_to_use:flash(offset_x, offset_y, layer)
end

function CharacterAccessory:setSprite(sprite)
    self.sprite:setSprite(sprite)
end

function CharacterAccessory:setCustomSprite(sprite, ox, oy)
    self.sprite:setCustomSprite(sprite, ox, oy)
end

function CharacterAccessory:setWalkSprite(sprite)
    self.sprite:setWalkSprite(sprite)
end

--- Resets the character's accessory to their default animation or sprite.
function CharacterAccessory:resetSprite()
    self.sprite:resetSprite()
end

function CharacterAccessory:setAnimation(animation, after)
    self.sprite:setAnimation(animation, after)
end

function CharacterAccessory:play(speed, loop, reset, on_finished)
    self.sprite:play(speed, loop, function(sprite) ---@param sprite ActorSprite
        if reset then sprite:resetSprite() end
        if on_finished then on_finished(sprite) end
    end)
end

function CharacterAccessory:updateSpin()
    if (self.spin_speed ~= 0) then
        self.spin_timer = self.spin_timer + (1 / self.spin_speed) * DTMULT
        local facing = self:getFacing()

        if (self.spin_timer >= 1) then
            if (facing == "down") then
                self:setFacing("left")
            elseif (facing == "left") then
                self:setFacing("up")
            elseif (facing == "up") then
                self:setFacing("right")
            elseif (facing == "right") then
                self:setFacing("down")
            end

            self.spin_timer = 0
        end
        if (self.spin_timer <= -1) then
            if (facing == "down") then
                self:setFacing("right")
            elseif (facing == "left") then
                self:setFacing("down")
            elseif (facing == "up") then
                self:setFacing("left")
            elseif (facing == "right") then
                self:setFacing("up")
            end

            self.spin_timer = 0
        end
    else
        self.spin_timer = 0
    end
end

function CharacterAccessory:updateSprite()
    local chara = self.chara
    if not chara then return end

    self:setFacing(chara:getFacing())

    local offset
    for _, sprite in ipairs(self.sprite.sprite_options) do
        if self.sprite.actor:hasOffset(sprite) then
            offset = { self.sprite.actor:getOffset(sprite) }
            break
        end
    end

    if offset then
        self.sprite.force_offset = offset
    end

    local accessory = self:getAccessory()
    
    local unsyncable = false
    local sync
    if not accessory then
        unsyncable = true
    else
        sync = accessory:getSync()
    end
    
    self.sprite.walk_speed = chara.sprite.walk_speed

    if unsyncable or not sync then
        self.sprite.walking = chara.sprite.walking
    else
        self.sprite:setFrame(chara.sprite.frame)
        self.sprite.walking = false
    end
end

function CharacterAccessory:updateBump()
    local accessory = self:getAccessory()
    if not accessory then return end

    local shouldBump = accessory:shouldBump()
    if not shouldBump then return end

    local bump = accessory:getBump()
    if not bump then return end

    local facing = self:getCharaFacing()
    local currentBump = bump[facing]

    local bumpscosity = accessory:getBumpscosity()
    local x, y = currentBump[1], currentBump[2]
    x = x * bumpscosity
    y = y * bumpscosity

    local sprite = self.chara.sprite
    local offset = sprite.force_offset or {0, 0}

    local bumpFrames = accessory:getBumpFrames()
    if bumpFrames then
        local frame = sprite.frame
        if bumpFrames[frame] then
            offset[1] = offset[1] + x
            offset[2] = offset[2] + y
        end
    else
        offset[1] = offset[1] + x
        offset[2] = offset[2] + y
    end

    self.sprite.force_offset = offset
end

function CharacterAccessory:updateLayer()
    local facing = self:getCharaFacing()
    local back = self:getBack() or "down"
    local layer = self:getCharaLayer()
    if facing == back then
        self:setLayer(layer - 1)
    else
        self:setLayer(layer)
    end
end

function CharacterAccessory:updateDupe()
    local dupe = self.dupe
    if not dupe then return end

    local dupe_index = self.dupe_index
    if dupe_index == 2 then
        local facing = self:getFacing()
        if facing == "up" or facing == "down" then
            self.sprite.flip_x = true
        else
            self.sprite.flip_x = false
        end
    end
end

function CharacterAccessory:updateBumpscosity()
    local bumpscosity = accessory:getBumpscosity()
    if not bumpscosity then return end

    local success = MathUtils.random(1, 999999999)
    if success ~= 1 then return end

    print("Coding is like trying out new outfits, you never get what you want, but if you keep looking around you will eventually find something that fits you :D!")
end

function CharacterAccessory:updateActor()
    if not self.owns_actor then return end

    self.actor:onWorldUpdate(self)
end

function CharacterAccessory:update()
    self:updateActor()

    self:updateSpin()
    self:updateSprite()
    self:updateBump()
    self:updateLayer()
    self:updateDupe()
    self:updateBumpscosity()

    super.update(self)
end

--- Makes the character accessory start spinning.
---@param speed number  The spin speed to set on the character accessory. Negative numbers = anticlockwise, positive numbers = clockwise. Higher value = slower spin.
function CharacterAccessory:spin(speed)
    self.spin_speed = speed
end

function CharacterAccessory:draw()
    super.draw(self)

    if DEBUG_RENDER then
        local r, g, b, a = love.graphics.getColor()
        love.graphics.setColor(r * 0.8, g * 0.8, b * 0.8, 0.6)

        local x, y = self.sprite:getPosition()
        local w, h = self.sprite:getSize()
        love.graphics.rectangle("line", x, y, w, h)
    end
    
    if not self.owns_actor then return end
    self.actor:onWorldDraw(self)
end

---@param encounter Encounter
---@param battler Battler
function CharacterAccessory:onReturnFromBattle(encounter, battler) end

return CharacterAccessory