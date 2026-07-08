--超级营地守军详情
local CampDetailView = Drequire("game.CivFortress.Barrack.CampDetailView")
local SuperCampDetailViewNew = class("SuperCampDetailViewNew", CampDetailView)

function SuperCampDetailViewNew:create(info)
    local view = SuperCampDetailViewNew.new()
    Drequire("game.CivFortress.Barrack.SuperCampDetailViewNew_ui"):create(view, 0)
    if view:initView(info) == false then
        return nil
    end
    return view
end
function SuperCampDetailViewNew:initView(info)
    self.super.initView(self, info)
    self.ui.m_restraint:setVisible( CCCommonUtilsForLua:isFunOpenByKey("restraint_switch"))
    self.ui.m_lbArmy:setString(getLang("683053")..getLang(info.army_desc))
end
function SuperCampDetailViewNew:initText()

    self.ui.m_titleLabel:setString(getLang("101528"))   -- 101528=守军详情
    self.ui.m_tagLabel:setString(getLang("103845"))     -- 103845=攻打奖励
  

    local armyNum = 0
    if self.m_data then
        for i, v in ipairs(self.m_data) do
            local num =  string.split(v,";")
            if #num >= 2 then
                armyNum = armyNum + tonumber(num[2])
            end
        end
    end
    --self.ui.m_allNumLabel:setString(tostring(armyNum))
    self.ui.m_allLabel:setString(getLang("683052") .. "  " .. armyNum)     -- 108715=防守部队

end
function SuperCampDetailViewNew:initConfig()
    local npc = self.m_info.npc
    if npc then
        self.m_data = string.split(npc, "|")
    else
        self.m_data = {}
    end
    self.firstReward = self.m_info.attack_reward
    self.hero = self.m_info.hero
    self.hero_level = self.m_info.hero_level
  
end
function SuperCampDetailViewNew:initList()
    self.scrollView = CCScrollView:create(self.ui.m_aListNode:getContentSize())
    self.scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.scrollView:setPosition(cc.p(0,0))
    self.ui.m_aListNode:addChild(self.scrollView)

    self.totalH = 0
    --self.totalH = self.ui.m_aListNode:getContentSize().height
    local listWeight = self.ui.m_aListNode:getContentSize().width
  

    if self.m_data then
        local height = 0
        for i, v in ipairs(self.m_data) do
            local cell = Drequire("game.CivFortress.Barrack.CampDetailArmyCell"):create()
            self.scrollView:addChild(cell)

            height = cell:getContentSize().height
            local x = 0
            if i % 2 == 0 then
                x = cell:getContentSize().width
            end
            local y =  math.floor((#self.m_data - i) / 2) -- + #self.m_data % 2
            y = y * height

            cell:setPosition(cc.p(x,y))
            cell:setData(v)
        end
        self.totalH = self.totalH + (math.floor(#self.m_data / 2) + #self.m_data % 2) * height
    end

    self.ui.m_nodeTitle:removeFromParent()
    self.scrollView:addChild(self.ui.m_nodeTitle)
    self.ui.m_nodeTitle:setPosition(ccp(listWeight/2,self.totalH + 115))

    local armyTypeNode = Drequire("game.CommonPopup.MarchArmyTypeInfo"):create()
    local soldierTbl = Drequire("game.Battlefield.SuperCampController").getInstance():getNpcSoldierTbl(self.m_info.npc)
    armyTypeNode:setRateBySoldiers(soldierTbl)
    self.ui.m_nodeRate:addChild(armyTypeNode)


    self.totalH =   self.totalH  + 130
   
    -- title
    local titleBar = Drequire("game.CivFortress.Barrack.CampDetailTitleCell"):create()
    titleBar:setTitle(getLang("108585"))
    self.scrollView:addChild(titleBar)
    titleBar:setPosition(cc.p(0,self.totalH))
    self.totalH = self.totalH + titleBar:getContentSize().height

 

    self:createHero()

    local titleBar = Drequire("game.CivFortress.Barrack.CampDetailTitleCell"):create()
    titleBar:setTitle(getLang("683051"))
    self.scrollView:addChild(titleBar)
    titleBar:setPosition(cc.p(0,self.totalH))
    self.totalH = self.totalH + titleBar:getContentSize().height
    

    --Dprint("@@",self.totalH, self.ui.m_aListNode:getContentSize().height)

    self.scrollView:setContentSize(cc.size(self.ui.m_aListNode:getContentSize().width,self.totalH));
    self.scrollView:setContentOffset(ccp(0, self.ui.m_aListNode:getContentSize().height - self.totalH));
end

function SuperCampDetailViewNew:onClickRestraint(  )
	-- 兵种克制
	local view = Drequire('game.productionSoldier.RestraintView'):create()
	PopupViewController:addPopupView(view)
end

return SuperCampDetailViewNew