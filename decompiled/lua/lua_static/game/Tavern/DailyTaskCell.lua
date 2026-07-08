local DailyTaskCell = class("DailyTaskCell",
	function()
		return cc.Layer:create()
	end
)
DailyTaskCell.__index = DailyTaskCell

function DailyTaskCell:create(idx)
	local view = DailyTaskCell.new()
	-- package.loaded["game.Tavern.DailyTaskCell_ui"] = nil
    Drequire("game.Tavern.DailyTaskCell_ui"):create(view)
	if view:initView() == false then
		return nil
	end
  	return view
end

function DailyTaskCell:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    -- registerTouchHandler(self)
    -- self:setTouchEnabled(true)
    return true
end

function DailyTaskCell:refreshCell(info, idx)
	self.m_data = info.dailyTaskData
	--MyPrint("celldata",self.m_data:getProperty("taskName"))
	self.ui.m_nameLabel:setString(_lang(self.m_data.taskName))
	self.ui.m_detailLabel:setString(_lang_1(self.m_data.description,self.m_data.maxPhase))
	local img = CCLoadSprite:call("createSprite",self.m_data.icon .. ".png") 
	self.ui.m_pictureNode:addChild(img)
	if tonumber(self.m_data.currPhase ) >= tonumber(self.m_data.maxPhase) then 
		self.m_data.currPhase = self.m_data.maxPhase
	end
	self.ui.m_progress_01Label:setString(self.m_data.currPhase .. "/" .. self.m_data.maxPhase)
	self.ui.m_progress_01Sprite:setContentSize(CCSizeMake(276 * self.m_data.currPhase / self.m_data.maxPhase,20))  
	if tonumber(self.m_data.state) == 0 then
		self.ui.m_award_01Button:setVisible(false)
		self.ui.m_goButton:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, _lang("167546"))
	else
		self.ui.m_award_01Button:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_award_01Button, _lang("167548"))
		self.ui.m_goButton:setVisible(false)
	end

	-- self.m_data.boxReward
	if self.m_data.type == 1 then
		self.rewardId = self.m_data.boxReward
	else
		self.rewardId = DailyTaskController:getInstance():getRewardBylevel(self.m_data.taskReward)
		-- self.m_data.taskReward = self.rewardId
	end
	local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
		self.rwdData = arrayToLuaTable(rwd)
	if #self.rwdData == 0 then 
		GlobalData:call("checkAndRequestRewardData", self.rewardId)
	else
		self:getRewardDetailBack(CCString:create(self.rewardId))
	end
end



function DailyTaskCell:getRewardDetailBack(ref)
	--GlobalData:call("checkAndRequestRewardData", self.m_data:getProperty("taskReward"))
	local rwdId = ref:getCString()
	if rwdId == "" then
		MyPrint("reward id is lost ")
		return 
	end
	local rwd = GlobalData:call("getCachedRewardData", rwdId)
	self.rwdData = arrayToLuaTable(rwd)
end

function DailyTaskCell:showReward( )
	dump(self.rwdData,"self.rwdData")
	if self.rwdData == nil then 
		return 
	end
	local data = luaToArray(self.rwdData)
	PortActController:call("flyReward", data, true)
    RewardController:call("retReward", data)
end

function DailyTaskCell:setSelect(ref)
end

function DailyTaskCell:onEnter()
    --registerScriptObserver(self, self.setSelect, "dragonPreviewCell_touched")
    --CCCommonUtilsForLua:setButtonTitle(self.ui.m_tileLabel, _lang("167548"))
    local function onGetRwdDetailBack( ref )
    	MyPrint("onGetRwdDetailBack")
        self:getRewardDetailBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function DailyTaskCell:onExit()
   -- unregisterScriptObserver(self, "dragonPreviewCell_touched")
   CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function DailyTaskCell:onGoButtonClick()
	PopupViewController:call("removeAllPopupView")
	DailyTaskController.getInstance():goActTarget(tostring(self.m_data.id))
end

function DailyTaskCell:onAward_01ButtonClick()
	DailyTaskController:getReward(tostring(self.m_data.id),false,0,self.m_data.type)
	self:showReward()
end

function DailyTaskCell:onHelpButtonClick()
	MyPrint("onHelpButtonClick ",self.rewardId)
	PopupViewController:call("getInstance"):call("addPopupInView", Drequire("game.Tavern.DailyTaskInfoView"):create(self.m_data))
end

function DailyTaskCell:onTouchBegan(x, y)
    return true
end

function DailyTaskCell:onTouchMoved(x, y)
end

function DailyTaskCell:onTouchEnded(x, y)
end

return DailyTaskCell