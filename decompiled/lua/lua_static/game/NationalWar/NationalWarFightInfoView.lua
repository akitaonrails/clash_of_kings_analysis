local NationalWarFightInfoView =
	class(
	"NationalWarFightInfoView",
	function()
		return PopupBaseView:create()
	end
)
NationalWarFightInfoView.__index = NationalWarFightInfoView

-- 八国国战战场整个战场状态
local warState = {
	statePrepare = 1,
	stateFight = 2
}

function NationalWarFightInfoView:create()
	local view = NationalWarFightInfoView.new()
	Drequire("game.NationalWar.NationalWarFightInfoView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function NationalWarFightInfoView:initView()
	self.nationalWarController = require("game.NationalWar.NationalWarController").getInstance()

	CCLoadSprite:call("doResourceByCommonIndex", 7, true)

	self.m_tab = -1
	self.m_state = 1

	self.ui.m_lblAltar1:setString("祭坛1")
	self.ui.m_lblAltar2:setString("祭坛2")
	self.ui.m_lblFightServerName:setString(_lang("112127"))
	self.ui.m_lblFightServerOccupyTime:setString(_lang("138338"))
	self.ui.m_lblPointsRewardDes:setString(_lang("165219"))
	self.ui.m_topNode:setVisible(false)
	
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBackToOwn, _lang("169780"))

	self:sendCmdGetData()
	return true
end

function NationalWarFightInfoView:onBtnExplore()
	if self.m_tab == 0 then
		return
	end
	self.m_tab = 0
	self.ui.m_BtnAltar1:setEnabled(false)
	self.ui.m_BtnAltar2:setEnabled(true)
	self:setFightInfoView()
end

function NationalWarFightInfoView:onBtnKingBuff()
	if self.m_tab == 1 then
		return
	end
	self.m_tab = 1
	self.ui.m_BtnAltar1:setEnabled(true)
	self.ui.m_BtnAltar2:setEnabled(false)
	self:setFightInfoView()
end

function NationalWarFightInfoView:setFightInfoView()
	self.ui:setTableViewDataSource("m_fightListTableView", self.m_dataRank)
	self.ui:setTableViewDataSource("m_scoreListTableView", self.m_dataAward)
end

function NationalWarFightInfoView:reloadData(params)
	local tbl = dictToLuaTable(params)
	dump(tbl, "NationalWarFightInfoView.reloadData", 10)
	self.m_state = tonumber(tbl.state) -- 活动状态（1，战备 2.争夺）
	self.m_endTime1 = tonumber(tbl.endtime) -- 当前状态结束时间
	self:update1(0)
	
	self.m_dataRank = {}
	self.m_dataAward = {}
	if tbl.prepare and tbl.prepare.task then
		self.m_dataSelfTask = tbl.prepare.task
		self.m_dataKingTask = tbl.prepare.task
	end
	if tbl.fight and tbl.fight.rank then
		self.m_dataRank = tbl.fight.rank
	end
	if tbl.fight and tbl.fight.award then
		self.m_point = tonumber(tbl.fight.score)
		for k, v in pairs(tbl.fight.award) do
			local oneData = {}
			oneData["awardId"] = v.awardId
			if k - 1 > 0 then
				oneData["rewardMin"] = tbl.fight.award[k-1].score
			else
				oneData["rewardMin"] = "0"
			end
			oneData["rewardMax"] = v.score
			oneData["costPoint"] = self.m_point
			if tonumber(v.state) == 1 then -- 未领取
				oneData["isGet"] = false
			else
				oneData["isGet"] = true
			end
			table.insert( self.m_dataAward, #self.m_dataAward+1, oneData )
		end
	end

	self:setFightInfoView()
end

function NationalWarFightInfoView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString("一级圣坛")

	local function callback1(params)
		self:reloadData(params)
	end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "dragonWorld.info")
	self.m_entryId1 =
		self:getScheduler():scheduleScriptFunc(
		function(dt)
			self:update1(dt)
		end,
		1,
		false
	)
end

function NationalWarFightInfoView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonWorld.info")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId1)
end

function NationalWarFightInfoView:update1(dt)
	if self.m_endTime1 then
		local now = getTimeStamp() * 1000
		local delayTime = 3000 -- 延迟3s发送命令
		if now > self.m_endTime1 + delayTime then
			self.m_endTime1 = now
		end
		local leftTime = self.m_endTime1 - now
		if leftTime <= 0 then
			self:sendCmdGetData()
		end

		if self.m_state == 1 then
			self.ui.m_lblFightEndTime:setString(self:getStateText() .. ":" .. format_time((0)/1000))
		else
			self.ui.m_lblFightEndTime:setString(self:getStateText() .. ":" .. format_time((leftTime)/1000))
		end
	end
end

function NationalWarFightInfoView:getStateText()
	local str = ""
	if self.m_state == warState.statePrepare then
		str = _lang("3200012")
	elseif self.m_state == warState.stateFight then
		str = _lang("165146")
	else
		str = _lang("3200012")
	end
	return str
end

function NationalWarFightInfoView:sendCmdGetData()
	-- 请求命令
	self.nationalWarController:reqCombatPhase()
end

function NationalWarFightInfoView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function NationalWarFightInfoView:onTipBtnClick()
	LuaController:call("showFAQ", "45303")
end

function NationalWarFightInfoView:onClickBackToOwn()
	LuaController:flyHint("", "", getLang("114078"))
	PopupViewController:call("removePopupView", self)
end

function NationalWarFightInfoView:onControlButtonFightInfo()
	local params = {}
    params.title = getLang("102271")
    params.info = getLang("4510022") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function NationalWarFightInfoView:onControlButtonPointsInfo()
	local params = {}
    params.title = getLang("102271")
    params.info = getLang("4510022") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return NationalWarFightInfoView
