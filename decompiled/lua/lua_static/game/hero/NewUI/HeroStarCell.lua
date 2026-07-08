local HeroStarCell = class("HeroStarCell", function (  )
	return cc.Node:create()
end)

function HeroStarCell:ctor( heroId, lv)
	self.heroId = heroId 
	self.lv = lv
end

function HeroStarCell.create( heroId, lv ,nowstar)
	-- body
	local ret = HeroStarCell.new(heroId, lv,nowstar)
	if ret:initSelf(nowstar) ~= true then
		ret = nil
	end
	return ret
end

function HeroStarCell:initSelf( nowstar )
	-- body

	local heroInfo = HeroManager.getHeroInfoById(self.heroId)
	if  nil == heroInfo and not nowstar then
		return false
	end

	local star =   nowstar or heroInfo:getStar()
    self:setContentSize(cc.size(0, 0))
	loadCommonResource(666, true)

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HeroStarCell.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end
    node:setContentSize(cc.size(0, 0))
    self:addChild(node)

    if star >= self.lv then
    	self.m_star:setVisible(true)
    else
    	self.m_star:setVisible(false)
    end


	return true
end

function HeroStarCell:useNewStar()
	self.m_starBg:setSpriteFrame(CCLoadSprite:loadResource("yingxiong_icon_xing2.png"))
	self.m_star:setSpriteFrame(CCLoadSprite:loadResource("yingxiong_icon_xing.png"))
end

ccb = ccb or {}
ccb["HeroStarUpCell"] = ccb["HeroStarUpCell"] or {}

function HeroStarCell:showUpAni(  )
	-- body
	self.m_starNode:removeAllChildren()

	proxy = cc.CCBProxy:create()
    ccbiUrl = "HeroStarUpCell"
    local aniNode = CCBReaderLoad(ccbiUrl, proxy, self)
    self.m_starNode:addChild(aniNode)
    
    local animationManager = ccb["HeroStarUpCell"]["mAnimationManager"]
	animationManager:runAnimationsForSequenceNamed("Default Timeline")

end

return HeroStarCell