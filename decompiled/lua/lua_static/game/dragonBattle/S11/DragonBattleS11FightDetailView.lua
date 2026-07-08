-- s11对战列表详情页
local DragonBattleS11FightDetailView = class("DragonBattleS11FightDetailView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS11FightDetailView:create(params)
	local view = DragonBattleS11FightDetailView.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11FightDetailView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function DragonBattleS11FightDetailView:initView(params)
	self.params = params
	self.tipDialogs = {"52525644","52525645","52525646","52525647","52525648"}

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

	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()

	local teams = self.params.teams
	local fightTypeStr = self.params.fightType == "1" and getLang("52525572") or getLang("52525571")
	self.ui.m_lbDesc:setString(fightTypeStr)
	for index = 1, 2 do
		local keyStr = string.format("m_lb%d_", index)
		local teamData = teams[index]
		self.ui[keyStr.."1"]:setString(string.format("#%s %s", teamData.serverId, teamData.abbr))
		self.ui[keyStr.."2"]:setString(teamData.score)
		self.ui[keyStr.."3"]:setString(teamData.killNum)
		local mvpName = string.isNilOrEmpty(teamData.mvpName) and "-" or teamData.mvpName
		if string.len(mvpName)>10 then
			mvpName = CCCommonUtilsForLua:call("subStrByUtf8",mvpName,0,10)
			mvpName = mvpName .. "..."
		end
		self.ui[keyStr.."4"]:setString(mvpName)
	end
	self.m_touchIconIdx = 0
	self.sprCount = 5
	return true
end

function DragonBattleS11FightDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end
	for index = 1, 7 do
		local tName = index > self.sprCount and string.format("m_lb%d_4", index-self.sprCount) or "m_pSpr"..index 
		if isTouchInside(self.ui[tName], x, y) then
			self.m_tp = ccp(x, y)
			self.m_tt = GlobalData:call("getTimeStamp")
			self.m_touchIconIdx = index
			self:scheduleUpdTip()
			return true
		end
	end
	return false
end

function DragonBattleS11FightDetailView:onTouchEnded(x, y)
	if self.m_touchIconIdx > 0 then
		local touchIconIdx = -1
		for index = 1, 7 do
			local tName = index > self.sprCount and string.format("m_lb%d_4", index-self.sprCount) or "m_pSpr"..index 
			if isTouchInside(self.ui[tName], x, y) then
				touchIconIdx = index
				break
			end
		end
		self.m_touchIconIdx = touchIconIdx
	end
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then 
		self.m_touchIconIdx = 0
		return 
	end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	if self.m_touchIconIdx == 0 and self.ui.m_tipsNode:isVisible() == false then
		self:call("closeSelf")
	else
		self.m_touchIconIdx = 0
	end
end

function DragonBattleS11FightDetailView:onCloseButtonClick()
	self:call("closeSelf")
end

function DragonBattleS11FightDetailView:scheduleUpdTip()
	self:unscheduleUpdTip()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
		if not tolua.isnull(self) then
			self:updTip(dt) 
        end
	end, 1, false)
end

function DragonBattleS11FightDetailView:unscheduleUpdTip()
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
end

function DragonBattleS11FightDetailView:updTip()
	self.ui.m_tipsNode:setVisible(self.m_touchIconIdx ~= 0)
	if self.m_touchIconIdx == 0 then
		self:unscheduleUpdTip()
		return
	end
	if self.m_touchIconIdx > 0 then
		if self.m_touchIconIdx > self.sprCount then
			local idx = self.m_touchIconIdx - self.sprCount
			local lbName = string.format("m_lb%d_4", idx)
			local posX = idx == 1 and  25 or 220
			self.ui.m_tipsNode:setPosition(ccp(posX,self.ui[lbName]:getPositionY()-20))
			local teamData = self.params.teams[idx]
			local mvpName = string.isNilOrEmpty(teamData.mvpName) and "-" or teamData.mvpName
			self.ui.m_tipsDesContentTxt:setString(mvpName)
		else
			self.ui.m_tipsNode:setPosition(ccp(0,self.ui["m_pSpr"..self.m_touchIconIdx]:getPositionY()))
			self.ui.m_tipsDesContentTxt:setString(getLang(self.tipDialogs[self.m_touchIconIdx]))
		end
	end
end

return DragonBattleS11FightDetailView