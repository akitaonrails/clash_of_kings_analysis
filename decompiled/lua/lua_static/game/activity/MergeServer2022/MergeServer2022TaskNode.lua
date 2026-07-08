--合服活动2022 任务
local MergeServer2022TaskNode = class("MergeServer2022TaskNode", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local BPMainContentNode = Drequire('game.activity.BP2021.view.BPMainContentNode')
local MergeServer2022Ctr = require("game.activity.MergeServer2022.MergeServer2022Ctr").getInstance()
function MergeServer2022TaskNode:ctor(size) 
    CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
    CCLoadSprite:call("loadDynamicResourceByName", "BPList_face")
    CCLoadSprite:call("loadDynamicResourceByName", "57687_face")
    Drequire("game.activity.MergeServer2022.MergeServer2022TaskNode_ui"):create(self, 0,size)
    self.m_activityId = MergeServer2022Ctr.actId
end

function MergeServer2022TaskNode:create(size)
    local node = MergeServer2022TaskNode.new(size)
	if node:initNode() then return node end
end

function MergeServer2022TaskNode:initNode( )	
    
    self.control = BPActivityController:getInstance()
    self.bpModel = self.control:getBPModel()
    self.control:setActivityId(self.m_activityId)
    self.configModel = self.control:getConfigModel()
    self.baseConfig = self.configModel:getBaseConfig(self.m_activityId)
    self.m_groupId = 1 --组的下标
    --任务
    self.m_contentNode = BPMainContentNode:create(self.m_activityId, self.ui.m_nodeContent:getContentSize())
    self.ui.m_nodeContent:addChild(self.m_contentNode)
    --icon
    local itemInfo = {pic = "57687_reward.png",name = getLang("52376405"),desc = getLang("360604")}
    LibaoCommonFunc.createItemInfoShow(itemInfo, self.ui.m_sprIcon, 94, nil, nil, nil, true)
    --请求协议
    MergeServer2022Ctr:reqRewardUI()
    self:getData()
    return true
end

function MergeServer2022TaskNode:getData()
    -- 获取数据
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqTaskData()
end
function MergeServer2022TaskNode:onPaySuccess()
    self:getData()
end
function MergeServer2022TaskNode:refreshUI()
   self.m_contentNode:updateView(self.m_groupId)
   local data = self.bpModel:getActivityData()
   local endTime = tonumber(data.endTime)/1000
   utils.attachCDForLabel( self.ui.m_lblTime, endTime,nil,nil,nil,"681942")
 end
function MergeServer2022TaskNode:refreshScore()
    self.ui.m_lbScore:setString(getLang("360609")..MergeServer2022Ctr.mergeReward.score)
end
function MergeServer2022TaskNode:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("360605"))
	PopupViewController:addPopupView(view)
end
function MergeServer2022TaskNode:onEnter( )
    gNotifierCenter:listen(Events.BPActivityOnData, self.refreshUI, self)
    gNotifierCenter:listen(Events.BPActivityOnReceive, self.refreshUI, self)
    registerScriptObserver(self, self.onPaySuccess, PAYMENT_COMMAND_RETURN)
    MergeServer2022Ctr:getEvent('msg_MergeServer2022Ctr_reward'):add(self.refreshScore,self)
end

function MergeServer2022TaskNode:onExit( )
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    MergeServer2022Ctr:getEvent('msg_MergeServer2022Ctr_reward'):remove(self.refreshScore,self)
   
end
return MergeServer2022TaskNode