local ChapterView = class("ChapterView", 
	function() 
		return PopupBaseView:create() 
	end
)
ChapterView.__index = ChapterView

function ChapterView:create()
	MyPrint("-------call ChapterView:create -----")
	local view = ChapterView.new()
	Drequire("game.chapter.ChapterView_ui"):create(view,1)
	view:initBase()  

	if ChapterController:getInstance().m_isNeedRefresh == false then
		view:initView()
	end
	return view

	-- end
end
function ChapterView:initBase( ... )
	if self:init(true, 0) == false then
    	return false	
	end
	self:setIsHDPanel(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then 
		self:setScale(2)
	end
	return true
end

function ChapterView:initView()

	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 504, true)
	self.m_data =  ChapterController.getInstance().task_list
	self.m_base =  ChapterController.getInstance():getChapterBase()
	
	
	for k,v in pairs(self.m_data) do
		if  tonumber(v.type) == 1 then --type == 1 是章节
			table.remove(self.m_data, k)
		end
	end

	dump(self.m_data," self.m_data ")
	if self.m_data == nil or #self.m_data == 0 then
		MyPrint("the task list is nill")
		return
	end
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end

	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	self.ui:setTableViewDataSource("m_pTableView26", self.m_data)
	
	if self.m_base == nil then
		MyPrint("m_base = nil")
		return true
	end

	local prop_id = self.m_base.id
	self.ui.m_titleTxt:setString(_lang(CCCommonUtilsForLua:getPropById(prop_id,"title")))
	self.ui.m_detailLabel:setString(_lang(CCCommonUtilsForLua:getPropById(prop_id,"pic_dialog")))
	
	self.ui.m_awardLabel:setString(_lang("168525"))
	self.ui.m_targetLabel:setString(_lang("168521"))
	self:initReward(self.m_base)

	self:setProgress()
	--背景图title
	 spr = CCLoadSprite:call("createSprite", "chapBg.png")
	 if spr ~= nil then
	 	self.ui.m_pBg:setSpriteFrame("chapBg.png")
	 end
	return true
end

function ChapterView:onCloseClick(pSender, event)
	PopupViewController:call("removePopupView", self)
end

function  ChapterView:initReward( task )
	self.ui.m_allAwardButton:setEnabled(false)
	self.ui.m_allAwardButton:setTitleForState(_lang("101313"), cc.CONTROL_STATE_DISABLED)
	dump(task,"ChapterView:initReward( task )")
	self.reward_id = CCCommonUtilsForLua:getPropById(task.id,"rewards")
	-- self.reward_id = "249586"
	-- ChapterController.getInstance():getRewards(task_id)
	local rwd = GlobalData:call("getCachedRewardData", self.reward_id)
	self.rwdData = arrayToLuaTable(rwd)
	if #self.rwdData == 0 then 
		MyPrint("ChapterView:initReward==%s",self.reward_id)
		GlobalData:call("checkAndRequestRewardData", self.reward_id)
		self.ui.m_allAwardButton:setVisible(false)
	else
		self:getRewardDetailBack()
	end

	local task_base = ChapterController:getInstance().m_base_task
	local status= tonumber(task_base["state"])
	
	if status ~= 1 then --可以领取
		self.ui.m_allAwardButton:setEnabled(false)
		self.ui.m_allAwardButton:setTitleForState(_lang("101313"), cc.CONTROL_STATE_DISABLED)
		dump(task_base,"task_base")
	else
		self.ui.m_allAwardButton:setTitleForState(_lang("101313"), cc.CONTROL_STATE_NORMAL)
	end
end

function ChapterView:setProgress()
	local now ,total = ChapterController:getInstance():getProgress()
	local value = string.format("%d/%d",now,total)
	self.ui.m_planLabel:setString(value)
	if tonumber(now) >= tonumber(total) then 
		self.ui.m_allAwardButton:setTitleForState(_lang("101313"), cc.CONTROL_STATE_NORMAL)
		self.ui.m_allAwardButton:setEnabled(true)
		MyPrint("setProgress")
	else
		self.ui.m_allAwardButton:setEnabled(false)
	end
end

function ChapterView:getRewardDetailBack( ref )
	-- body
	local ChapterRewardCell = require("game.chapter.ChapterRewardCell")
	local rwd = GlobalData:call("getCachedRewardData", self.reward_id)
	self.rwdData = arrayToLuaTable(rwd)
	dump(self.rwdData,"ChapterView:getRewardDetailBack")
	ChapterController.getInstance():setReward(self.rwdData)

	if self.rwdData ~= nil then
		self.ui.m_allAwardButton:setVisible(true)
	end
	-- m_iconListNode
	local size = self.ui.m_iconListNode:getContentSize()
	local w = size.width/4
	local max = 4
	for k,v in pairs(self.rwdData) do
		if k <= max then
			local cell = ChapterRewardCell:create(v)
			self.ui.m_iconListNode:addChild(cell)
			cell:setPosition(w * ( k - 1 ) - 20, -20)
			cell:setScale(0.8)
			cell:setAnchorPoint(ccp(0.5,0.5))
		end
	end
end

function ChapterView:refreshReward(rewards)
	-- body
	MyPrint("ChapterView:refreshReward")

end

function ChapterView:onAllAwardButtonClick(pSender, event)
	local task_id = ChapterController.getInstance():getBaseTaskId()
	local view  =  require("game.chapter.ChapterRewardView"):create(ChapterController.getInstance().m_rwdData,task_id)
	PopupViewController:call("addPopupView", view)
	PopupViewController:call("removePopupView", self)
	ChapterController.getInstance():setTaskStatus(true)
end

function ChapterView:onEnter() 
	self.task_id_list = {}
 	local function onTaskListCBack( ref )
          self:onRefreshTaskList()

    end
    local handler2 = self:registerHandler(onTaskListCBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_GET_TASK_INFO")

    local function onGetRwdDetailBack( ref )
        self:getRewardDetailBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")


    local function onGetTaskCellReward( ref )
    	self:onGetTaskCellReward()
    end
    local handler3 = self:registerHandler(onGetTaskCellReward)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "MSG_GET_TASK_REWARD")
end

function ChapterView:onRefreshTaskList( ... )
	self.m_data  = ChapterController.getInstance():getChapterBase()
	local chapter_index =  ChapterController.getInstance().index
	

	self:initView()
end
function ChapterView:onExit()
	-- body
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_TASK_INFO")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_TASK_REWARD")
	self.task_id_list = {}
end

function ChapterView:onGetTaskCellReward(  )
	self:setProgress()
end

function  ChapterView:onTouchBegan( x,y )
	-- body
end

function ChapterView:onTouchEnded( x,y )
	-- body
end



return ChapterView
