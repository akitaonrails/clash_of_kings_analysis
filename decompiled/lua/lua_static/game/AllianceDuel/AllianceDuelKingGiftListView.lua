-- 联盟对决盟主封赏列表界面
local AllianceDuelKingGiftListView = class("AllianceDuelKingGiftListView",
	function()
		return PopupBaseView:create()
	end
)
AllianceDuelKingGiftListView.__index = AllianceDuelKingGiftListView

function AllianceDuelKingGiftListView:create(params)
	local view = AllianceDuelKingGiftListView.new()
	Drequire("game.AllianceDuel.AllianceDuelKingGiftListView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function AllianceDuelKingGiftListView:initView(params)
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.m_curState = params
	self:getRewardData()
	if self.m_curState ~= "uf_sleep" 
		and self.m_curState ~= "uf_prepare" 
		and self.m_curState ~= "uf_match" then
			self:sendCmdGetData()
	end
	
	return true
end

-- 结算期可封赏
function AllianceDuelKingGiftListView:sendCmdGetData()
	self.adCtrl:requestData(self.adCtrl:getMsgStr("viewAward"))
end

-- 奖励数据
function AllianceDuelKingGiftListView:getRewardData()
	self.m_rewardData = {{},{},{},{}}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("unifight_award_reward")
    if xmlData then
        for k,v in pairs(xmlData) do
			local oneData = v
			oneData.curState = self.m_curState
			oneData.curNum = 0 -- 当前封赏次数
			oneData.active = 0 -- 当前是否可封赏
			table.insert( self.m_rewardData[4-tonumber(v.flag)], #self.m_rewardData[4-tonumber(v.flag)] + 1, oneData )
        end
	end
	self.ui:setTableViewDataSource("m_listTableView", self.m_rewardData)
	self.ui.m_lblWinTimes:setString(getLang("624028", 0))
	self.ui.m_lblLeftTimes:setString(getLang("624029", 3))		
	-- dump(self.m_rewardData, "AllianceDuelKingGiftListView:getRewardData", 10)
end

function AllianceDuelKingGiftListView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "MsgAllianceDuelViewAwardCommand")

	registerScriptObserver(self, self.sendCmdGetData, "MsgAllianceDuelAwardCommand")
end

function AllianceDuelKingGiftListView:onExit()
	unregisterScriptObserver(self, "MsgAllianceDuelViewAwardCommand")
	unregisterScriptObserver(self, "MsgAllianceDuelAwardCommand")
end

function AllianceDuelKingGiftListView:updateView(params)
	local tbl = dictToLuaTable(params)
	dump(tbl, "AllianceDuelKingGiftListView:updateView1", 10)
	
	if tbl.rewardAry then
		local winTimes = tonumber(tbl.win) or 0
		winTimes = math.min(winTimes, 3)
		local updateData = self.m_rewardData[4-winTimes]
		if self.m_curState == "uf_award" then -- 封赏期请求封赏数据
			updateData.active = 1
		end
		
		for i=1, #updateData do
			local v = updateData[i]
			if self.m_curState == "uf_award" then -- 封赏期请求封赏数据
				v.active = 1 -- 激活赏赐
				v.m_curState = self.m_curState
			end
			for i=1, #tbl.rewardAry do
				if v.id == tbl.rewardAry[i].id then
					v.curNum = tonumber(tbl.rewardAry[i].num) or 0
					-- dump(v.curNum, "AllianceDuelKingGiftListView:updateView2", 10)
					if v.curNum >= tonumber(v.limitNum) then
						v.active = 0 
					end
				end
			end
		end	
		self.ui.m_lblWinTimes:setString(getLang("624028", winTimes))
		local leftTimes = 3 - self.adCtrl.m_curRound
		if self.m_curState == "uf_wait" or self.m_curState == "uf_award" then
			leftTimes = 0
		end
		self.ui.m_lblLeftTimes:setString(getLang("624029", leftTimes))		
	end
	self.ui:setTableViewDataSource("m_listTableView", self.m_rewardData)
end

function AllianceDuelKingGiftListView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return AllianceDuelKingGiftListView
