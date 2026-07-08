-- 巨龙阶段倒计时
local DragonBattles13TimeNode = class("DragonBattles13TimeNode", cc.Node)

function DragonBattles13TimeNode:create()
    local node = DragonBattles13TimeNode.new()
    utils.getExtendClass( "Template_ui" ):create(node,"DragonBattles13TimeNode.ccbi",0,nil,true,{})
    if node:initNode() then
        return node
    end
end

function DragonBattles13TimeNode:initNode()
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ui")
    self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    if not CCCommonUtilsForLua:isFunOpenByKey("dragon_S8") then
        return
    end
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType ~= ServerType.SERVER_DRAGON_BATTLE and serverType ~= ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
        return
    end
    self:refresh()

    return true
end

function DragonBattles13TimeNode:refresh()
    local currentStage = self.dbs13ctrl.m_currentStage
    local stageData = self.dbs13ctrl.m_stages[currentStage]
    local time = stageData and GlobalDataCtr.changeTime(atoi(stageData.stageEndTime)/1000) or 0
    if currentStage == 0 then
        time = self.dbs13ctrl.m_currentStageEndTime
    end
    local timeStr = string.format("%.0f", time)
    self.stageFinishTime = atoi(timeStr)
    self.currentStage = currentStage
    self:checkShow()
end

function DragonBattles13TimeNode:onEnter()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    self:checkShow()
    registerScriptObserver(self, self.refresh, "DRAGON_OB_REFRESH")
end

function DragonBattles13TimeNode:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH")
end

function DragonBattles13TimeNode:onSceneChanged(sceneId)
	self:refresh()
end

local leftCount = 10
function DragonBattles13TimeNode:checkShow()
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if not GlobalData:call("shared"):getProperty("obing") and currentSceneId ~= SCENE_ID_WORLD then
        self:setVisible(false)
        return
    end
    local resOk = DynamicResourceController2:call("checkDynamicResource", "dragon_ui")
    if not resOk then
        CCLoadSprite:call("loadDynamicResourceByName", "dragon_ui")
    end

    local now = getWorldTime()
    local dbFightEndTime = GlobalData:call("shared"):getProperty("dbFightEndTime")
    local state = self.stageFinishTime == dbFightEndTime
    if now <= self.stageFinishTime and not state then
        local lessTime = self.stageFinishTime - now
        self.ui.m_leftTimeNode:setVisible(lessTime <= leftCount)
        self:setVisible(true)
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
        end
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:onEnterFrame(dt)
        end, 1, false))
    else
        self:setVisible(false)
    end
end

function DragonBattles13TimeNode:onEnterFrame(dt)
    local lessTime = self.stageFinishTime - getWorldTime()
    self:setVisible(lessTime <= leftCount)
    if lessTime <= 0 then
        self:setVisible(false)
        self:getScheduler():unscheduleScriptEntry(self.entry)
        local key = "Phase_"..self.currentStage+1
        gNotifierCenter:trigger("msg_addDBTip", {stageKey = key})
    else
        self.ui.m_leftTimeNode:setVisible(lessTime <= leftCount)
        if lessTime <= leftCount then
            local numStr = lessTime < leftCount and "0"..lessTime or lessTime
            local bgStr = "db_shuzi_icon_"..numStr..".png"
            self.ui.m_numSpr:setSpriteFrame(CCLoadSprite:call("getSF", bgStr))
            self.ui.m_timeBg:setSpriteFrame(CCLoadSprite:call("getSF", "db_daojishi_di.png"))
        end
    end
end
return DragonBattles13TimeNode