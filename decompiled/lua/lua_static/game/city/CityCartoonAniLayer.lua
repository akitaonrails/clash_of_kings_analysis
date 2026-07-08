local CityCartoonAniLayer =
    class(
    "CityCartoonAniLayer",
    function()
        return cc.Layer:create()
    end
)
CityCartoonAniLayer.__index = CityCartoonAniLayer

function CityCartoonAniLayer:create(viewSize)
    local view = CityCartoonAniLayer.new()
    if view:initView(viewSize) then
        return view
    end
    return nil
end

function CityCartoonAniLayer:ctor()
end

function CityCartoonAniLayer:initView(viewSize)
    if not self:isOpen() or not self:loadConfig() then
        return false
    end

    -- self:setLocalZOrder(3000)
    self:setContentSize(viewSize)

    registerNodeEventHandler(self)

    XEvtTimer:on(
        "CityCartoonAniLayer:refreshView",
        function(id)
            self:refreshView(id)
        end
    )

    self:refreshView()

    if self:getDebugTouchConfig() then
        self:initTouch()
    end
    return true
end

function CityCartoonAniLayer:onCleanup()
    XEvtTimer:off("CityCartoonAniLayer:refreshView")
end

function CityCartoonAniLayer:initTouch()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function CityCartoonAniLayer:loadConfig()
    self.isTestServer = false
    local serverType = tonumber(GlobalData:call("shared"):getProperty("serverType"))
    if serverType then
        self.isTestServer =
            (serverType == ServerType.SERVER_TEST or serverType == ServerType.SERVER_INNER_TEST) -- 测试服 -- 内网测试服
    end

    local groupObject = CCCommonUtilsForLua:getGroupByKey("city_cartoon")
    -- LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", "city_cartoon")

    -- groupObject = {
    --     ["111"] = {
    --         id = "111",
    --         pack = "CityBalloon_face",
    --         ani = "CityBalloon_face",
    --         debug = "1",
    --         pos_huaxia = "133,145|294,333|312,456",
    --         interval = "1-3",
    --         aniRange = "fireworks_5year_ani_1|fireworks_5year_ani_2|fireworks_5year_ani_3|fireworks_5year_ani_4|fireworks_5year_ani_5|fireworks_5year_ani_6"
    --     }
    -- }
    if not groupObject or table_is_empty(groupObject) then
        return false
    end
    local group = {}
    for k, v in pairs(groupObject) do
        table.insert(group, v)
    end

    table.sort(
        group,
        function(a, b)
            return (tonumber(a.order) or 0) < (tonumber(b.order) or 0)
        end
    )
    self.config = {}
    for k, v in ipairs(group) do
        local one = {
            id = v.id,
            pack = v.pack,
            ani = v.ani,
            debug = tonumber(v.debug),
            order = tonumber(v.order) or 0,
            castleLv = tonumber(v.castleLv) or 0
        }
        -- 打开下面几行代码,可以测试显示气球坐标。
        -- if one.ani == "CityBalloon_face" then
        --     one.debug = 1
        -- end

        if v.interval and #v.interval > 0 then
            local arr = string.split(v.interval, "-")
            if #arr == 2 then
                one.intervals = {
                    tonumber(arr[1]) or 0,
                    tonumber(arr[2]) or 0
                }
            end
        end

        if v.aniRange and #v.aniRange > 0 then
            local arr = string.split(v.aniRange, "|")
            one.aniGroup = arr
        end

        local posStr = ""
        local _raceType = CCCommonUtilsForLua:call("RACETYPE")
        if _raceType == RACE_TYPE_LONG_YI then
            posStr = v.pos_longyi
        elseif _raceType == RACE_TYPE_WEI_JING then
            posStr = v.pos_weijing
        elseif _raceType == RACE_TYPE_DA_HE then
            posStr = v.pos_dahe
        elseif _raceType == RACE_TYPE_HUA_XIA then
            posStr = v.pos_huaxia
        end
        one.posArr = {}
        if posStr and #posStr > 0 then
            local arr = string.split(posStr, "|")
            if #arr > 0 and #arr[1] > 0 then
                for k, v in ipairs(arr) do
                    local arr2 = string.split(v, ",")
                    if #arr2 == 2 then
                        table.insert(one.posArr, ccp(tonumber(arr2[1]), tonumber(arr2[2])))
                    end
                end
            end
        end

        CCLoadSprite:call("loadDynamicResourceByName", one.pack)

        if not self.debugTouchConfig and one.debug == 1 then
            self.debugTouchConfig = one
        end

        table.insert(self.config, one)
    end

    return true
end

function CityCartoonAniLayer:refreshView(id)
    for k, v in ipairs(self.config) do
        if not id or id == v.id then
            self:refreshViewOneConfig(v)
        end
    end
end

function CityCartoonAniLayer:refreshViewOneConfig(config)
    if not self.typeNodes then
        self.typeNodes = {}
    end
    if config.castleLv then
        local mlv = FunBuildController:call("getMainCityLv")
        if tonumber(mlv) < tonumber(config.castleLv) then
            return
        end
    end
    if DynamicResourceController2:call("checkDynamicResource", config.pack) then
        if self.typeNodes[config.id] then
            self.typeNodes[config.id]:removeAllChildren()
        else
            self.typeNodes[config.id] = cc.Node:create()
            self.typeNodes[config.id]:setLocalZOrder(tonumber(config.order) or 0)
            self:addChild(self.typeNodes[config.id])
        end
        for k, v in ipairs(config.posArr or {}) do
            local node = self:createAni(config, v)
            self.typeNodes[config.id]:addChild(node)
        end
    end
end

function CityCartoonAniLayer:createAni(config, pos)
    local node = cc.Node:create()
    node:setPosition(pos)

    if config.intervals and #config.intervals >= 2 and config.intervals[1] < config.intervals[2] and config.intervals[2] > 0
        or config.aniGroup and #config.aniGroup > 0 then
        local function runAni()
            local ani = config.ani

            if config.aniGroup and #config.aniGroup > 0 then
                local idx = math.random(#config.aniGroup)
                ani = config.aniGroup[idx]
            end

            -- Dprint("CityCartoonAniLayer:ani=" .. ani)
            -- local aniObj = Drequire("game.avatar.AvatarFaceShowView").new(ani)
            local aniObj = AvatarController:getInstance():createNodeByAvatarConfig(ani)
            if aniObj and aniObj.animationObj then
                -- Dprint("CityCartoonAniLayer:ani111=" .. ani)
                node:addChild(aniObj)
                aniObj:setTag(1)
                aniObj.animationObj:registerSpineEventHandler(
                    function()
                        node:removeChild(aniObj)
                        local interval = 0
                        if config.intervals and #config.intervals >= 2 then
                            interval = config.intervals[1] + math.random() * (config.intervals[2] - config.intervals[1])
                            if interval < 0 then
                                interval = 0
                            end
                        end

                        local delayAction = cc.DelayTime:create(interval)
                        local restartAction =
                            cc.CallFunc:create(
                            function()
                                runAni()
                            end
                        )
                        node:runAction(cc.Sequence:create(delayAction, restartAction))
                    end,
                    spEventType.SP_ANIMATION_COMPLETE
                )
            end
        end
        runAni()
    else
        local aniObj = Drequire("game.avatar.AvatarFaceShowView").new(config.ani)
        node:addChild(aniObj)
        aniObj:setTag(1)
    end

    local debugConfig = self:getDebugTouchConfig()
    if debugConfig and debugConfig.id == config.id then
        local label0 =
            CCLabelIF:call("create1", "(" .. string.format("%.0f", pos.x) .. "," .. string.format("%.0f", pos.y) .. ")")
        label0:call("setFontSize", 20)
        label0:call("setColor", cc.c3b(236, 220, 170))
        label0:setPositionY(-35)
        node:addChild(label0)
        label0:setTag(2)
    end
    return node
end

function CityCartoonAniLayer:isOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("is_city_cartoon_open")
end

function CityCartoonAniLayer:onTouchBegan(x, y)
    self.touchPos1 = ccp(x, y)
    return true
end

function CityCartoonAniLayer:onTouchMoved(x, y)
end

function CityCartoonAniLayer:onTouchEnded(x, y)
    if self.touchPos1 and ccpDistance(self.touchPos1, ccp(x, y)) < 50 then
        local pos = self:convertToNodeSpace(ccp(x, y))
        -- Dprint("CityCartoonAniLayer:onTouchEnded:x,y=("..pos.x..","..pos.y..")")
        self:debugAddAniAtPos(pos)
    end
end

function CityCartoonAniLayer:debugAddAniAtPos(pos)
    local config = self:getDebugTouchConfig()
    if config then
        table.insert(config.posArr, pos)
        self:refreshView(config.id)
    end
end

function CityCartoonAniLayer:getDebugTouchConfig()
    if not self.isTestServer then
        return
    end
    return self.debugTouchConfig
end

return CityCartoonAniLayer
