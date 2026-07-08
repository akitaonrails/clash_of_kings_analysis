local DragonWarmUpManagerCell = class("DragonWarmUpManagerCell",
	function()
		return cc.Layer:create()
	end
)

--未出战
local NOT_JOIN_BATTLE = 0
--出战
local JOIN_BATTLE = 1
--战斗中
local BATTLEING = 2

function DragonWarmUpManagerCell:create()
	local view = DragonWarmUpManagerCell.new()
	Drequire("game.dragonWarmUpBattle.DragonWarmUpManagerCell_ui"):create(view)
	return view
end

function DragonWarmUpManagerCell:refreshCell(info, idx)
	dump(info,"hxq info is")
	self.m_info = info
	self.parView = info.parent

	if self.m_info == nil then return true end
	self.uid = self.m_info.uid
	self.ui.m_nameLabel:setString(self.m_info.name)
	self.ui.m_powerLabel:setString(CC_CMDITOA(self.m_info.power))

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local uid = playerInfo:getProperty("uid")
	if self.m_info.uid == uid then
		self.ui.m_nameLabel:setColor(cc.c3b(255, 203, 0))
		self.ui.m_powerLabel:setColor(cc.c3b(255, 203, 0))
	else
		self.ui.m_nameLabel:setColor(cc.c3b(189, 176, 131))
		self.ui.m_powerLabel:setColor(cc.c3b(189, 176, 131))
	end

	self.ui.m_battleBtn:setVisible(not self.m_info.isSelected)
	self.ui.m_cancelBtn:setVisible(self.m_info.isSelected)

	self.isSelected = self.m_info.isSelected


	self.ui.m_iconNode:removeAllChildren()
	local picPath = self.m_info.pic
	if (picPath == "") then
		picPath = "g044.png"
	else
		picPath = picPath .. ".png"
	end

	local icon = CCLoadSprite:call("createSprite", picPath, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
	CCCommonUtilsForLua:setSpriteMaxSize(icon, 57, true)
	self.ui.m_iconNode:addChild(icon)

	local picVer = self.m_info.picVer
	if (CCCommonUtilsForLua:call("isUseCustomPic", picVer)) then
		self.m_headImgNode = HFHeadImgNode:call("create")

		local uid = info:getProperty("uid")
		local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer)
		self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_iconNode, picUrl, 1.0, 57, true)
	end

	local rankIcon = "Alliance_R" .. self.m_info.rank .. ".png"
	self.ui.m_rankSpr:setSpriteFrame(CCLoadSprite:call("loadResource", rankIcon))

end

function DragonWarmUpManagerCell:onEnter()
	local function callback1(param) self:successCallbak(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg.DragonWarmUpManagerCell.callback")
end

function DragonWarmUpManagerCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.DragonWarmUpManagerCell.callback")
end

function DragonWarmUpManagerCell:successCallbak(param)
	local pCStr = tolua.cast(param, "CCString")
	if pCStr then
		if self.waitNode then
			self.waitNode:call("remove")
			self.waitNode = nil
		end

		local uid = pCStr:getCString()
		if self.m_info.uid ~= uid then return end

		self.m_info.fight = (self.m_info.fight == 0 and 1 or 0)

		self.ui.m_battleBtn:setVisible(not self.ui.m_battleBtn:isVisible())
		self.ui.m_cancelBtn:setVisible(not self.ui.m_cancelBtn:isVisible())
		local data = DragonWarmUpManager:getManagerData()
		if self.m_info.fight == 0 then
			data.selectNum = data.selectNum - 1
		else
			data.selectNum = data.selectNum + 1
		end
		self.parView:updateManagerTxt(uid,self.m_info.fight)
	end
end

function DragonWarmUpManagerCell:onClickBatlle()
	if self.parView.canSelect == false then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("140141"))
		return
	end

	if self.parView.isInBattle == false then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("5200037"))
		return
	end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo:call("isInAlliance") then
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		local rank = allianceInfo:getProperty("rank")
		if rank < 4 then
			YesNoDialog:show(getLang("E100119"))
			return
		end
	end

	self.waitNode = GameController:call("showWaitInterface1", self.ui.m_battleBtn)
	local state = self.isSelected and 0 or 1
	DragonWarmUpManager:sendMamberAdjust(self.uid,state)
end

function DragonWarmUpManagerCell:onCancelBatlle()
	if self.parView.isInBattle == false then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("5200037"))
		return
	end
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo:call("isInAlliance") then
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		local rank = allianceInfo:getProperty("rank")
		if rank < 4 then
			YesNoDialog:show(getLang("E100119"))
			return
		end
	end

	self.waitNode = GameController:call("showWaitInterface1", self.ui.m_cancelBtn)
	local state = self.isSelected and 0 or 1
	DragonWarmUpManager:sendMamberAdjust(self.uid,state)
end

return DragonWarmUpManagerCell