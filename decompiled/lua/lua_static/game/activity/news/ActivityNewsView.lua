-- @Author: yanwei
-- @Date: 2022-03-31 14:59:01
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-31 14:59:01
-- 每日新闻
local ActivityNewsView = class('ActivityNewsView', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')

function ActivityNewsView:create()
    local view = ActivityNewsView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "activity_news")
    Drequire("game.activity.news.ActivityNewsView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function ActivityNewsView:initView()
    registerTouchHandler(self)
    self.control = require('game.activity.news.ActivityNewsController'):getInstance()
    self.m_sv = Utils.createScrollView(self.ui.m_nodeList)
    self.m_dataList = self.control:getNewsList()
    if #self.m_dataList<=0 then
        return false
    end
    self.m_idx = #self.m_dataList
    self:updateView()

    self.ui.m_titleLabel:setString(getLang('52513421')) --52513421=今日要闻
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGo, getLang('106228')) --106228=前往
    self.ui.m_lblLeft:setString(getLang('52513422'))--52513422=上一篇
    self.ui.m_lblRight:setString(getLang('52513423'))--52513423=下一篇
    return true
end

function ActivityNewsView:updateView()
    -- 刷新内容
    self:refreshBtns()
    self:refreshContent()

    local data = self.m_dataList[self.m_idx]
    self.control:setReadState(data.id)

    local goType = data.jumptype
    self.ui.m_btnGo:setVisible(not string.isNilOrEmpty(goType))
end

function ActivityNewsView:refreshBtns()
    self.ui.m_nodeLeft:setVisible(self.m_idx>1)
    self.ui.m_nodeRight:setVisible(self.m_idx<#self.m_dataList)

    local function adaptIdx(idx)
        local max = #self.m_dataList
        if idx == 0 then
            idx = max
        elseif idx == max+1 then
            idx = 1
        end
        return idx
    end
    self.m_idx = adaptIdx(self.m_idx)
    -- check red point
    local function checkRed(idx)
        idx = adaptIdx(idx)
        local data = self.m_dataList[idx]
        return self.control:getReadState(data.id)
    end
    self.ui.m_redLeft:setVisible(not checkRed(self.m_idx-1))
    self.ui.m_redRight:setVisible(not checkRed(self.m_idx+1))
end

function ActivityNewsView:refreshContent()
    self.m_sv:getContainer():removeAllChildren()
    local viewSize = self.m_sv:getViewSize()
    local root = cc.Node:create()
    local height = 0
    local data = self.m_dataList[self.m_idx]
    local showtype = data.showtype

    local lbl_title  = self.ui.m_cntLabel
    if showtype == '3' then
        lbl_title:setString('')
        lbl_title = cc.Marquee:create()
        lbl_title:setFontSize(30)
        lbl_title:setAnchorPoint(cc.p(0.5, 1))
        lbl_title:setContentSize(cc.size(viewSize.width,40))
        lbl_title:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        lbl_title:setColor(cc.BLACK)
        root:addChild(lbl_title)
    end
    lbl_title:setString(getLang(data.name))

    local lbl_desc = cc.Label:create()
    lbl_desc:setSystemFontSize(20)
    lbl_desc:setAnchorPoint(cc.p(0.5, 1))
    lbl_desc:setColor(cc.BLACK)
    lbl_desc:setString(getLang(data.des))
    root:addChild(lbl_desc)
    local img = nil
    local line = nil
    if showtype ~='4' then
        img = CCLoadSprite:createSprite(string.format("%s.png", data.pic))
        img:setAnchorPoint(cc.p(0.5, 1))
        root:addChild(img)
        line = CCLoadSprite:createSprite('actNews_bg_02.png')
        root:addChild(line)
    end

    --布局
    local spaceImg = 20
    local spaceTitle = 10
    if showtype == '1' then
        --左图右文
        local imgSize = img:getContentSize()
        img:setPosition(cc.p(imgSize.width/2, height))

        local imgPosX, imgPosY = img:getPosition()
        line:setPosition(cc.p(imgPosX+imgSize.width/2+10, imgPosY-imgSize.height/2))
        line:setScaleX(imgSize.height/line:getContentSize().width)
        line:setRotation(90)

        local width = viewSize.width-imgSize.width-spaceImg
        width = math.max(10, width)
        lbl_desc:setDimensions(width, 0)
        lbl_desc:setPosition(cc.p(imgSize.width+spaceImg+width/2, height))

        local maxH = math.max(imgSize.height, lbl_desc:getContentSize().height)
        height = height-maxH
    elseif showtype == '2' then
        --左文右图
        local imgSize = img:getContentSize()

        local width = viewSize.width-imgSize.width-spaceImg
        width = math.max(10, width)
        lbl_desc:setDimensions(width, 0)
        lbl_desc:setPosition(cc.p(width/2, height))
        img:setPosition(cc.p(width+spaceImg+imgSize.width/2, height))

        local imgPosX, imgPosY = img:getPosition()
        line:setPosition(cc.p(imgPosX-imgSize.width/2-10, imgPosY-imgSize.height/2))
        line:setScaleX(imgSize.height/line:getContentSize().width)
        line:setRotation(90)

        local maxH = math.max(imgSize.height, lbl_desc:getContentSize().height)
        height = height-maxH
    elseif showtype == '3' then
        --上图下文
        local imgSize = img:getContentSize()
        img:setPosition(cc.p(viewSize.width/2, height))
        height = height-imgSize.height - spaceTitle

        lbl_title:setPosition(cc.p(viewSize.width/2, height))
        height = height-lbl_title:getContentSize().height - 2*spaceTitle

        line:setPosition(cc.p(viewSize.width/2, height+spaceTitle))
        line:setScaleX(viewSize.width/line:getContentSize().width)

        lbl_desc:setDimensions(viewSize.width, 0)
        lbl_desc:setPosition(cc.p(viewSize.width/2, height))
        height = height-lbl_desc:getContentSize().height
    elseif showtype == '4' then
        --纯文字
        lbl_desc:setDimensions(viewSize.width, 0)
        lbl_desc:setPosition(cc.p(viewSize.width/2, height))
        height = height-lbl_desc:getContentSize().height
    end

    self.m_sv:addChild(root)
    root:setPositionY(-height)
    local contentSize = cc.size(viewSize.width, -height)
    self.m_sv:setContentSize(contentSize)
    Utils.reloadScrollView(self.m_sv)
end

function ActivityNewsView:onClickClose()
    self:call('closeSelf')
end

function ActivityNewsView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function ActivityNewsView:onTouchMoved(x, y)
	
end

function ActivityNewsView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function ActivityNewsView:onClickLeft()
    self.m_idx = self.m_idx-1
    self:updateView()
end

function ActivityNewsView:onClickRight()
    self.m_idx = self.m_idx+1
    self:updateView()
end

function ActivityNewsView:onClickGo()
    -- 前往
    local data = self.m_dataList[self.m_idx]
    local goType = data.jumptype
    local goItemId = data.jumppara
    CCCommonUtilsForLua.jumpToTarget( goType, goItemId )
    self:onClickClose()
end

function ActivityNewsView:onEnter()
    
end

function ActivityNewsView:onExit()
    gNotifierCenter:trigger(Events.ActivityNewsCheckRed)
end

return ActivityNewsView