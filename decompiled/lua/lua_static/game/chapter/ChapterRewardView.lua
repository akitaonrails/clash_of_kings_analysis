local ChapterRewardView = class("ChapterRewardView")

ChapterRewardView.__index = ChapterRewardView
local ChapterRewardView = class("ChapterRewardView", 
	function() 
		return PopupBaseView:create() 
	end
)

function ChapterRewardView:create(rewards , task_id)
	local view = ChapterRewardView.new()
	-- package.loaded["game.Tavern.DailyTaskView_ui"] = nil
	Drequire("game.chapter.ChapterRewardView_ui"):create(view,1)
	if view:initView( rewards,task_id ) == true then
		return view
	end
end

function ChapterRewardView:initView( rewards ,task_id)
	if self:init(true, 0) == false then
    	return false	
	end
		self:setIsHDPanel(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then 
			self:setScale(2)
			local realSize = cc.Director:getInstance():getIFWinSize()
			self:setContentSize(realSize)
	end
	self.m_rewards = rewards
	self.task_id   = task_id
	MyPrint("ChapterRewardView task_id %s",self.task_id)
	local size = self.ui.m_listNode:getContentSize()
	local w = size.width/4
	local h = 95
	local perline = 3
	dump(rewards,"ChapterRewardView ->rewards")
	local ChapterRewardCellV2 = require("game.chapter.ChapterRewardCellV2")
	local max = 4
	for k,v in pairs(rewards) do
		if k <= max then
			local cell = ChapterRewardCellV2:create(v,k)			
			self.ui.m_listNode:addChild(cell)
			local  x  = 0
			local  y  = h * (4 - k)
			cell:setPosition(x, y)
		end
	end

	self.ui.m_allAwardButton:setTitleForState(_lang("168526"), cc.CONTROL_STATE_NORMAL)
	self.ui.m_infoLabel:setString(_lang("168530"))
	self.ui.m_successLabel:setString(_lang("168531"))
	self.ui.m_itemLabel:setString(_lang("168532"))  
	return true
end

function ChapterRewardView:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
	PopupViewController:call("removePopupView", self)
end

function ChapterRewardView:onEnter() 

end

function ChapterRewardView:onExit()
	
end

function  ChapterRewardView:onTouchBegan( x,y )
	-- body
end

function ChapterRewardView:onTouchEnded( x,y )
	-- body
end

function ChapterRewardView:onAllAwardButtonClick(pSender, event)
	ChapterController.getInstance():setTaskStatus(true)
	local rwdArr = luaToArray(self.m_rewards)
	PortActController:call("flyReward", rwdArr, true)

	MyPrint("onAllAwardButtonClick task_id %s",self.task_id)
    --领取任务奖励
	local command = require("game.command.ChapterTaskGetRewardCommand"):create(self.task_id)
	command:send()
    --请求下一章数据
	local chapter_id = ChapterController:getInstance().m_base.id

	local delay = cc.DelayTime:create(1)
	local function callback() 
		local finish = CCCommonUtilsForLua:getPropById(chapter_id,"finish")
		if finish ~= nil and tonumber(finish) == 1 then 
			ChapterController:getInstance():setIsOldAccount(true)
			PopupViewController:call("removePopupView", self)
			return 
		else 
			ChapterController:getInstance():openChapterView()
			PopupViewController:call("removePopupView", self)
		end

		-- local index  = tonumber(ChapterController:getInstance().index) + 1
		-- local data = ChapterController:getInstance():getCHapterData(index)
		-- if data ~= nil then 
		-- 	chapter_id = data.id
		-- end
		
    end
    call = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create(delay, call)
    self:runAction(sequence)
end

function ChapterRewardView:fadeOut( )
	local fadeout = cc.FadeOut:create(1)
	local function callback() 
		
		MyPrint("ChapterRewardView:fadeOut callback")
    end
    local call = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create(
        fadeout, 
     	call
     	)
    self:runAction(sequence)
end


return ChapterRewardView
