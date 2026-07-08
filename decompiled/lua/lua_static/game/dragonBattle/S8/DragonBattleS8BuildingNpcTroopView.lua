-- 巨龙s8 水晶矿、训练场、军械库 驻守npc部队详情
local DragonBattleS8BuildingNpcTroopView = class('DragonBattleS8BuildingNpcTroopView', function ( ... )
	return PopupBaseView:create()
end)

function DragonBattleS8BuildingNpcTroopView:create(params)
    local view = DragonBattleS8BuildingNpcTroopView.new()
    Drequire("game.dragonBattle.S8.DragonBattleS8BuildingNpcTroopView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    end
end

function DragonBattleS8BuildingNpcTroopView:initView( params )
    self.m_params = params
    self:registerTouchFuncs()
	self.tab = 1 
    self.detailInfo = nil --请求的详情信息

    utils.requestServer('dragon.battle.building.info', 
    {{"pointId",CCInteger:create(params.index)}}, nil, function ( tbl )
            -- dump(tbl, "dragon.battle.building.info", 10)
            self.detailInfo = tbl
			self:updateInfo()
    end )

    return true
end

function DragonBattleS8BuildingNpcTroopView:initReward()
    if not self.detailInfo then
        return
    end
    self.ui.m_lblKillPoints:setString(getLang("10200463", self.detailInfo.npcScore))
end

function DragonBattleS8BuildingNpcTroopView:initHero( ... )
    if not self.detailInfo then
        return
    end
	if self.scrollView~=nil then
		return
	end
	self.scrollView = CCScrollView:create(self.ui.m_aListNode:getContentSize())
    self.scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.scrollView:setPosition(cc.p(0,0))
    self.ui.m_aListNode:addChild(self.scrollView)

    self.totalH = 0
    local listWeight = self.ui.m_aListNode:getContentSize().width

    local totalNum = 0
    local armyData = self.detailInfo.npcArmy or {}
    if armyData then
        local height = 0
        for i, v in ipairs(armyData) do
            local cell = Drequire("game.CivFortress.Barrack.CampDetailArmyCell"):create()
            self.scrollView:addChild(cell)

            height = cell:getContentSize().height
            local x = 0
            if i % 2 == 0 then
                x = cell:getContentSize().width
            end
            local y =  math.floor((#armyData - i) / 2) -- + #armyData % 2
            y = y * height

            cell:setPosition(cc.p(x,y))
            local data = v.id..';'..v.num..';'..v.honor
            cell:setData(data)
            cell:showMarkIcon()
            totalNum = totalNum + tonumber(v.num)
        end
        self.totalH = self.totalH + (math.floor(#armyData / 2) + #armyData % 2) * height
    end
    self.ui.m_allLabel:setString(getLang('9711734')..totalNum);

    -- title
    local titleBar = Drequire("game.CivFortress.Barrack.CampDetailTitleCell"):create()
    titleBar:setTitle(getLang("9711735"))
    self.scrollView:addChild(titleBar)
    titleBar:setPosition(cc.p(0,self.totalH))
    self.totalH = self.totalH + titleBar:getContentSize().height

    -- hero
    local heroData = self.detailInfo.hero
    if heroData then
        local hero = Drequire("game.CivFortress.Barrack.CampDetailHeroCell"):create()
        self.scrollView:addChild(hero)
        hero:setPosition(cc.p((listWeight - hero:getContentSize().width) / 2,self.totalH))
        self.totalH = self.totalH + hero:getContentSize().height
        hero:setData(heroData.id, heroData.level)
    end

    --Dprint("@@",self.totalH, self.ui.m_aListNode:getContentSize().height)

    self.scrollView:setContentSize(cc.size(self.ui.m_aListNode:getContentSize().width,self.totalH));
    self.scrollView:setContentOffset(ccp(0, self.ui.m_aListNode:getContentSize().height - self.totalH));
end

function DragonBattleS8BuildingNpcTroopView:initTroop( ... )
	self:initReward()
	self:initHero()
end

function DragonBattleS8BuildingNpcTroopView:initExplain()
	self:addRuleContent()
end

function DragonBattleS8BuildingNpcTroopView:addRuleContent()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeExpla:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeExpla:addChild(scrollView)

    local tips = CCCommonUtilsForLua:call("getDragonBuildingInfoByType", self.m_params.cityType)
    local ruleContent = cc.Label:createWithSystemFont(tips, "Helvetica", 22, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(236, 220, 170))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function DragonBattleS8BuildingNpcTroopView:updateInfo()
	if self.tab == 1 then
		self.ui.m_btnTroop:setEnabled(false)
		self.ui.m_btnExpla:setEnabled(true)
		self.ui.m_nodeTroop:setVisible(true)
		self.ui.m_nodeExpla:setVisible(false)
		self:initTroop()
	else
		self.ui.m_btnTroop:setEnabled(true)
		self.ui.m_btnExpla:setEnabled(false)
		self.ui.m_nodeTroop:setVisible(false)
		self.ui.m_nodeExpla:setVisible(true)
		self:initExplain()
	end
end

function DragonBattleS8BuildingNpcTroopView:onClickTroop()
	--守城队伍
	self.tab = 1
	self:updateInfo()
end

function DragonBattleS8BuildingNpcTroopView:onClickExpla( ... )
	--说明
	self.tab = 2
	self:updateInfo()
end

function DragonBattleS8BuildingNpcTroopView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function DragonBattleS8BuildingNpcTroopView:onTouchMoved(x, y)

end

function DragonBattleS8BuildingNpcTroopView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        PopupViewController:call("getInstance"):call("goBackPopupView")
    end
end

function DragonBattleS8BuildingNpcTroopView:onEnter( ... )
	
end

function DragonBattleS8BuildingNpcTroopView:onExit( ... )
	
end

return DragonBattleS8BuildingNpcTroopView