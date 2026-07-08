local DragonFireRewardRateView = class("DragonFireRewardRateView", PopupBaseView)

function DragonFireRewardRateView:create()
    local view = DragonFireRewardRateView.new()
    Drequire("game.anniversary11.DragonFire.DragonFireRewardRateView_ui"):create(view, 1)
    if view:initView() == false then
        return nil
    end
    return view
end

function DragonFireRewardRateView:initView()
    self.ctrl = require("game.anniversary11.DragonFire.DragonFireController").getInstance()

    if self.ui.m_lblTitle then
        self.ui.m_lblTitle:setString(getLang("650439"))
    end
    if self.ui.m_lblDesc then
        self.ui.m_lblDesc:setString(getLang("53119989"))
    end
    if self.ui.m_lblSubTitle then
        self.ui.m_lblSubTitle:setString(getLang("53120005"))
    end

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    self:refreshView()
    self:initScrollLayout()
    return true
end

function DragonFireRewardRateView:refreshView()
    self.ui:setTableViewDataSource("m_tableView", self.ctrl:getRewardRateList())
end

function DragonFireRewardRateView:getTableViewSize()
    if not self.ui.m_tableView then
        return cc.size(0, 0)
    end

    local ok, size = pcall(function()
        return self.ui.m_tableView:getViewSize()
    end)
    if ok and size then
        return size
    end
    return self.ui.m_tableView:getContentSize()
end

function DragonFireRewardRateView:setListBgFitTableView()
    if not self.ui.m_spr9ListBg then
        return
    end

    local tableSize = self:getTableViewSize()
    local bgSize = self.ui.m_spr9ListBg:getContentSize()
    local newSize = cc.size(bgSize.width, tableSize.height)
    if self.ui.m_spr9ListBg.setPreferredSize then
        self.ui.m_spr9ListBg:setPreferredSize(newSize)
    else
        self.ui.m_spr9ListBg:setContentSize(newSize)
    end
end

function DragonFireRewardRateView:moveNodeToParent(node, parent)
    if not node or not parent then
        return
    end

    node:retain()
    node:removeFromParent()
    parent:addChild(node)
    node:release()
end

function DragonFireRewardRateView:initScrollLayout()
    if self.m_scrollView or not self.ui.m_lblDesc or not self.ui.m_infoList then
        return
    end

    self:setListBgFitTableView()

    local parent = self.ui.m_lblDesc:getParent()
    if not parent then
        return
    end

    local descPosX, descPosY = self.ui.m_lblDesc:getPosition()
    local listSize = self.ui.m_infoList:getContentSize()
    local descSize = self.ui.m_lblDesc:getContentSize()
    local viewWidth = math.max(listSize.width, descSize.width)
    local viewTopY = descPosY
    local viewBottomY = self.ui.m_infoList:getPositionY() - listSize.height
    local viewHeight = viewTopY - viewBottomY
    local gap = 15
    local contentHeight = math.max(viewHeight, descSize.height + gap + listSize.height)

    local contentNode = cc.Node:create()
    contentNode:setContentSize(cc.size(viewWidth, contentHeight))

    self:moveNodeToParent(self.ui.m_lblDesc, contentNode)
    self:moveNodeToParent(self.ui.m_infoList, contentNode)

    self.ui.m_lblDesc:setAnchorPoint(cc.p(0.5, 1))
    self.ui.m_lblDesc:setPosition(cc.p(viewWidth / 2, contentHeight))
    self.ui.m_infoList:setAnchorPoint(cc.p(0.5, 1))
    self.ui.m_infoList:setPosition(cc.p(viewWidth / 2, contentHeight - descSize.height - gap))

    if self.ui.m_tableView and self.ui.m_tableView.setTouchEnabled then
        self.ui.m_tableView:setTouchEnabled(false)
    end

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(cc.size(viewWidth, viewHeight))
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setContentSize(cc.size(viewWidth, contentHeight))
    scrollView:setPosition(cc.p(descPosX - viewWidth / 2, viewBottomY))
    scrollView:addChild(contentNode)
    scrollView:setContentOffset(cc.p(0, viewHeight - contentHeight))
    scrollView:setTouchEnabled(contentHeight > viewHeight)
    parent:addChild(scrollView)

    self.m_scrollView = scrollView
end

function DragonFireRewardRateView:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function DragonFireRewardRateView:onTouchEnded(x, y)
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function DragonFireRewardRateView:onCloseBtnClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:call("closeSelf")
end

return DragonFireRewardRateView
