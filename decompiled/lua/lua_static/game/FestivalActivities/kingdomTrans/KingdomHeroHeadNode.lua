local KingdomHeroHeadNode = class("KingdomHeroHeadNode",function ()
    return cc.Node:create()
end)

local spineAniName = {
    "touxiang_orange",
    "touxiang_yellow",    
    "touxiang_blue",
    "touxiang_green",     
    "touxiang_purple"    
}

local porSprName = {
    "kingdom_pro_1.png",
    "kingdom_pro_2.png",
    "kingdom_pro_3.png",
    "kingdom_pro_4.png",
    "kingdom_pro_5.png",
}

local BGSprName = {
    "kingdom_head_bg1.png",
    "kingdom_head_bg2.png",
    "kingdom_head_bg3.png",
    "kingdom_head_bg4.png",
    "kingdom_head_bg5.png"
}

function KingdomHeroHeadNode:create(heroInfo,index)
    local node = KingdomHeroHeadNode.new()
    Drequire("game.FestivalActivities.kingdomTrans.KingdomHeroHeadNode_ui"):create(node)
	if node:initNode(heroInfo,index) then
		return node
	end
end

function KingdomHeroHeadNode:initNode(heroInfo,index)
    self.index = index
    self.heroId = heroInfo.heroId
    self.ui.m_leftProR:setRotation(math.min(0,-180 + (360*math.min(heroInfo.curExp,heroInfo.maxExp/2)/heroInfo.maxExp)))
	self.ui.m_leftProL:setRotation(math.min(0,-180 + (360*(math.max(heroInfo.curExp,heroInfo.maxExp/2)- heroInfo.maxExp/2)/heroInfo.maxExp)))
    self.headPic = HeroManager.createHeroHead(self.heroId)
    self.headPic:setAnchorPoint(ccp(0.5,0.5))
    self.ui.m_headNode:addChild(self.headPic)
    self:addEffAndMoveAni() 
    --官职
    self.ui.m_name:setString(getLang(heroInfo.title))
    self.ui.m_level:setString(string.format( "%d%%",heroInfo.curExp*100/heroInfo.maxExp))

    local sf = CCLoadSprite:call("getSF", porSprName[self.index])
    if sf then
        self.ui.m_leftProL:setSpriteFrame(sf)
        self.ui.m_leftProR:setSpriteFrame(sf)
    end
    sf = CCLoadSprite:call("getSF",BGSprName[self.index])
    if sf then
        self.ui.m_sprBG:setSpriteFrame(sf)
    end
	return true
end

function KingdomHeroHeadNode:onClickCell( )
    dump(self.heroId,"hxq self.heroId is ")
    local view = Drequire("game.FestivalActivities.kingdomTrans.KingdomTransHerosView"):create()
    if view then
        view:setJumpHeroId(self.heroId)
        PopupViewController:addPopupInView(view)
    end
end



function KingdomHeroHeadNode:addEffAndMoveAni()
    self.ui.m_particleNode:removeAllChildren()
    --spine动画
    --heroAct_headSpine.json
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath .. "skinparticle/heroAct_headSpine.json"
    local atlas = dpath .. "sk_heroAct_headSpine.atlas"

    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
			animationObj:setAnimation(0, spineAniName[self.index], true)
            -- animationObj:setPosition(cc.p(0,-100))
            animationObj:setPosition(ccp(-3,-5))
            animationObj:setScale(2.06)
            self.ui.m_particleNode:addChild(animationObj)
        end
    end

    --浮动动画
    local tblAni = {
        {2.3,0,-15,2.3,0,15},
        {2.0,0,15,2.0,0,-15},
        {1.6,0,-15,1.6,0,15},
        {2.0,0,-15,2.0,0,15},
        {2.0,0,15,2.0,0,-15},
    }
    local aniArray = tblAni[self.index]
    if aniArray and #aniArray >= 6 then
        local moveBy = cc.MoveBy:create(aniArray[1], ccp(aniArray[2], aniArray[3]))
        local moveRBy = cc.MoveBy:create(aniArray[4], ccp(aniArray[5], aniArray[6]))
        local fadeAction = cc.Sequence:create(moveBy, moveRBy)
        local fadeForever = cc.RepeatForever:create(fadeAction)        
        self:runAction(fadeForever)
    end
end
return KingdomHeroHeadNode