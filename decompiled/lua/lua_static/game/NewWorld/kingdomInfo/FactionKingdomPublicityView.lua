
local FactionKingdomPublicityView = class('FactionKingdomPublicityView', cc.Layer)

function FactionKingdomPublicityView:create(dataInfo, viewSize)
    local view = FactionKingdomPublicityView.new(viewSize)
	
    if view:initView(dataInfo) then
        return view
    end
end

function FactionKingdomPublicityView:ctor(viewSize)
    self:setContentSize(viewSize)
    self.m_viewSize = viewSize
    return self
end

function FactionKingdomPublicityView:initView(dataInfo)
    self.m_data = dataInfo
    -- 671998
    local fightArr = dataInfo.announceObj.fightArr
    local defenceArr = dataInfo.announceObj.defenceArr

    self.m_scrollView = CCScrollView:create(self.m_viewSize)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self:addChild(self.m_scrollView)

    local function _touchFunc(cellInfo)
        self:cellTouched(cellInfo)
    end
    local _titleName = getLang("671998").. #fightArr

    local param = {
        touchFunc = _touchFunc,
        titleName = _titleName,
    }
    if not table.isNilOrEmpty(fightArr) then
        fightArr[1].showPaticle = true
    end
    local fightCell = Drequire("game.NewWorld.kingdomInfo.FactionKingdomKingTitleWithCell"):create(fightArr, param)
    local fightCellSize = fightCell:getContentSize()
    self.m_scrollView:addChild(fightCell)

    local _titleName2 = getLang("671999").. #defenceArr
    local param2 = {
        touchFunc = _touchFunc,
        titleName = _titleName2,
        desTxt = #defenceArr == 0 and getLang('52248096') or nil,
    }
    local defenceCell = Drequire("game.NewWorld.kingdomInfo.FactionKingdomKingTitleWithCell"):create(defenceArr, param2)
    local defenceCellSize = defenceCell:getContentSize()
    self.m_scrollView:addChild(defenceCell)
    fightCell:setPositionY(defenceCellSize.height)
    local newContentSize = CCSize(self.m_viewSize.width, fightCellSize.height + defenceCellSize.height)
    self.m_scrollView:setContentSize(newContentSize)
    self.m_scrollViewSize = newContentSize

    self.m_scrollView:setContentOffset(cc.p(0, self.m_viewSize.height - newContentSize.height))

    if self.m_viewSize.height > newContentSize.height then
        self.m_scrollView:setTouchEnabled(false)
    else
        self:createMoreArrowPic()
    end
    return true
end

function FactionKingdomPublicityView:createMoreArrowPic()
    -- treasuremap_left
    local baseNode = cc.Node:create()
    local pic1 = CCLoadSprite:createSprite("treasuremap_left.png")
    local pic2 = CCLoadSprite:createSprite("treasuremap_left.png")
    pic1:setRotation(90)
    pic2:setRotation(90)
    pic1:setPosition(cc.p(0, 10))
    pic2:setPosition(cc.p(0, -10))
    pic1:setScale(0.5)
    pic2:setScale(0.5)
    baseNode:addChild(pic1)
    baseNode:addChild(pic2)

    local sequene1 = cc.Sequence:create(cc.FadeTo:create(1, 50), cc.FadeTo:create(1, 200))
    pic1:runAction(cc.RepeatForever:create(sequene1))
    local sequene2 = cc.Sequence:create(cc.FadeTo:create(1, 50), cc.FadeTo:create(1, 200))
    pic2:runAction(cc.RepeatForever:create(sequene2))

    self:addChild(baseNode)
    self.m_arrowNode = baseNode
    baseNode:setPosition(cc.p(500, 60))

    local function scrollViewDidScroll( view )
        return self:scrollViewDidScroll(view)
    end
    self.m_scrollView:setDelegate()
    self.m_scrollView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
end

function FactionKingdomPublicityView:scrollViewDidScroll( view )
    local dy = self.m_scrollView:getContentOffset().y
    -- dump(dy, "FactionKingdomPublicityView:scrollViewDidScroll dy is:")
    if dy >= -20 then
        self.m_arrowNode:setVisible(false)
    else
        self.m_arrowNode:setVisible(true)
    end
end


function FactionKingdomPublicityView:onEnter( ... )
end

function FactionKingdomPublicityView:onExit( ... )
end

function FactionKingdomPublicityView:cellTouched(cellInfo)
    local param = {
        info = cellInfo,
    }
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomPublicityAnnounceView"):create(param)
    PopupViewController:addPopupView(view)
end

return FactionKingdomPublicityView