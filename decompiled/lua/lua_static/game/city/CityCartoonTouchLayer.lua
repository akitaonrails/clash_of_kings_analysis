local CityCartoonTouchLayer = class("CityCartoonTouchLayer", cc.Layer)

--位置对应时间
local posMap = {}
--显示队列
local cQueue = {}
--位置对应spine
local cMap = {}

function CityCartoonTouchLayer:create(size)
    local layer = CityCartoonTouchLayer.new()
    if layer:initLayer(size) then return layer end
end 

function CityCartoonTouchLayer:ctor()
    self.limit = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "diy_balloon", "k1")
    self.duration = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "diy_balloon", "k2")
    self.switch = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "diy_balloon", "k3")
    self.id = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "diy_balloon", "k4")
end

function CityCartoonTouchLayer:initLayer(size)
    if self.limit == "" then return false end
    if self.duration == "" then return false end
    if self.switch == "" then return false end
    if self.id == "" then return false end 

    if CCCommonUtilsForLua:isFunOpenByKey(self.switch) == false then return false end

    local dynRes = CCCommonUtilsForLua:call("getPropByIdGroup", "city_cartoon", self.id, "pack")
    if dynRes == "" then return false end
    if DynamicResourceController2:call("checkDynamicResource", dynRes) == false then return false end
    self.ani = CCCommonUtilsForLua:call("getPropByIdGroup", "city_cartoon", self.id, "ani")
    if self.ani == "" then return false end

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setContentSize(size)
    self:setLocalZOrder(3000)
    self:setSwallowsTouches(false)

    self:refreshLayer()

    return true
end

function CityCartoonTouchLayer:refreshLayer()
    self:checkQueue()
    
    local now = GlobalData:call("getTimeStamp")
    for _, pk in ipairs(cQueue) do
        self:createCartoon(pk, posMap[pk] - now)
    end

    self:resetZorder()
end

function CityCartoonTouchLayer:createCartoon(pk, duration, append)
    local aniObj = Drequire("game.avatar.AvatarFaceShowView").new(self.ani)
    local delay = cc.DelayTime:create(duration)
    local removeSelf = function() 
        aniObj:removeFromParent() 
        cMap[pk] = nil
    end
    local func = cc.CallFunc:create(removeSelf)
    local seq = cc.Sequence:create(delay, func)
    aniObj:runAction(seq)
    self:addChild(aniObj)

    cMap[pk] = aniObj

    local pos = splitString(pk, ";")
    if #pos == 2 then
        aniObj:setPosition(atoi(pos[1]), atoi(pos[2]))
    end
    
    if append then
        if #cQueue >= atoi(self.limit) then
            local front = table.remove(cQueue, 1)
            if cMap[front] then
                cMap[front]:removeFromParent()
            end
        end
        table.insert(cQueue, pk)
    end
end

function CityCartoonTouchLayer:checkQueue()
    local temp = {}
    local now = GlobalData:call("getTimeStamp")
    for _, key in ipairs(cQueue) do
        if now < posMap[key] then
            table.insert(temp, key)
        end
    end
    cQueue = temp
end

function CityCartoonTouchLayer:resetZorder()
    local children = self:getChildren()
    local childrenCount = self:getChildrenCount()
    if childrenCount > 0 then
        local function sort(ballon1, ballon2)
            if ballon1 and ballon2 then
                return ballon2:getPositionY() < ballon1:getPositionY()
            else
                return true
            end
        end
        table.sort(children, sort)

        for index, ballon in ipairs(children) do
            ballon:setZOrder(index)
        end
    end
end

function CityCartoonTouchLayer:onEnter()

end

function CityCartoonTouchLayer:onExit()

end

function CityCartoonTouchLayer:onTouchBegan(x, y)
    if UserSettingController.getUserSettingByKey("setkey_balloon_click") == false then return false end
    self.touchPoint = ccp(x, y)
    return true
end

function CityCartoonTouchLayer:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    local pos = self:convertToNodeSpace(ccp(x, y))

    local pk = pos.x .. ";" .. pos.y
    local now = GlobalData:call("getTimeStamp")
    local append = true
    --已经存在并且未过期的点不追加
    if posMap[pk] and posMap[pk] > now then append = false end

    self:checkQueue()

    if append then 
        posMap[pk] = now + atoi(self.duration)
        self:createCartoon(pk, posMap[pk] - now, true) 
        self:resetZorder()
    end
end

return CityCartoonTouchLayer