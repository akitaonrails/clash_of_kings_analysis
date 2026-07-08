--[[ 
	章节界面
 ]]
local ChapterViewEx = class("ChapterViewEx", function() return PopupBaseView:create() end)
ChapterViewEx.__index = ChapterViewEx

function ChapterViewEx:create()
	local view = ChapterViewEx.new()
	Drequire("game.chapter.ChapterViewEx_ui"):create(view,1)
	view:initBase()  

	return view
end
function ChapterViewEx:initBase( ... )
	if self:init(true, 0) == false then
    	return false	
	end
	self:setIsHDPanel(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 504, true)
	self.ui.m_allAwardButton:setEnabled(false)
    GameController:call("getInstance"):call("showWaitInterface")
end

function ChapterViewEx:initView()
    GameController:call("getInstance"):call("removeWaitInterface")
	self.m_data =  ChapterController.getInstance().task_list
	self.m_base =  ChapterController.getInstance():getChapterBase()
	
	-- dump(self.m_data,"ChapterViewEx:initView+++2",10)
	-- dump(self.m_base,"ChapterViewEx:initView+++2",10)

	if self.m_data == nil or #self.m_data == 0 then
		Dprint("the task list is nill")
		return
	end

	if self.m_base == nil then
		Dprint("m_base = nil")
		return true
	end
	
	-- 自适应
	if self.m_data and self.v_adapter == nil then
		self.v_adapter = 1
		local _dataSize = #self.m_data
		local _offsetHeight = 0
		if _dataSize < 5 then
			_offsetHeight = (5 - _dataSize) * 70
		end
		if _offsetHeight ~= 0 then
			local _offsetY = _offsetHeight / 2
			-- 调整顶部
			self.ui.m_nodeTop:setPositionY(self.ui.m_nodeTop:getPositionY() - _offsetY)

			-- 调整任务列表
			local _bgSize = self.ui.m_bgTable:getContentSize()
			self.ui.m_bgTable:setContentSize(cc.size(_bgSize.width, _bgSize.height - _offsetHeight))
			self.ui.m_pTableView26:setPositionY(self.ui.m_pTableView26:getPositionY() - _offsetY)

			-- 调整底部
			self.ui.m_belowNode:setPositionY(self.ui.m_belowNode:getPositionY() + _offsetY)

			-- 调整大背景
			local _bgSize = self.ui.m_bg:getContentSize()
			self.ui.m_bg:setContentSize(cc.size(_bgSize.width, _bgSize.height - _offsetHeight))
		end
	end

	self.ui:setTableViewDataSource("m_pTableView26", self.m_data)

	local prop_id = self.m_base.id
	self.ui.m_titleTxt:setString(_lang(CCCommonUtilsForLua:getPropById(prop_id,"title")))
	self.ui.m_detailLabel:setString(_lang(CCCommonUtilsForLua:getPropById(prop_id,"pic_dialog")))
	self.ui.m_nameLabel:setString(_lang(CCCommonUtilsForLua:getPropById(prop_id,"pic_title_dialog")))
	
	self:initReward()

	self:setProgress()
	local isLocked,tip = ChapterController.getInstance():isChapterLocked()
	self.ui.m_nodeLockInfo:setVisible(isLocked)
	self.ui.m_belowNode:setVisible(not isLocked)
	self.ui.m_listNode:setVisible(not isLocked)
	self.ui.m_nodeTitle1:setVisible(not isLocked)
	self.ui.m_labelLockTip:setString(tip)

	self:setHint()
end

-- 初始化章节奖励
function ChapterViewEx:initReward( )
	local task_base = ChapterController:getInstance().m_base_task
	self.reward_id = task_base.taskReward
	local rwd = GlobalData:call("getCachedRewardData", self.reward_id)
	rwd = arrayToLuaTable(rwd)
	if #rwd == 0 then 
		Dprint("ChapterViewEx:initReward==%s",self.reward_id)
		GlobalData:call("checkAndRequestRewardData", self.reward_id)
	else
		self:getRewardDetailBack()
	end

	local status= tonumber(task_base["state"]) or 0
	self.ui.m_allAwardButton:setEnabled(status == 1)
end

-- 设置进度
function ChapterViewEx:setProgress()
	local now ,total = ChapterController:getInstance():getNormalTaskProgress()
	-- 168527=剧情进度: {0}/{1}
	self.ui.m_planLabel:setString(getLang("168527", now ,total))
	self.ui.m_allAwardButton:setEnabled(tonumber(now) >= tonumber(total))
end

function ChapterViewEx:setHint()
	self.m_data = ChapterController.getInstance().task_list
	for _,v in ipairs(self.m_data or {}) do
		if atoi(v.state) == 1 then	--可领取
			return
		end
	end

	for _,v in ipairs(self.m_data or {}) do
		if atoi(v.state) == 0 then	--不能领取
			return
		end
	end

	local isAllDone = true
	for _,v in ipairs(self.m_data or {}) do
		local state = atoi(v.state)
		if state == 0 or state == 1 then
			isAllDone = false
			break
		end
	end
	
end

-- 章节奖励回调
function ChapterViewEx:getRewardDetailBack( ref )
	local ChapterRewardCell = Drequire("game.chapter.ChapterRewardCell")
	local rwd = GlobalData:call("getCachedRewardData", self.reward_id)
	rwd = arrayToLuaTable(rwd)
	ChapterController.getInstance():setReward(rwd)

	if rwd then
		self.ui.m_allAwardButton:setVisible(true)
		self.ui:setTableViewDataSource("m_rewardTableView", rwd)
	end
end

-- 点击关闭
function ChapterViewEx:onCloseClick(pSender, event)
	PopupViewController:call("removePopupView", self)
end

-- 点击全部领取
function ChapterViewEx:onAllAwardButtonClick(pSender, event)
	
	local view = Drequire("game.chapter.ChapterRewardViewEx").create()
	PopupViewController:addPopupView(view)
end

function ChapterViewEx:onEnter() 
 	local function onTaskListCBack( ref )
		self:initView()
    end
    local handler2 = self:registerHandler(onTaskListCBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_GET_TASK_INFO")

    local function onGetRwdDetailBack( ref )
        self:getRewardDetailBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")

    local function onGetTaskCellReward( ref )
		self:setProgress()
		self:setHint()
    end
    local handler3 = self:registerHandler(onGetTaskCellReward)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "MSG_GET_TASK_REWARD")
end

function ChapterViewEx:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_TASK_INFO")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_TASK_REWARD")
end

-- 获取引导结点
function ChapterViewEx:getGuideNode( key )
	Dprint("ChapterViewEx:getGuideNode", key)
	if key == "LUA_UI_chapterAllReward" then
		return self.ui.m_allAwardButton
	end

	for k,v in ipairs(self.m_data or {}) do
		local _cell = self.ui.m_pTableView26:cellAtIndex(k - 1)
		if _cell then
			local _state = atoi(v.state)
			if _state then
				if (key == 'LUA_UI_chapterTask1Get' or key == "LUA_UI_chapterTask1GetTip") and _state == 1 then
					local function callBack()
						_cell:onClickBtnGet()
					end
					
					return _cell:getGuideNode()

				elseif (key == 'LUA_UI_chapterTask1Go' or key == 'LUA_UI_chapterTask1GoTip') and _state == 0 then
					local function callBack()
						_cell:onClickBtnGo()
					end
					
					return _cell:getGuideNode()

				end
			end
		end
	end
end

return ChapterViewEx
