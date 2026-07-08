
local view

DailyTaskInfoView = class("DailyTaskInfoView", 
	function() 
		return PopupBaseView:create() 
	end
)
DailyTaskInfoView.__index = DailyTaskInfoView

function DailyTaskInfoView:create(param)
	view = DailyTaskInfoView.new()
	-- package.loaded["game.Tavern.DailyTaskInfoView_ui"] = nil
	Drequire("game.Tavern.DailyTaskInfoView_ui"):create(view,0)
	if view:initView(param) == true then
		return view
	end
end

function DailyTaskInfoView.getView()
	if isOpen then return view end
end

function DailyTaskInfoView:initView(param)

 	--registerTouchHandler(self)
 	self.m_data = param
 	--self.ui.param:getProperty("icon")
 	dump(self.m_data,"DailyTaskInfoView:initView")
 	self.ui.m_detail_0Label:setString(_lang_1(param.description,param.maxPhase))
 	self.ui.m_nameLabel:setString(_lang(param.taskName))
 	self.ui.m_progressSprite:setContentSize(CCSizeMake(374 * self.m_data.currPhase / self.m_data.maxPhase,40))
	self.ui.m_progress_01Label:setString(self.m_data.currPhase .. "/" .. self.m_data.maxPhase)
	if tonumber(param.state) == 1 then
		self.ui.m_dispatchButton:setVisible(true)
		self.ui.m_awardButton:setVisible(false)
		elseif tonumber(param.state) == 0 then
			self.ui.m_dispatchButton:setVisible(false)
			self.ui.m_awardButton:setVisible(true)
		else
			self.ui.m_dispatchButton:setVisible(false)
			self.ui.m_awardButton:setVisible(false)
		end
	local img = CCLoadSprite:call("createSprite",self.m_data.icon .. ".png") 
	self.ui.m_pictureNode:addChild(img)
	if self.m_data.type == 1 then
		self.rewardId = self.m_data.boxReward
	else
		self.rewardId = self.m_data.taskReward
		self.rewardId = DailyTaskController:getInstance():getRewardBylevel(self.rewardId)
	end
	MyPrint("DailyTaskInfoView:initView reward",self.rewardId)
	GlobalData:call("checkAndRequestRewardData", self.rewardId)
	local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
	if nil == rwd then
		return true
	end
	self:getRewardDetailBack()
	return true
	
end

function DailyTaskInfoView:getRewardDetailBack(ref)
	--GlobalData:call("checkAndRequestRewardData", self.m_data:getProperty("taskReward"))
	local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
	rwd = arrayToLuaTable(rwd)
	self.rwdData = rwd;
	local data = {}
	for i=1,#rwd do
        data[#data + 1] = {reward = rwd[i], rootView = self}
    end
	self.ui:setTableViewDataSource("m_ListTableView", data)
end

function DailyTaskInfoView:getRewardC()
	--PopupViewController:call("removePopupView", self.ui)
end

function DailyTaskInfoView:onEnter()
	local function onGetRwdDetailBack( ref )
        self:getRewardDetailBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
    local function onRewardCBack( ref )
        self:getRewardC()    
    end
    local handler2 = self:registerHandler(onRewardCBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_GET_REWARD_BACK")
	self:setTitleName(getLang("167548"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_dispatchButton, _lang("167548"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_awardButton, _lang("167546"))
	
end

function DailyTaskInfoView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_BACK")
end

function DailyTaskInfoView:onCleanup()
end

function DailyTaskInfoView:registerScriptObserver()
end

function DailyTaskInfoView:onDispatchButtonClick()
	PopupViewController:call("goBackPopupView", self)
	DailyTaskController:getReward(tostring(self.m_data.id),false,false)

	local rwd = luaToArray(self.rwdData)
	PortActController:call("flyReward", rwd, true)
    RewardController:call("retReward", rwd)
end

function DailyTaskInfoView:onCloseClick()
end

function DailyTaskInfoView:onAwardButtonClick()
	PopupViewController:call("removeAllPopupView")
	DailyTaskController.getInstance():goActTarget(tostring(self.m_data.id))
end

function DailyTaskInfoView:refreshView( obj )
	if self.m_waitInterface ~= nil then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
end

function DailyTaskInfoView:onTouchBegan( x, y )
	return true	
end

function DailyTaskInfoView:onTouchEnded( x, y )
end

return DailyTaskInfoView