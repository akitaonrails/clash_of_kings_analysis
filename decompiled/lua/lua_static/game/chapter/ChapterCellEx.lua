--[[ 
	章节任务单元格
 ]]
local ChapterCellEx = class("ChapterCellEx", function() return cc.Layer:create() end)

function ChapterCellEx:create()
	local view = ChapterCellEx.new()
	Drequire("game.chapter.ChapterCellEx_ui"):create(view)
	return view
end

function ChapterCellEx:refreshCell(info, idx)
	self.task_id    = info["id"]
	self.m_data     = info
	self.num        = info.num
	self.m_type		= info.type
	self.m_para		= info.para1 or ""
	self.reward_id  = info.taskReward
	Dprint(" ChapterCellEx:refreshCel self.reward_i = ",self.reward_id, self.num) 
	
	self.gotype = CCCommonUtilsForLua:getPropById(self.task_id,"gotype")
	self.go     = CCCommonUtilsForLua:getPropById(self.task_id,"go")
	self.guide  = CCCommonUtilsForLua:getPropById(self.task_id,"guide")

	-- 任务描述
	self.ui.m_labelTask:setString(_lang_1(CCCommonUtilsForLua:getPropById(self.task_id,"name"),CCCommonUtilsForLua:getPropById(self.task_id,"target")))
	
	-- 进度
	local _proCur = tonumber(info.num) or 0
	local _proMax = tonumber(info.targetNum) or 1
	if _proCur > _proMax then
		_proCur = _proMax
	end
	self.ui.m_labelProcess:setString(string.format("(%d/%d)", _proCur, _proMax))

	self.status = tonumber(info["state"]) or 0
	if self.status == 0 then --不能领取
		self.ui.m_sprDone:setVisible(false)
		self.ui.m_btnGet:setVisible(false)
		self.ui.m_btnGo:setVisible(true)
		self.ui.m_labelReceived:setVisible(false)
	else
		self.ui.m_sprDone:setVisible(true)
		self.ui.m_btnGo:setVisible(false)
		
		if self.status == 1 then --可领取
			self.ui.m_btnGet:setVisible(true)
			self.ui.m_labelReceived:setVisible(false)
		elseif self.status == 2 then --已经领取
			self.ui.m_btnGet:setVisible(false)
			self.ui.m_labelReceived:setVisible(true)
		end
	end

	if self.status == 2 then --已经领取
		self.ui.m_bg:setOpacity(100)
		self.ui.m_labelTask:setColor(cc.c3b(151,132,97))
		self.ui.m_labelProcess:setColor(cc.c3b(151,132,97))
		self.ui.m_labelReward:setColor(cc.c3b(151,132,97))
	else
		self.ui.m_bg:setOpacity(180)
		self.ui.m_labelTask:setColor(cc.c3b(184,172,132))
		self.ui.m_labelProcess:setColor(cc.c3b(184,172,132))
		self.ui.m_labelReward:setColor(cc.c3b(184,172,132))
	end
	local rwd = GlobalData:call("getCachedRewardData", self.reward_id)
	self.rwdData = arrayToLuaTable(rwd)
	if #self.rwdData == 0 then 
		Dprint("ChapterCellEx:initReward==%s",self.reward_id)
		GlobalData:call("checkAndRequestRewardData", self.reward_id)
	else
		self:getRewardDetailBack(CCString:create(self.reward_id))
	end
end

function ChapterCellEx:getState(  )
	return self.status
end

function ChapterCellEx:getGuideNode(  )
	return self.ui.m_nodeBtn
end

-- 点击领取
function ChapterCellEx:onClickBtnGet( pSender, event)
	Dprint("ChapterCellEx:onClickBtnGet %s", self.task_id)
	local command = require("game.command.ChapterTaskGetRewardCommand"):create(self.task_id)
	command:send()
	
	local rwdArr = luaToArray(self.rwdData)
	PortActController:call("flyReward", rwdArr, true)
	local rwdInfo = RewardController:call("retReward", rwdArr)
    -- CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    --这里刷新一下 防止服务器不推送 任务状态
    ChapterController.getInstance():setTaskStatus(true)

	self.ui.m_bg:setOpacity(100)
	self.ui.m_btnGet:setVisible(false)
	self.ui.m_labelReceived:setVisible(true)
	
end

-- 点击前往
function ChapterCellEx:onClickBtnGo(pSender, event)
	PopupViewController:call("removeAllPopupView")
	if self.guide == nil or self.guide == "" then
		local _canGo = true
		if self.m_type == "2" and self.m_para ~= "" then	--造兵任务
			local _buildid = FunBuildController:call("getMaxLvBuildByType", tonumber(self.go))
			if _buildid == 0 then	--未找到该建筑
				local _buildName = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","building",self.go,"name"))
				local _armName = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","arms",self.m_para,"name"))
				-- 10010021=需要先建造{0}才可以训练{1}！
				LuaController:flyHint("", "", getLang("10010021", _buildName, _armName))
				_canGo = false
			end
		end

		if _canGo then
			CCCommonUtilsForLua.jumpToTarget(self.gotype, self.go)
		end

	end
	LogController:sendBiEvent("ChapterTaskGoto", {TaskId = self.task_id})
end

function ChapterCellEx:onEnter()
	 Dprint("ChapterCellEx:onEnter")
    --registerScriptObserver(self, self.setSelect, "dragonPreviewCell_touched")
    --CCCommonUtilsForLua:setButtonTitle(self.ui.m_tileLabel, _lang("167548"))
    local function onGetRwdDetailBack( ref )
        self:getRewardDetailBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function  ChapterCellEx:getRewardDetailBack( ref )
	if nil == ref then 
		-- print("ChapterCellEx:getRewardDetailBack ref is nil")
		return 
	end
	Dprint("what is ref ",tostring(ref))

	local rwdId = ref:getCString()
	Dprint("getRewardDetailBack = %s",rwdId)
	if tonumber(self.reward_id) ~= tonumber(rwdId) then
		return 
	end

	local rwd = GlobalData:call("getCachedRewardData", self.reward_id)
	self.rwdData = arrayToLuaTable(rwd)
	-- dump(self.rwdData,"ChapterCellEx:getRewardDetailBack")

	self.ui.m_nodeRewards:removeAllChildren()
	local size = self.ui.m_nodeRewards:getContentSize()
	local w = 40
	local max = 1
	local num = 1
	for k,data in pairs(self.rwdData) do
		if k <= max then 
			local cell = Drequire("game.chapter.ChapterRewardCell"):create(data)
			self.ui.m_nodeRewards:addChild(cell)
			cell:setPosition(w * k - w * 1.5-40, -w - 15)
			cell:setScale(0.3)
			cell:setAnchorPoint(ccp(0.5,0.5))
			num = data.value.num
		end
	end
	self.ui.m_labelReward:setString("x"..tostring(num))
end

function ChapterCellEx:onExit()
   CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return ChapterCellEx