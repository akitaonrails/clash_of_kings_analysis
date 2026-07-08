require("game.allianceBoss.AllianceBossController")

local WorldBossComingIcon = class("WorldBossComingIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function WorldBossComingIcon.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "worldboss_coming_ani_face")
    local view = WorldBossComingIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function WorldBossComingIcon:initView(nodeSize, contentSize)  --view初始化函数
    self.ctl = Drequire("game.UIComponent.WorldBossComingAniController").getInstance() 
    --require("game.UIComponent.WorldBossComingAniController")
    if not self:checkToAddView() then
        return false
    end

    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)

    --头像
   
    self.m_icon = getSafeSprite("worldboss_coming_icon.png", "dragonBattleBtn.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 3)
    self.m_icon:setScale(0.8)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)
    self:addChild(self.m_labelBg)

    --文字
    self.m_label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    self.m_label:setColor(cc.c3b(244, 203, 119))
    self.m_label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)

    self:addChild(bg)
    self:addChild(self.m_label)

    -- self:setVisible(false)
    self.m_maxCount = 20
    self.m_nowCount = 20

    self.sceneId = SceneController:call("getCurrentSceneId")
    
    self:updateView()

    return true
end

function WorldBossComingIcon:onEnter()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:intervalTimer(1, function()
        self:refreshTimeCounter()
    end)
end

function WorldBossComingIcon:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function WorldBossComingIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end
function WorldBossComingIcon:updateView()
    self:setVisible(false)
    if self.sceneId == SCENE_ID_WORLD then
        -- self.ctl:startRequestBossInfo()
        local bossInfo = self.ctl:getBossInfo()
        if self.ctl:checkBossAliveOrWillAlive(bossInfo) then
            self:setVisible(true)
        end
    end
end
function WorldBossComingIcon:refreshTimeCounter()
    if self.sceneId ~= SCENE_ID_WORLD then
        return
    end

    local bossInfo = self.ctl:getBossInfo()
    if not self.ctl:checkBossAliveOrWillAlive(bossInfo) then
        self:setVisible(false)
    elseif self:isVisible() then
        local now = LuaController:call("getWorldTime") -- getTimeStamp()
        local startTime = tonumber(bossInfo.startTime) / 1000
        if now > startTime then
            -- self:updateView()
            self.m_labelBg:setVisible(false)
            self.m_label:setVisible(false)
        else
            if not self.m_label:isVisible() then
                self.m_labelBg:setVisible(true)
                self.m_label:setVisible(true)
            end
            local str = format_time(startTime - now)
            self.m_label:setString(str)
        end
    end
end

function WorldBossComingIcon:touchEvent()
    self:gotoBoss()
end

function WorldBossComingIcon:gotoBoss()
    local bossInfo = self.ctl:getBossInfo()
    if bossInfo and bossInfo.positionindex and tonumber(bossInfo.positionindex) > 0 then
        local posIndex = bossInfo.positionindex
        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            local point = WorldController:call("getPointByIndex", tonumber(posIndex))
            WorldMapView:call("gotoTilePoint", point)
            WorldMapView:call("openTilePanel", pointIndex)
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(point.x),"x")
            dict:setObject(CCString:create(point.y),"y")
            CCSafeNotificationCenter:postNotification("showFindResoultTip",dict)
        else
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, tonumber(posIndex))
        end
        PopupViewController:call("forceClearAll", true)
    else
        YesNoDialog:show(_lang("681695"))   --681695=世界Boss刷新倒计时中，请稍等
    end
    LogController:sendUserBehaviorEvent("cityLeft", 1, "worldBoss")
end

function WorldBossComingIcon:checkToAddView()
    if not CCCommonUtilsForLua:isFunOpenByKey("new_worldboss_617") then
        return false
    end
    return self.ctl:isInSelfServer()
end

return WorldBossComingIcon
