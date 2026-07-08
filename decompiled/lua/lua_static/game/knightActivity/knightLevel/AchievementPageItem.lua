local AchievementPageItem = class("AchievementPageItem",cc.Node)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
function AchievementPageItem:ctor(info)
	utils.getExtendClass( "Template_ui" ):create(self,"KnightActAchievementPageItem.ccbi",0,nil,true,{"onClickSelf"})
    self:initNode(info)   
end

function AchievementPageItem:initNode(info)
	self.m_info = info
	self.controller = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
	self.ui.m_nameLbl:setString(getLang(info.name))
	local iconNmae = info.icon .. ".png"
	local sf = utils.getSafeSpriteFrame(iconNmae,"ICON_tupo.png")
	self.ui.m_iconSpr:setSpriteFrame(sf)
	self.ui.m_unlockNode:setVisible(false)
	if not info.state and info.show == "1" then		
		self.ui.m_unlockNode:setVisible(true)
		self.ui.m_iconSpr:setColor(cc.c3b(127,127,127))
		self.ui.m_unlockLbl:setString(getLang("133088"))
	end

	if info.show == "0" then
		self.ui.m_iconSpr:setBlendFunc(cc.blendFunc(gl.ZERO, gl.ONE_MINUS_SRC_ALPHA))
		self.ui.m_unOpenNode:setVisible(true)
	else
		self.ui.m_unOpenNode:setVisible(false)
	end
	self.ui.m_redDotSpr:setVisible(not self.m_info.isReward and self.m_info.state)
end

function AchievementPageItem:onEnter()
	registerScriptObserver(self,self.updateDot,KnightActConstData.NOTIFI.updateRedDotNum)
end

function AchievementPageItem:onExit()
	unregisterScriptObserver(self,KnightActConstData.NOTIFI.updateRedDotNum)
end

function AchievementPageItem:updateDot()
	self.ui.m_redDotSpr:setVisible(not self.m_info.isReward and self.m_info.state)
end

function AchievementPageItem:onClickSelf( )
	if self.m_info.show == "0" then
		CCCommonUtilsForLua:call("flyHint","","",getLang("169964"))--169964=敬请期待
		return
	end
	local view = Drequire("game.knightActivity.knightLevel.KnightActAchInfoView").new(self.m_info)
	PopupViewController:addPopupView(view)
end

return AchievementPageItem