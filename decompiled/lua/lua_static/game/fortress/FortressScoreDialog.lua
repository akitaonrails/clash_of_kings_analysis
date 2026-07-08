--[[ 
    最强王国积分详情界面
    @author: Awen
    @date: 2021-12-13
 ]]
local FortressScoreDialog = class("FortressScoreDialog", function() return PopupBaseView:create() end)
require("game.fortress.FortressController")

function FortressScoreDialog.create(actId, countryData)
    local view = FortressScoreDialog.new()
    Drequire("game.fortress.FortressScoreDialog_ui"):create(view, 0)
    view:initView(actId, countryData)
    return view
end

function FortressScoreDialog:initView(actId, countryData)
    registerTouchHandler(self)

    local function maxHeight(label, height)
        return math.max(label:getContentSize().height, height)
    end
    local height = self.ui.m_labelTitle1:getContentSize().height
    height = maxHeight(self.ui.m_labelTitle2, height)
    height = maxHeight(self.ui.m_labelTitle3, height)
    height = maxHeight(self.ui.m_labelTitle4, height)
    height = maxHeight(self.ui.m_labelTitle5, height)

    if height > 60 then
        local offset = height - 60
        local halfOffset = offset / 2

        local function resetContentSize(node)
            local size = node:getContentSize()
            node:setContentSize(cc.size(size.width, size.height - offset))
        end
        resetContentSize(self.ui.m_nodeList)
        resetContentSize(self.ui.m_sprListBg)

        local function resetPosY(label)
            local y = label:getPositionY()
            label:setPositionY(y - halfOffset)
        end
        resetPosY(self.ui.m_labelTitle1)
        resetPosY(self.ui.m_labelTitle2)
        resetPosY(self.ui.m_labelTitle3)
        resetPosY(self.ui.m_labelTitle4)
        resetPosY(self.ui.m_labelTitle5)
    end
end

function FortressScoreDialog:refresh()
    local viewSize = self.ui.m_nodeList:getContentSize()
    if nil == self.nodeList then
        self.m_scrollView = cc.ScrollView:create()
        self.m_scrollView:setViewSize(viewSize)
        self.m_scrollView:ignoreAnchorPointForPosition(true)
        self.m_scrollView:setDirection(1)
        self.m_scrollView:setClippingToBounds(true)
        self.m_scrollView:setBounceable(true)
        self.ui.m_nodeList:addChild(self.m_scrollView)
        self.nodeList = CCNode:create()
        self.m_scrollView:addChild(self.nodeList)
    else
        self.nodeList:removeAllChildren()
    end

    local data = FortressController.getInstance().ScoreDetail
    local height = 0
    for _,v in ipairs(data or {}) do
        if v.kingdom and nil == v.fromK and nil == v.toK then
            local node = Drequire("game.fortress.FortressScoreCell").create(v)
            height = height + node:getContentSize().height
            node:setPositionY(-height)
            self.nodeList:addChild(node)
        else
            local labelText, labelColor, labelPosX
            if v.fromK then
                labelText = getLang("52246707", v.fromK, CC_CMDITOA(v.score))--52246707=从王国{0}获得积分{1}
                labelColor = cc.c3b(132, 233, 170)
                labelPosX = 310
            elseif v.toK then
                labelText = getLang("52246709", v.toK, CC_CMDITOA(v.score))--52246709=被王国{0}夺取积分{1}
                labelColor = cc.c3b(255, 35, 35)
                labelPosX = 430
            else
                labelText = ""
                labelColor = cc.c3b(238, 220, 170)
                labelPosX = 310
            end
            local label = cc.Label:createWithSystemFont(labelText, "Helvetica", 18, cc.size(120,0))
            label:setColor(labelColor)
            label:setAnchorPoint(ccp(0.5, 1))
            label:setPosition(ccp(labelPosX, -height))
            height = height + label:getContentSize().height + 10
            self.nodeList:addChild(label)         
        end
    end
    height = height + 20
    self.nodeList:setPositionY(height)
    self.m_scrollView:setContentSize(cc.size(viewSize.width, height))
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - height))
end

function FortressScoreDialog:onEnter()
    if nil and FortressController.getInstance().ScoreDetail then
        self:refresh()
    else
        FortressController.getInstance():reqScoreHistory()
    end
    registerScriptObserver(self, self.refresh, "FortressScoreDialog:refresh")
end

function FortressScoreDialog:onExit()
    unregisterScriptObserver(self, "FortressScoreDialog:refresh")
end

function FortressScoreDialog:onClickBtnClose()
    self:closeSelf()
end

-------------------------------------------------------------- 
function FortressScoreDialog:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) == false then
        return true
    end
    return false
end

function FortressScoreDialog:onTouchMoved(x, y)
end

function FortressScoreDialog:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) == false then
        self:closeSelf()
    end
end

return FortressScoreDialog