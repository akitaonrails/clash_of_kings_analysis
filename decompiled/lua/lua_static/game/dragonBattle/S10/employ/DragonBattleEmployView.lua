-- 巨龙战役佣兵入场信息页
local DragonBattleEmployView = class("DragonBattleEmployView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleEmployView:create(params)
	local view = DragonBattleEmployView.new()
	Drequire("game.dragonBattle.S10.employ.DragonBattleEmployView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	end
end

function DragonBattleEmployView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_face")
	self.params = params
	if not self.params then
		return false
	end
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()

	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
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

	self:setView()

	return true
end

function DragonBattleEmployView:setView( )
	local ownerInfo = self.params.ownerInfo
	if ownerInfo then
		self.dbs8Ctrl:setAllianceFlag(ownerInfo.icon, self.ui.m_leftFlagNode, 145)
		self.ui.m_leftKingdom:setString(string.format("#%s %s",ownerInfo.kingId, ownerInfo.abbr))
		self.ui.m_leftKingdom:setVisible(true)
	end
	local enemyInfo = self.params.enemy
	local enemyDescStr = getLang("52525597")
	local iconStr = ""
	if enemyInfo then
		iconStr = enemyInfo.icon
		enemyDescStr = string.format("#%s %s",enemyInfo.kingId, enemyInfo.abbr)
	end
	self.dbs8Ctrl:setAllianceFlag(iconStr, self.ui.m_rightFlagNode, 145)
	self.ui.m_rightKingdom:setString(enemyDescStr)
	self.ui.m_rightNode:setVisible(true)

	local descStr = ""
	local showEnter = false
	local now = getWorldTime()
	local fightBeginTime = self.params.fightBeginTime
	local fightEndTime = atoi(self.params.fightEndTime)
	local showTimelb = false
	if string.isNilOrEmpty(fightBeginTime) == false and fightBeginTime ~= "0" then
		fightBeginTime = tonumber(fightBeginTime) / 1000
		fightEndTime = tonumber(fightEndTime) / 1000
		self.fightBeginTime = fightBeginTime
		self.fightEndTime = fightEndTime
		if fightEndTime > now then
			if fightBeginTime > now then
				descStr = getLang("52525638")-- 比赛倒计时
				showTimelb = true
			else 
				showEnter = true -- 140364=比赛中
			end
		else
			self.ui.m_btnEnd:setVisible(true) -- 本轮已结束
		end
	else
		descStr = getLang("52525639")-- 比赛时间未确定
	end
	self.ui.m_descLabel:setVisible(descStr ~= "")
	self.ui.m_descLabel:setString(descStr)
	self.ui.m_timeLabel:setVisible(showTimelb)
	self.ui.m_pTime:setVisible(not showEnter)
	self.ui.m_btnEmployEnter:setVisible(showEnter)

	-- local employeeCanJoin = AllianceManager:call("getInstance"):call("getEmployeeCanJoin")
	local employEnterRedCount = self.dbs11Ctrl:getRedPointCount("db_userEmployee")
	self.ui.m_sprRedPot:setVisible(employEnterRedCount>0)

	self:updateTime(0)
end

function DragonBattleEmployView:updateTime(t)
	if not self.fightBeginTime then return end
	local now = getWorldTime()
	local left = self.fightBeginTime - now
	if left > 0 then
		self.ui.m_timeLabel:setString(CC_SECTOA(left))
	end
end

function DragonBattleEmployView:onEnter()
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
end

function DragonBattleEmployView:onExit()
    if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function DragonBattleEmployView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchLayer, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	else
		if not (isTouchInside(self.ui.m_btnIRuleDes, x, y) or isTouchInside(self.ui.m_btnEmployEnter, x, y) ) then
			self.ui.m_desNode:setVisible(false)
		end
	end

	return false
end

function DragonBattleEmployView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:onCloseButtonClick()
end

function DragonBattleEmployView:onClickRuleDes()
	self.ui.m_desNode:setVisible(true)
end

function DragonBattleEmployView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

-- 雇佣进入
function DragonBattleEmployView:onEmployEnterBtnClick()
	self.ui.m_sprRedPot:setVisible(false)
	self.dbs11Ctrl:setRedPointCount("db_userEmployee", 0, 1)
	if self.fightEndTime and (self.fightEndTime - getWorldTime()) <= 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525448"))
		return
	end

	local employeeCanJoin = AllianceManager:call("getInstance"):call("getEmployeeCanJoin")
	if not employeeCanJoin then
		self:onClickRuleDes()
		return
	end
	local dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	dbs10Ctrl:employeeEnterBattle("")
end

return DragonBattleEmployView