local EternalNightNpcEnterIcon = class("EternalNightNpcEnterIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function EternalNightNpcEnterIcon.create(nodeSize)
    CCLoadSprite:call("loadDynamicResourceByName", "GuideEternalNight_face")
    local view = EternalNightNpcEnterIcon.new(nodeSize) 
    if view:initView(nodeSize) then  
        return view
    end

    return false
end

function EternalNightNpcEnterIcon:initView(nodeSize)
    self.hideIcon = false
    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)

    --头像
    self.m_icon = getSafeSprite("EternalNightGuide_boss_enter.png", "dragonBattleBtn.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    self.m_icon:setScale(0.75)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)

    self:addChild(bg)
    self.sceneId = SceneController:call("getCurrentSceneId")
    self:updateView()

    return true
end

function EternalNightNpcEnterIcon:onEnter()
    
end

function EternalNightNpcEnterIcon:onExit()
    
end

function EternalNightNpcEnterIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end

function EternalNightNpcEnterIcon:updateView()
    self:setVisible(false)
    if self.sceneId == SCENE_ID_WORLD then
        self:refreshTimeCounter()
    end
end

function EternalNightNpcEnterIcon:refreshTimeCounter()
    if self.sceneId == SCENE_ID_WORLD and self.hideIcon == false then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

function EternalNightNpcEnterIcon:touchEvent()
    local index = atoi(require("game.guide.LuaGuideController").getInstance().dataEternalNight.pointId)
    local point = WorldController:call("getPointByIndex", index)
    WorldMapView:call("gotoTilePoint", point)
    local delayRun = function ()
        local cityInfo = WorldController:call("getCityInfoByIndex", index)
        if cityInfo then
            local luaType = cityInfo:getProperty("luaType")
            if luaType ~= WorldCityType.ANNUA_SEVEN_NPC then
                self.hideIcon = true
                self:setVisible(false)
            end
        end
    end
    performWithDelay(self, delayRun, 1.5)
end

return EternalNightNpcEnterIcon
