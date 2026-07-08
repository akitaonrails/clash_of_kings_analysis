-- @Author: yanwei
-- @Date: 2022-07-21 17:52:46
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-21 17:52:46
-- 新手boss阶段1
local TutorialBossStage1 = class('TutorialBossStage1', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
function TutorialBossStage1:create(conSize, control)
    local node = TutorialBossStage1.new()
    local ccbFile = "TutorialBossStage1"
    if control.m_innerConfig.ccb1 ~= nil then 
        ccbFile = control.m_innerConfig.ccb1
    end
    if control.m_innerConfig.loadface ~= nil then 
        CCLoadSprite:call("loadDynamicResourceByName", control.m_innerConfig.loadface)
    end
    CCBLoadFile(ccbFile, node, conSize)
    if node:initView(control) then
        return node
    end
end

function TutorialBossStage1:initView(control)
    registerNodeEventHandler(self)
    self.control = control or TutorialBossController:getInstance()
    self.bossModel = self.control:getBossModel()
    self.dialog = self.control:getInnerCfgByKey("dialog1")
    self:createDescribe()

    self.m_lbState:setString(getLang( self.dialog["m_lbState"]))
    self.m_lblTime1:setString(getLang( self.dialog["m_lblTime1"]))
    self.m_lb3:setString(getLang(self.dialog["m_lb3"]))
    return true
end

function TutorialBossStage1:refreshView()
    -- body
    self:initEndTime()
end

function TutorialBossStage1:createDescribe()
    self.m_sv = Utils.createScrollView(self.m_nodeList)
    local viewSize = self.m_sv:getViewSize()
    local root = cc.Node:create()
    local lbl = cc.Label:create()
    lbl:setSystemFontSize(20)
    lbl:setAnchorPoint(cc.p(0.5, 0))
    lbl:setDimensions(viewSize.width-20, 0)
    lbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    lbl:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    lbl:setString(getLang(self.dialog["des"]))
    root:addChild(lbl)
    self.m_sv:addChild(root)
    root:setPositionX(viewSize.width/2)
    local contentSize = cc.size(viewSize.width, lbl:getContentSize().height)
    self.m_sv:setContentSize(contentSize)
    self.m_sv:setContentOffset(cc.p(0, viewSize.height-contentSize.height))
end

function TutorialBossStage1:initEndTime()
    -- 倒计时
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    self.m_entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function TutorialBossStage1:updateTime()
    -- 刷新时间
    local stateEndTime = tonumber(self.bossModel:getBossDataByKey('stageEndTime') or 0)/1000
    local now = getTimeStamp()
    local leftTime = stateEndTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        local show = CC_SECTOA(leftTime)
        if leftTime>24*3600 then
            show = getLang('52575198', math.floor(leftTime/(24*3600)))
        end
        self.m_lblTime2:setString(show)
    else
        -- refresh
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
end

function TutorialBossStage1:onClickGo()
    -- 前往
    local curPoint = self.bossModel:getBossDataByKey('curPoint')
    CCCommonUtilsForLua.jumpToTarget(11, tonumber(curPoint))
end

function TutorialBossStage1:onEnter()
    -- body
end

function TutorialBossStage1:onExit()
    -- body
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

return TutorialBossStage1