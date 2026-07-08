-- @Author: yanwei
-- @Date: 2022-04-26 09:47:37
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-04-26 09:47:37
-- 龙魂bp
local BaseBPView = Drequire('game.activity.BP2021.view.BPMainView')
local BPDragonMainView = class('BPDragonMainView', BaseBPView)
function BPDragonMainView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "BPList_face")
    CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    Drequire("game.activity.BP2021.view.BPDragonMainView_ui"):create(self, 1)
    self.m_activityId = '57680'
    self.m_groupId = 1 --组的下标
    self:initView()
    self:initOther()
end

function BPDragonMainView:initOther()
    self.ui.m_sprPoster:setSpriteFrame(CCLoadSprite:call("loadResource", "bp_dragon_ad.png"))
    self.ui.m_titleTxt:setString(getLang('386100')) --386100=龙魂赐福
    for i,v in ipairs(self.baseConfig.tabDialog) do
        self.ui['m_sTitle'..i]:setString(getLang(v))
    end
    for i,v in ipairs(self.baseConfig.desDialog) do
        self.ui['m_lblRewardDes'..i]:setString(getLang(v))
    end
end

function BPDragonMainView:refreshTab()
    BaseBPView.refreshTab(self)
    local num = #self.baseConfig.tabDialog
    for i = 1, num do
        self.ui['m_btnTab'..i]:setEnabled(i ~= self.m_groupId)
    end
end

function BPDragonMainView:onClickTab1()
    self.m_groupId = 1
    self:updateView()
    self.ui.m_nodeTipsAdd:setVisible(false)
end

function BPDragonMainView:onClickTab2()
    self.m_groupId = 2
    self:updateView()
    self.ui.m_nodeTipsAdd:setVisible(false)
end

function BPDragonMainView:onClickTab3()
    self.m_groupId = 3
    self:updateView()
    self:addTipsLabel()
end

function BPDragonMainView:onClickInfo()
    local params = {}
	params.title = getLang("683383")
    params.info = getLang("386107") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end


local hasTipsLabel = false
-- TODO 增加成就详情文本按钮
function BPDragonMainView:addTipsLabel()
    if hasTipsLabel == false then
        hasTipsLabel = true
        local x, y = 0, 0
        local anchor = ccp(0.5, 0.5)
        local hyperText = "<s 20><c 84e9aaff><h " .. getLang("624948") .. "@1>"
        local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(250,0), true)
        pLabel:setAnchorPoint(anchor)
        pLabel:setPosition(x, y)
        self.ui.m_nodeTipsAdd:addChild(pLabel)
        local function onRegisterHyper() 
            local data = self.bpModel:getActivityData()
            local view = Drequire("game.activity.BP2021.view.BPDragonAchievementView"):create(data)
            PopupViewController:addPopupView(view)
        end
        local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
        pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
    end
    self.ui.m_nodeTipsAdd:setVisible(true)
end

function BPDragonMainView:onTaskData(tbl)
    --获取数据
    BaseBPView.onTaskReceive(self)
    self:setRedPotView()
end

function BPDragonMainView:onTaskReceive(tbl)
    -- 领取
    BaseBPView.onTaskReceive(self)
    self:setRedPotView()
end

function BPDragonMainView:setRedPotView()
	for groupId = 1, 3 do
		local dotNum = 0
        local lockInfo = self.bpModel:getUnLockInfoByGroup(self.m_activityId, groupId)
        local listData = self.bpModel:getActivityTasksByGroup(self.m_activityId, groupId)
		for k, v in pairs(listData) do
            local status = self.bpModel:getTaskStates(v, lockInfo)
			if status[1] == 2 then
				dotNum = dotNum + 1
			end
			if status[1] ~= 1 then
				if status[2] == 2 then
					dotNum = dotNum + 1
				end
				if status[3] == 2 then
					dotNum = dotNum + 1
				end
			end
		end
		self.ui["m_nodeRedPot" .. groupId]:setVisible(dotNum ~= 0)
		self.ui["m_lblRedPot" .. groupId]:setString(tostring(dotNum))
	end
end

return BPDragonMainView