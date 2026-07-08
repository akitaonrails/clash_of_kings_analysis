local RuleView = class("RuleView", PopupBaseView)

function RuleView:ctor()
    Drequire("game.worldCraft.match.RuleView_ui"):create(self, 1)
    self.ruleData = {}
    self:initView()
end

function RuleView:initView()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wcb_explain")

    for id, data in ipairs4ScatteredT(xmlData) do
        table.insert(self.ruleData, data)
    end

    registerTouchHandler(self)
    
    self:createPageNode()
    self:createTableView()
end

function RuleView:createTableView()
    local listViewSize = self.ui.m_listNode:getContentSize()

    local function createFunc(index)
        if index >= 0 and index < table.getn(self.ruleData) then
            return Drequire("game.worldCraft.match.RulePageCell").new(self.ruleData[index + 1], index + 1, listViewSize)
        end
    end

    local function refreshFunc(cell, index)
        cell:refresh(self.ruleData[index + 1], index + 1)
    end

    local function cellMoveEvent(cell, index)
        local dialog = self.ruleData[index + 1].dialog
        local picture = self.ruleData[index + 1].picture
        -- self.ui.m_introText:setString(getLang(dialog))
        if not string.isNilOrEmpty(picture) then
            self.ui.m_ruleContent:setVisible(true)
            self.ui.m_ruleBg:setVisible(true)
            self:addRuleContent(getLang(dialog))
        else
            self.ui.m_ruleContent:setVisible(false)
            self.ui.m_ruleBg:setVisible(false)
        end
        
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
        cellNum     = #self.ruleData,
        cellSize    = listViewSize,
    })

    self.ui.m_listNode:addChild(self.m_tableView)
end

function RuleView:addRuleContent(dialog)
    local viewSize = self.ui.m_ruleContent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    if not self.ruleContent then
        local scrollView = cc.ScrollView:create()
        scrollView:setViewSize(viewSize)
        scrollView:setPosition(CCPoint(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        self.ui.m_ruleContent:addChild(scrollView)
    
        local ruleContent = cc.Label:createWithSystemFont(dialog, "Helvetica", 18, cc.size(viewSize.width,0))
        ruleContent:setColor(cc.c3b(236, 220, 170))
        scrollView:addChild(ruleContent)
        scrollView:setContentSize(ruleContent:getContentSize())
        scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
        self.ruleContent = ruleContent
        self.scrollView = scrollView
    else
        self.ruleContent:setString(dialog)
        self.scrollView :setContentSize(self.ruleContent:getContentSize())
        self.scrollView :setContentOffset(cc.p(0, viewSize.height - self.ruleContent:getContentSize().height))
    end
	
end

function RuleView:createPageNode()
    local num = table.getn(self.ruleData)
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

function RuleView:onEnter()

end

function RuleView:onExit()

end

function RuleView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_bg, x, y) == false then
        self.touchPoint = ccp(x, y)
        return true
    end

    return false
end

function RuleView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function RuleView:onClickLeft()
    self:touchMoveCell(0)
end

function RuleView:onClickRight()
    self:touchMoveCell(1)
end

function RuleView:touchMoveCell(side)
    if self.m_tableView then
        self.m_tableView:moveNextCell(self.curMoveIndex - 1 + side * 2)
    end

end

return RuleView