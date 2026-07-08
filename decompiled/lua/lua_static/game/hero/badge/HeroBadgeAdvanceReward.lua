local HeroBadgeLuckyDrawReward = Drequire('game.hero.badge.HeroBadgeLuckyDrawReward')
local HeroBadgeAdvanceReward = class('HeroBadgeAdvanceReward', HeroBadgeLuckyDrawReward)

function HeroBadgeAdvanceReward:create(dataList)
    local view = HeroBadgeAdvanceReward.new()
	CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    utils.getExtendClass( "Template_ui" ):create(view,"HeroBadgeLuckyDrawReward.ccbi",0,nil,true,
        {"onClickBtnDraw", "onClickBtnOK"})
    if view:initView(dataList, "") then
        return view
    end
end

function HeroBadgeLuckyDrawReward:initView(dataList, panelId)
    self.ui.m_drawMoreNode:setVisible(false)
    self.ui.m_senior10Node:setPositionX(self.ui.m_nodeBtns:getContentSize().width / 2)

    self:registerTouchFuncs()
	self.control = HeroBadgeController:getInstance()
	self.badgeModel = self.control:getBadgeModel()
	self.m_dataList = dataList
	self.m_tpe = "Senior"
	self.m_panelId = panelId --奖池Id
	self:setData(dataList)
	self:setButtonState()
    if self.gacha_type  == "3" then 
		self.ui.m_drawMoreNode:setVisible(false)
		self.ui.m_senior10Node:setPositionX(300)
    end
    -- 更新动态资源
    if CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face") then
    	CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    	self.ui.m_bgNode:removeAllChildren()
    	self.ui.m_dybg:setVisible(true)
  		self:showAnimBg()
  	else
  		self:showAnimCell( )
	end

    return true
end

return HeroBadgeAdvanceReward