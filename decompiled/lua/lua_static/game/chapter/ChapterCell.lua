
local ChapterCell = class("ChapterCell", 
	function()
		return cc.Layer:create()
	end
)

function ChapterCell:create()
	local view = ChapterCell.new()
	Drequire("game.chapter.ChapterCell_ui"):create(view)
	return view
end

function ChapterCell:refreshCell(info, idx)
	self.task_id    = info["id"]
	self.m_data     = info
	self.num        = info.num
	self.reward_id  = CCCommonUtilsForLua:getPropById(self.task_id,"reward")
	-- self.reward_id  = "249586
	MyPrint(" ChapterCell:refreshCel self.reward_i = ",self.reward_id, self.num) 
	self.ui.m_taskLabel:setString(_lang(self.m_data.taskName))
	-- self.ui.m_taskLabel:setString(   _lang(CCCommonUtilsForLua:getPropById(self.task_id,"name")))
	self.ui.m_taskDesLabel:setString(_lang_1(CCCommonUtilsForLua:getPropById(self.task_id,"name"),CCCommonUtilsForLua:getPropById(self.task_id,"target")))
	self.gotype = CCCommonUtilsForLua:getPropById(self.task_id,"gotype")
	self.go     = CCCommonUtilsForLua:getPropById(self.task_id,"go")
	self.guide  = CCCommonUtilsForLua:getPropById(self.task_id,"guide")

	MyPrint("ChapterCell:refreshCell task_id",self.task_id)
	self.ui.m_awardButton:setTitleForState(_lang("168522"), cc.CONTROL_STATE_NORMAL)
	self.ui.m_enterButton:setTitleForState(_lang("168523"), cc.CONTROL_STATE_NORMAL)
	self.ui.m_receivedLabel:setVisible(false)

	self.ui.m_awardButton:setVisible(false)
	self.ui.m_enterButton:setVisible(false)
	self.ui.m_receivedLabel:setString(_lang("168524"))--已经领取
	self.ui.m_overSprite:setVisible(false)
	local status= tonumber(info["state"])
	if status == 0 then --不能领取
		self.ui.m_enterButton:setVisible(true)
	elseif status == 1 then 
		self.ui.m_awardButton:setVisible(true)
		self.ui.m_overSprite:setVisible(true)
	elseif status == 2 then --已经领取
		self.ui.m_receivedLabel:setVisible(true)
		self.ui.m_overSprite:setVisible(true)
	end
	local rwd = GlobalData:call("getCachedRewardData", self.reward_id)
	self.rwdData = arrayToLuaTable(rwd)
	if #self.rwdData == 0 then 
		MyPrint("ChapterCell:initReward==%s",self.reward_id)
		GlobalData:call("checkAndRequestRewardData", self.reward_id)
	else
		self:getRewardDetailBack(CCString:create(self.reward_id))
	end
end

--领取奖励
function ChapterCell:onAwardButtonClick( pSender, event)
	-- print("ChapterCell:onAwardButtonClick %s", self.task_id)
	local command = require("game.command.ChapterTaskGetRewardCommand"):create(self.task_id)
	command:send()

	local rwdArr = luaToArray(self.rwdData)
	PortActController:call("flyReward", rwdArr, true)
	local rwdInfo = RewardController:call("retReward", rwdArr)
    -- CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    --这里刷新一下 防止服务器不推送 任务状态
    ChapterController.getInstance():setTaskStatus(true)
	-- body
	self.ui.m_awardButton:setVisible(false)
	self.ui.m_receivedLabel:setVisible(true)
end

function ChapterCell:onEnterButtonClick(pSender, event)
	if self.guide == nil or self.guide == "" then
		CCCommonUtilsForLua.jumpToTarget(self.gotype, self.go)
	end
	PopupViewController:call("removeAllPopupView")
end

function ChapterCell:setSelect(ref)
    MyPrint("ChapterCell:setSelect")
end

function ChapterCell:onEnter()
	 MyPrint("ChapterCell:onEnter")
    --registerScriptObserver(self, self.setSelect, "dragonPreviewCell_touched")
    --CCCommonUtilsForLua:setButtonTitle(self.ui.m_tileLabel, _lang("167548"))
    local function onGetRwdDetailBack( ref )
        self:getRewardDetailBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function  ChapterCell:getRewardDetailBack( ref )
	if nil == ref then 
		-- print("ChapterCell:getRewardDetailBack ref is nil")
		return 
	end
	-- print("what is ref ",tostring(ref))

	local rwdId = ref:getCString()
	-- print("getRewardDetailBack = %s",rwdId)
	if tonumber(self.reward_id) ~= tonumber(rwdId) then

		return 
	end

	local rwd = GlobalData:call("getCachedRewardData", self.reward_id)
	self.rwdData = arrayToLuaTable(rwd)
	-- dump(self.rwdData,"ChapterCell:getRewardDetailBack")


	local size = self.ui.m_iconListNode:getContentSize()
	local w = 80
	local max = 4
	local num = 1
	for k,data in pairs(self.rwdData) do
		if k <= max then 
			local cell = require("game.chapter.ChapterRewardCell"):create(data)
			self.ui.m_iconListNode:addChild(cell)
			cell:setPosition(w * k - w * 1.5, -w + 10)
			cell:setScale(0.45)
			cell:setAnchorPoint(ccp(0.5,0.5))
			num  = data.value.num
		end
	end
	self.ui.m_awardNumLabel:setString("X"..tostring(num))
end

function ChapterCell:onExit()
   -- unregisterScriptObserver(self, "dragonPreviewCell_touched")
   CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end



return ChapterCell