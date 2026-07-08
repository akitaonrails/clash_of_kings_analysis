local FlowerAvatarPreView = class("FlowerAvatarPreView", PopupBaseView)

function FlowerAvatarPreView:ctor()
    Drequire("game.flower.FlowerAvatarPreView_ui"):create(self, 1)
    self.skinData = {}
    self:initView()
end

local function sort(s1, s2)
    return atoi(s1.p) < atoi(s2.p)
end

function FlowerAvatarPreView:initView()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("beauty_guard_statue")
    
    for id, data in ipairs4ScatteredT(xmlData) do
        table.insert(self.skinData, data)
    end

    table.sort(self.skinData, sort)
    
    registerTouchHandler(self)
    -- self:setSwallowesTouches(false)
    
    self:createPageNode()
    self:createTableView()
    self:changeBg()
end

function FlowerAvatarPreView:createTableView()
    local listViewSize = self.ui.m_listNode:getContentSize()

    local function createFunc(index)
        if index >= 0 and index < table.getn(self.skinData) then
            return Drequire("game.flower.FlowerAvatarPageCell").new(self.skinData[index + 1], index + 1)
        end
    end

    local function refreshFunc(cell, index)
        cell:refresh(self.skinData[index + 1], index + 1)
    end

    local function cellMoveEvent(cell, index)
        local name = self.skinData[index + 1].name
        local description = self.skinData[index + 1].description
        self.ui.m_subTitle:setString(getLang(name))
        -- self.ui.m_avatarDesc:setString(getLang(description))
        self:refreshDialog(description)

        local dot = self.ui.m_pageNode:getChildByTag(index + 1)
        local x, y = dot:getPosition()
        self.m_pageIcon:setPosition(x, y)

        self.curMoveIndex = index
    end

    --TableViewCircle
    self.m_tableView = require("game.utility.TableViewCircle").new({
        size = listViewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = #self.skinData,
        cellSize    = listViewSize,
    })

    self.ui.m_listNode:addChild(self.m_tableView)
end

function FlowerAvatarPreView:refreshDialog(description)
    self.ui.m_dialogNode:removeAllChildren()

	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_dialogNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_dialogNode:addChild(scrollView)

    local msgLabel = cc.Label:createWithSystemFont(getLang(description), "Helvetica", 18, cc.size(viewSize.width,0)) 
    msgLabel:setColor(cc.c3b(236, 220, 170))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(msgLabel)
    
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))
end

function FlowerAvatarPreView:createPageNode()
    local num = table.getn(self.skinData)
    local offsetX = 30
    local startX = -(num - 1) * 0.5 * offsetX

    self.ui.m_pageNode:removeAllChildren()
    for i = 1, num do
        local sp = CCLoadSprite:call("createSprite", "Gold_02_gold_new.png")
        self.ui.m_pageNode:addChild(sp)
        sp:setPositionX(startX + offsetX * (i - 1))
        sp:setTag(i)
    end

    self.m_pageIcon = CCLoadSprite:call("createSprite", "Gold_01_gold_new.png")
    self.ui.m_pageNode:addChild(self.m_pageIcon)
end

--替换配置背景图
function FlowerAvatarPreView:changeBg()
    CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
    local sf = CCLoadSprite:call("getSF", "57153_ad_5.png")            
    if sf then
        self.ui.m_castleBg:setSpriteFrame(sf)
    end
end

function FlowerAvatarPreView:onEnter()

end

function FlowerAvatarPreView:onExit()

end

function FlowerAvatarPreView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_bg, x, y) == false then
        self.touchPoint = ccp(x, y)
        return true
    end

    return false
end

function FlowerAvatarPreView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function FlowerAvatarPreView:onClickLeft()
    self:touchMoveCell(0)
end

function FlowerAvatarPreView:onClickRight()
    self:touchMoveCell(1)
end

function FlowerAvatarPreView:touchMoveCell(side)
    if self.m_tableView then
        self.m_tableView:moveNextCell(self.curMoveIndex - 1 + side * 2)
    end
end

return FlowerAvatarPreView