local SamuraiShareNode = class("SamuraiShareNode", Drequire("game.FestivalActivities.FestivalActivitiesShareNode"))

function SamuraiShareNode:create(actId)
	local node = SamuraiShareNode.new(actId)
	if node:initNode() then return node end
end

function SamuraiShareNode:initNode()
	CCLoadSprite:call("loadDynamicResourceByName", "SamuraiShodown_face")
	
	--添加美术字
	-- local wordArtPath = "" .. CCCommonUtilsForLua:call("getLanguage") .. ".png"
	-- local sf = CCLoadSprite:call("getSF", titlePath)
	-- if sf == nil then
	-- 	wordArtPath = "_en.png"
	-- end
	-- local wordArtSpr = CCLoadSprite:createSprite(wordArtPath)
	-- wordArtSpr:setScale(455 / wordArtSpr:getContentSize().width)
	-- wordArtSpr:setPosition(cc.p(0, -105))

	-- 背景图
	-- if GlobalData:call("isChinaPlatForm") then
	-- 	local bgSpr_cn = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("BG_Samurai_ad_share_CH.png")
	-- 	if bgSpr_cn then
	-- 		self.ui.m_bgSpr:setSpriteFrame(bgSpr_cn)
	-- 	end
	-- else
	-- 	local bgSpr_common = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("BG_Samurai_ad_share.png")
	-- 	if bgSpr_common then
	-- 		self.ui.m_bgSpr:setSpriteFrame(bgSpr_common)
	-- 	end
	-- end

	-- 对话框位置
	local viewSize = self.ui.m_dialogNode:getContentSize()
	local pX = self.ui.m_bgNode:getPositionX() - viewSize.width/2
	local pY = self.ui.m_bgNode:getPositionY()
	self.ui.m_speakNode:setPosition(cc.p(pX, pY))

	-- 分享按键sprite设置
	local frameNormal = cc.SpriteFrameCache:getInstance():getSpriteFrame("BTN_Samurai_normal.png")
	local frameDisabled = cc.SpriteFrameCache:getInstance():getSpriteFrame("BTN_Samurai_gray.png")
	if frameNormal and frameDisabled then
		self.ui.m_shareBtn:setBackgroundSpriteFrameForState(frameNormal, CCControlStateNormal)
		self.ui.m_shareBtn:setBackgroundSpriteFrameForState(frameNormal, CCControlStateHighlighted)
		self.ui.m_shareBtn:setBackgroundSpriteFrameForState(frameDisabled, CCControlStateDisabled)
	end

	self.ui.m_shareBtn:setEnabled(true)

	return true
end

return SamuraiShareNode