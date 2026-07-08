-- @Author: yanwei
-- @Date:   2020-09-16 15:47:57
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-16 16:47:33
-- 开宝箱cell
local FTChestUseViewCell = class('FTChestUseViewCell', CCTableViewCell)

function FTChestUseViewCell:create(  )
	local view = FTChestUseViewCell.new()
	CCBLoadFile('FTChestUseViewCell', view)
	view:initView()
	return view
end

function FTChestUseViewCell:initView(  )
	
end

function FTChestUseViewCell:refreshCell( info, idx, tpe )
	self.m_info = info
	self.m_idx = idx
	self.m_tpe = tpe
	self.m_ftNode:setVisible(tpe == 1)
	self.m_badgeNode:setVisible(tpe == 2)
	self.m_goods:setVisible(tpe == 7)
	
	if tpe == 1 then
		local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
		FTIconBase:setNormalPros({
			icon = self.m_icon, 
			bg = self.m_kuang_bg, 
			name_pos = self.m_labDes, 
			pros = self.m_prosNode,
		}, info)
		local baseConfig = info.baseConfig
		local quality = baseConfig.quality -- 品质
		FTIconBase:setNameColor(self.m_labDes, quality)
	elseif tpe == 2 then
		local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
		HeroBadgeItemBase:setNormalPros({
			name = self.m_labDes,
			icon = self.m_badgeIcon,
			star = self.m_badgeStar,
			colorCell = self.m_badgeColor,
		}, info)
	end
	self.m_labCount:setString('+1')

	if tpe == 7 then 
		self.m_bgQuality:setDisplayFrame(CCLoadSprite:call('loadResource', self.m_info.bgPath))
		CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_bgQuality, 50, true)
		local icon = cc.Sprite:create()
		icon:setTag(1001)
		self.m_goods:removeChildByTag(1001)
		self.m_goods:addChild(icon)
		icon:setDisplayFrame(CCLoadSprite:call('loadResource', self.m_info.iconPath))
		CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 50, true)
		self.m_labCount:setString("+"..self.m_info.count)
		self.m_labDes:setString(self.m_info.name)
	end
end

function FTChestUseViewCell:onClickSelf(  )
	--阵法 190015=确定
	local FTDetailView = Drequire('game.formationTrain.main.FTDetailView')
	local view = FTDetailView:create(self.m_info, {btn1 = {title = getLang('190015'), close = false}, title = getLang('9711885')})
	PopupViewController:addPopupView(view)
end

function FTChestUseViewCell:onClickBadge()
	-- 信物
	local view = Drequire('game.hero.badge.HeroBadgeDetailView'):create(self.m_info)
	view:setBtnVisible(false)
    PopupViewController:addPopupView(view)
end

return FTChestUseViewCell