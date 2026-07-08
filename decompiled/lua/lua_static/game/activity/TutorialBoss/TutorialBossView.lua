-- @Author: yanwei
-- @Date: 2022-07-21 17:33:19
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-21 17:33:19
-- 新手boss
local TutorialBossView = class('TutorialBossView', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')

function TutorialBossView:create(reload, control)
    local view = TutorialBossView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "VampireBoss_face")
    CCLoadSprite:call("loadDynamicResourceByName", "TutorialBoss_face")
    -- CCLoadSprite:call("loadDynamicResourceByName", "BossAttack_face")
    CCBLoadFile('TutorialBossView', view)
    if view:initView(reload, control) then
        return view
    end
end

function TutorialBossView:initView(reload, control)
    if not self:init(true, 1) then
        return false
    end
    registerNodeEventHandler(self)
    self.control = control or TutorialBossController:getInstance()
    self.bossModel = self.control:getBossModel()
    self.m_stageView = nil --阶段的界面
    self.m_reload = reload
    local tittleNmae = getLang(self.control:getInnerCfgByKey("tittle_name"))
    self.m_titleTxt:setString(tittleNmae)
    self.m_topNode:setVisible(false)
    -- self:testBoss()
    return true
end

function TutorialBossView:testBoss()
    local ani = Utils.createSpine( 'TutorialBoss_face','dj','sk_TutorialBoss_face')
    if ani then
        self.m_nodeBoss:addChild(ani)
    end
end

function TutorialBossView:updateView()
    --stageView
    self.m_stage = self.bossModel:getBossDataByKey('stage')
    self.m_stage = tonumber(self.m_stage)
    local TutorialBossStages = {
        'game.activity.TutorialBoss.TutorialBossStage1',
        'game.activity.TutorialBoss.TutorialBossStage2',
        'game.activity.TutorialBoss.TutorialBossStage3',
    }
    if not self.m_stageView or self.m_stageView:getTag()~=self.m_stage then
        --create
        if self.control.m_innerConfig.hideTop then 
            self.m_topNode:setVisible(false)
        else
            self.m_topNode:setVisible(true)
        end
        local cNode = self.m_nodeContent
        if self.control.m_innerConfig.fullView then 
            cNode = self.m_fullNode
        end
        cNode:removeAllChildren()
        local size = cNode:getContentSize()
        self.m_stageView = Drequire(TutorialBossStages[self.m_stage]):create(size, self.control)
        cNode:addChild(self.m_stageView)
        self.m_stageView:setTag(self.m_stage)
    end
    self.m_stageView:refreshView()

    --self.m_nodeRank:setVisible(self.m_stage>=2)

    self:initEndTime()

    --boss
    local bossId = self.bossModel:getBossDataByKey('bossId')
    self.m_nodeBoss:removeAllChildren()
    self.m_nodeBoss:setScale(0.5)
    self.control:addBossSpine(bossId, self.m_nodeBoss, true)
end

function TutorialBossView:initEndTime()
    -- 倒计时
    self.m_nodeTime:setVisible(self.m_stage==2)
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    if self.m_stage == 2 then
        self.m_entry = scheduleLuaScriptFunc(self, self.updateTime)
    end
end

function TutorialBossView:updateTime()
    -- 刷新时间
    local stateEndTime = tonumber(self.bossModel:getBossDataByKey('stateEndTime') or 0)/1000
    local now = getWorldTime()
    local leftTime = stateEndTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.m_lblTime:setString(getLang('52567009', CC_SECTOA(leftTime)))
    else
        -- refresh
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
end

function TutorialBossView:onClickHelp()
    -- faq
    local stage = self.bossModel:getBossDataByKey('stage')
    local key = 'tutorial_world_boss'..stage
    if self.control.m_innerConfig.nameKey then 
        key = self.control.m_innerConfig.nameKey..stage
    end
    -- dump(key)
    -- dump(self.control.m_innerConfig.nameKey)
    local info = self.control:getDataConfig(key, 'info')
    -- dump(info)
    local title = "10300056"
    if self.control.m_innerConfig.helpTitle then 
        title = self.control.m_innerConfig.helpTitle
    end
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(info),{title = getLang(title)})
    PopupViewController:addPopupView(view)
end

function TutorialBossView:onClickRank()
    -- 排行
    local view = Drequire('game.activity.TutorialBoss.TutorialBossRank'):create(self.control)
    PopupViewController:addPopupInView(view)
end

function TutorialBossView:onData()
    self:updateView()
end

function TutorialBossView:onEnter()
    -- body
    gNotifierCenter:listen(Events.TutorialBossOnData, self.onData, self)
    local isLoadData = self.bossModel:isLoadData()
    if isLoadData and not self.m_reload then
        self:updateView()
    else
        self.control:reqBossData()
    end
end

function TutorialBossView:onExit()
    gNotifierCenter:ignoreScope(self)
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

return TutorialBossView