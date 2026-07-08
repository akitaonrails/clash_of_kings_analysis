--[[
    NewSuitListCell_v2021
    套装列表-Cell
]]
local NewSuitListCell_v2021 = class("NewSuitListCell_v2021", function()
    return cc.Layer:create()
end)

function NewSuitListCell_v2021:create(idx)
    local ret = NewSuitListCell_v2021.new()
    Drequire("game.equipment.NewEquip.NewSuitListCell_v2021_ui"):create(ret)
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function NewSuitListCell_v2021:initView(idx )
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function NewSuitListCell_v2021:refreshCell(info , idx)
    self.m_data = info
    self.touchType = 0
    if self.m_data then
        --icon
        local suitIcon = CCLoadSprite:call("createSprite", self.m_data.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        self.ui.m_iconNode:removeAllChildren()
        if suitIcon then
            self.ui.m_iconNode:addChild(suitIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 100, true)
        end
        
        --title
        self.ui.m_nameLabel:setString(getLang(self.m_data.group_name))
        self.ui.m_typeLabel:setString(getLang(self.m_data.group_type))
        self.ui.m_lvLabel:setString(getLang("102272" , self.m_data.equipLevel))
    end
    
    -- 增加英雄专属显示
    local exclusiveHero = atoi(self.m_data.exclusive_hero) ~= 0
    self.ui.m_pSuperiorLabel:setDimensions(110,0)
    self.ui.m_pSuperiorLabel:setSystemFontSize(10)
    self.ui.m_pSuperiorLabel:setLineBreakWithoutSpace(true)

    if self.m_data.recommendArr then
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if mainCityLv == 30 then
            mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
        end
        
        if mainCityLv >= self.m_data.recommendArr.min and mainCityLv <= self.m_data.recommendArr.max then
            -- 推荐
            self.ui.m_pSprite20:setVisible(true)
            self.ui.m_pSuperiorLabel:setVisible(true)
            if exclusiveHero then
                self.ui.m_pSuperiorLabel:setString(string.format("%s(%s)", getLang("683281"), getLang("10200369"))) -- 683281=推荐
            else
                self.ui.m_pSuperiorLabel:setString(getLang("683281"))
            end
        else
            if exclusiveHero then
                self.ui.m_pSprite20:setVisible(true)
                self.ui.m_pSuperiorLabel:setVisible(true)
                self.ui.m_pSuperiorLabel:setString(string.format("(%s)", getLang("10200369")))
            else
                self.ui.m_pSprite20:setVisible(false)
                self.ui.m_pSuperiorLabel:setVisible(false)
            end
        end
    else
        if exclusiveHero then
            self.ui.m_pSprite20:setVisible(true)
            self.ui.m_pSuperiorLabel:setVisible(true)
            self.ui.m_pSuperiorLabel:setString(string.format("(%s)", getLang("10200369")))
        else
            self.ui.m_pSprite20:setVisible(false)
            self.ui.m_pSuperiorLabel:setVisible(false)
        end
    end

    self.ui.m_heroNode:removeAllChildren()
    if self.m_data.heroIconArr then
        for index, value in ipairs(self.m_data.heroIconArr) do
            local headSprite = HeroManager.createHeroHead(value)
            self.ui.m_heroNode:addChild(headSprite)
            headSprite:setPositionX((index-1)*60 + 40)
            headSprite:setScale(0.5)
        end
    end

    if self.m_data.suithero then
        self.ui.m_descLabel:setString(getLang("683282") .. getLang(self.m_data.suithero))
    else
        self.ui.m_descLabel:setString(getLang(self.m_data.suit_desc))
    end

    if self.m_data.bgpic then
        local bgName = self.m_data.bgpic .. ".png"
        self.ui.m_suitBg1:setVisible(true)
        self.ui.m_suitBg2:setVisible(true)
        self.ui.m_suitBg1:setSpriteFrame(CCLoadSprite:call("loadResource", bgName))
        self.ui.m_suitBg2:setSpriteFrame(CCLoadSprite:call("loadResource", bgName))
        self.ui.m_suitBg1:setScale(-1)
        self.ui.m_suitBg1:setAnchorPoint(ccp(1, 0.5))
        self.ui.m_suitBg1:setPositionX(-307)
    else
        self.ui.m_suitBg1:setVisible(false)
        self.ui.m_suitBg2:setVisible(false)
    end
end

function NewSuitListCell_v2021:onEnter()
end

function NewSuitListCell_v2021:onExit()
end

function NewSuitListCell_v2021:onTouchBegan(x, y)
    self.touchType = 0
    if (isTouchInside(self.ui.m_touchNode, x, y)) and self.m_data.node then
        local touchPos = self:getParent():getParent():convertToNodeSpace(cc.p(x,y))
        local rect = self.m_data.node:getBoundingBox()
        if cc.rectContainsPoint(rect, touchPos) == true then 
            self.m_startTouchPt = cc.p(x, y)
            self.touchType = 1
           return true
        end
    end
    return false
end

function NewSuitListCell_v2021:onTouchMoved(x, y)    
    if self.touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > 100 then
            self.touchType = 0
        end
    end
end

function NewSuitListCell_v2021:onTouchEnded(x, y)
    if self.touchType ~= 1 then
        return
    end
    local view = Drequire("game.equipment.NewEquip.NewSuitListView2"):create(self.m_data)
    PopupViewController:addPopupInView(view)
end

return NewSuitListCell_v2021
