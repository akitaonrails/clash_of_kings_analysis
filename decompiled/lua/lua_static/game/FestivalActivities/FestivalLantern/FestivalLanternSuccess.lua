local FestivalLanternSuccess = class("FestivalLanternSuccess", function( )
	  return PopupBaseView:create()
end)
FestivalLanternSuccess.__index = FestivalLanternSuccess

function FestivalLanternSuccess:create(data)
	local view = FestivalLanternSuccess.new()
	Drequire("game.FestivalActivities.FestivalLantern.FestivalLanternSuccess_ui"):create(view, 0)
	if view:initNode(data) then return view end
end

function FestivalLanternSuccess:initNode(data)
	self:call("setModelLayerOpacity", 30)
	self.data = data
	if table.isNilOrEmpty(data) or table.isNilOrEmpty(data.rewardArr) then return false end
	self.ctrl = require("game.FestivalActivities.FestivalLantern.FestivalLanternController"):getInstance()
	-- self.isBigReward = data.rewardType == "S"
	self.consolationReward = data.rewardType == "C" -- 安慰奖
	self.showbTitle2 = self.consolationReward or data.isAllReceived 
	self:initParticale()
	local titleStr = self.showbTitle2 and getLang("52665595") or getLang("169846")
	self.ui.m_lbTitle:setString(titleStr)
	local subStr = data.isAllReceived and getLang("52665594") or getLang("52665593")
	self.ui.m_lbTitle2:setString(subStr)
	self.ui.m_lbTitle2:setVisible(self.showbTitle2)
	local bgStr = self.showbTitle2 and "57715_yuanxiao_bg02.png" or "57715_yuanxiao_bg01.png"
	local getBgFrame = CCLoadSprite:call("loadResource", bgStr)
	if getBgFrame then
		self.ui.m_getBg:setSpriteFrame(getBgFrame)
	end
	local rewardArr = data.rewardArr or {}
	local goodObj = rewardArr and rewardArr[1] or {}
	if goodObj and goodObj.value then
		local value = goodObj.value
		local itemId = value.itemId
		local resCount = ToolController:call("getToolInfoByIdForLua", tonumber(itemId)):call("getCNT") or 0
		local picName = CCCommonUtilsForLua:getPropByIdGroup("goods", itemId, "icon") .. ".png"
		local frame = CCLoadSprite:call("createSprite", picName)
		CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 90, true)
		self.ui.m_reward:removeAllChildren()
		self.ui.m_reward:addChild(frame)
		self.ui.m_lbAdd:setString("x".. value.rewardAdd)
	end
    return true
end

function FestivalLanternSuccess:initParticale() 
	local function createParByName(name,node)
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"  
		local particle1 = ParticleController:call("createParticleForLua", rootPath..name)
		if particle1 then 
			particle1:setContentSize(cc.size(9999, 9999))
			node:addChild(particle1)
		end
	end
	if self.showbTitle2 then
		createParByName("yuanxiao_lose_lizi.plist", self.ui.m_nodePartical)
		return
	end
	createParByName("yuanxiaohuadeng_lizi1diandian.plist", self.ui.m_nodePartical)
	-- createParByName("yuanxiaohuadeng_lizi2guang.plist", self.ui.m_nodePartical)
	createParByName("yuanxiaohuadeng_lizi3shine.plist", self.ui.m_nodePartical)
end

function FestivalLanternSuccess:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		return true
	end
	return false
end

function FestivalLanternSuccess:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		PopupViewController:call("removePopupView", self)
	end
end

function FestivalLanternSuccess:onClickSure()
	local rewardArr = self.data.rewardArr or {}
	createTableFlyReward(rewardArr)
	if self.data.okFunc then
		self.data.okFunc()
	end
	PopupViewController:call("removePopupView", self)
end

return FestivalLanternSuccess
