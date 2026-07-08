--@Description: 我的年鉴
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-09 10:34:07

local InviteYearBookView = class("InviteYearBookView",cc.Layer)

function InviteYearBookView:create(viewSize)
    local view = InviteYearBookView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"InviteYearBookView.ccbi",0,viewSize,true,{})
    if view:initView(viewSize) then
        return view
    end
end

function InviteYearBookView:initView(viewSize)
    self.controller = require("game.callFriends_v2.myYearBook.InviteYearBookController"):getInstance()
    self.controller:reqData()
    self:addScrollView()
    return true
end

function InviteYearBookView:addScrollView( )
    local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)    
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)
    self.m_scrollView = scrollView
end

function InviteYearBookView:onEnter( )
    registerScriptObserver(self,self.refreshView,INVITE_YEAR_BOOK_NOTIFI.UPDATE_VIEW)
end

function InviteYearBookView:onExit( )
    unregisterScriptObserver(self,INVITE_YEAR_BOOK_NOTIFI.UPDATE_VIEW)
end

function InviteYearBookView:refreshView( )
    self.m_scrollView:getContainer():removeAllChildren()
    local offset_y = 120
    local data = self.controller:getShowData()
    local cellNum = #data
    local height = offset_y * (cellNum-1)
    for i=1,cellNum do
        local cell = self:createCell(data[i])
        cell:setPosition(0,height)
        height = height - offset_y
        self.m_scrollView:addChild(cell)
    end
    local viewSize = self.ui.m_listNode:getContentSize()
    self.m_scrollView:setContentOffset(ccp(0, viewSize.height - offset_y * cellNum - 30))
    self.m_scrollView:setContentSize(cc.size(640,offset_y*cellNum+30))
end

function InviteYearBookView:createCell(info)
    local node = cc.Node:create()
    local spr1 = CCLoadSprite:createSprite("DEC_fengexian01.png")
    spr1:setAnchorPoint(ccp(0,0.5))
    spr1:setPosition(ccp(20,100))
    node:addChild(spr1)

    local spr2 = CCLoadSprite:createSprite("DEC_fengexian01.png")
    spr2:setAnchorPoint(ccp(1,0.5))
    spr2:setPosition(ccp(620,100))
    spr2:setFlipX(true)
    node:addChild(spr2)

    local title = cc.Label:create()
    title:setString(info.title)
    title:setSystemFontSize(20)
    title:setColor(cc.c3b(236, 220, 170))
    title:setPosition(ccp(320,100)) 
    node:addChild(title)

    local icon = utils.getSafeSprite(info.icon..".png","ICON_tupo.png")
    icon:setPosition(ccp(65,50))
    node:addChild(icon)

    local dialog = cc.Label:create()
    dialog:setString(info.dialog)
    dialog:setSystemFontSize(19)
    dialog:setColor(cc.c3b(236, 220, 170))
    dialog:setPosition(ccp(360,50)) 
    dialog:setDimensions(460, 0)
    node:addChild(dialog)
    return node
end

return InviteYearBookView