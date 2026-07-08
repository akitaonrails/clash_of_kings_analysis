--[[
Description: 世界场景上游戏截屏分享按钮
Author: HanXiaoQiang
Date: 2020-09-09 17:29:38
LastEditTime: 2020-09-17 11:46:07
LastEditors: HanXiaoQiang
--]]

local WorldGameSceneShareIcon = class("WorldGameSceneShareIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local sceneKey = "outside_share1"

function WorldGameSceneShareIcon.create(nodeSize, contentSize)
    local view = WorldGameSceneShareIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end
    return false
end

function WorldGameSceneShareIcon:initView(nodeSize, contentSize)
    self.onTouchTime = 0
    self.ctl = require("game.gameShare.GameSceneShareController").getInstance()
    if not self.ctl:checkCanShareByKey(sceneKey) or self:isOpenInBattleField() == false then
        return false
    end
    self:setContentSize(nodeSize)
    CCLoadSprite:call("loadDynamicResourceByName", "Common_share_face")
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    self:addChild(bg)
    --头像
    self.m_icon = getSafeSprite("gameSceneShare_icon.png", "BTN_4year_fenxiang.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 3)
    CCCommonUtilsForLua:setSpriteMaxSize(self.m_icon, 65, true)
    self:addChild(self.m_icon)
    self.m_sceneId = SceneController:call("getCurrentSceneId")
    self:onSceneChanged(self.m_sceneId)
    return true
end

function WorldGameSceneShareIcon:onSceneChanged(sceneId)
    self.m_sceneId = sceneId
    self:setVisible(false)
    if sceneId == SCENE_ID_WORLD then
        self:setVisible(true)
    end
end

-- 巨龙s8领土战战场中屏蔽截屏按钮
function WorldGameSceneShareIcon:isOpenInBattleField()
    local isOpen = true
    local serverType = PlayerInfoController:getServerType()
    if serverType == ServerType.SERVER_DRAGON_BATTLE 
    or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL
    or serverType == ServerType.SERVER_TERRITORIAL_WAR 
    or serverType == ServerType.SERVER_SKY_BATTLEFIELD 
    or serverType == ServerType.SERVER_SKY_BATTLEFIELD_TEST 
    or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        isOpen = false
    end
    return isOpen
end

function WorldGameSceneShareIcon:touchEvent()
    --防止点爆
    local curTime = getTimeStamp()
    if curTime - self.onTouchTime < 1 then        
        return
    end
    self.onTouchTime = curTime
    self:stopAllActions()
    local state = UIComponent:call("getInstance"):call("getMainUiState")
    UIComponent:call("getInstance"):call("setMainUiState", not state)
    local delay1 = cc.DelayTime:create(0.45)
    local func1 = cc.CallFunc:create(function() self.ctl:recordSceneWithKey(sceneKey) end)
    local delay2 = cc.DelayTime:create(0.25)
    local func2 = cc.CallFunc:create(function() UIComponent:call("getInstance"):call("setMainUiState",state) end)
    self:runAction(cc.Sequence:create(delay1,func1,delay2,func2))
end

return WorldGameSceneShareIcon
