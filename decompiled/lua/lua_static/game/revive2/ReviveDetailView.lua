--[[ 
    流亡者之塔--详情界面
 ]]
local ReviveDetailView = class("ReviveDetailView", function() return PopupBaseView:create() end)
ReviveDetailView.__index = ReviveDetailView

local ReviveDetailHead = class("ReviveDetailView", function() return PopupBaseView:create() end)
ReviveDetailView.__index = ReviveDetailView

local ReviveDetailCell = class("ReviveDetailView", function() return PopupBaseView:create() end)
ReviveDetailCell.__index = ReviveDetailCell

local ReviveController = require("game.revive2.ReviveController").getInstance()

-- --------------------------------------------------
function ReviveDetailView:create(type)
    local view = ReviveDetailView.new()
	Drequire("game.revive2.ReviveDetailView_ui"):create(view, 1)
    if view:initView(type) then
        return view
    end
    return nil
end
function ReviveDetailView:initView (type)
    Dprint("ReviveDetailView:initView____1 path+++ ")
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    self.showIdx = type -- 1个人 2王国

	function onTouch(eventType, x, y)
		if eventType == "began" then  
			return self:onTouchBegan(x, y)  
		elseif eventType == "moved" then  
			return self:onTouchMoved(x, y)  
		else
			return self:onTouchEnded(x, y)  
		end
	end
	self:setTouchEnabled(true)
	self:registerScriptTouchHandler(onTouch)

    self:refreshView()

    return true
end

function ReviveDetailView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y    
    return true
end
function ReviveDetailView:onTouchMoved(x, y)
end
function ReviveDetailView:onTouchEnded(x, y)
	if (not touchInside(self.ui.m_bg, x, y)) and (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY))then
		self:closeSelf()
	end
end

function ReviveDetailView:onClickTabBtn1()
    Dprint("ReviveDetailView:onClickTabBtn1")
    self.showIdx = 1
    self:refreshView()
end

function ReviveDetailView:onClickTabBtn2()
    Dprint("ReviveDetailView:onClickTabBtn2")
    self.showIdx = 2
    self:refreshView()
end

function ReviveDetailView:refreshView ()
    self.ui.m_nodeList:removeAllChildren()

    self.ui.m_tabBtn1:setEnabled(self.showIdx ~= 1)
    self.ui.m_tabBtn2:setEnabled(self.showIdx ~= 2)

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeList:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setAnchorPoint(ccp(0, 1))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    self.ui.m_nodeList:addChild(scrollView)
    
    local _data1 = nil
    local _data2 = nil
    
    if self.showIdx == 1 then
        _data1 = ReviveController:getPersonalData("userCemeteryRemain")
        _data2 = ReviveController:getPersonalData("userCemeteryRecalled")
    else
        _data1 = ReviveController:getPersonalData("kingdomCemeteryRemain")
    end
    self.ui.m_labelEmpty:setVisible(true)
    
    local _height = 0
    local _mainNode = cc.Node:create()
    local _index = 0
    -- 剩余
    for k,v in pairs(_data1 or {}) do
        if _index == 0 then
            local _head = ReviveDetailHead:create(1)
            _height = _height + _head:getContentSize().height
            _head:setPosition(ccp(0, -_height))
            _mainNode:addChild(_head)
        end
        _index = 1

        local _cell = ReviveDetailCell:create({armyId=k,num=v})
        _height = _height + _cell:getContentSize().height
        _cell:setPosition(ccp(0, -_height))
        _mainNode:addChild(_cell)
        self.ui.m_labelEmpty:setVisible(false)
    end

    -- 已召回
    _index = 0
    for k,v in pairs(_data2 or {}) do
        if _index == 0 then
            local _head = ReviveDetailHead:create(2)
            _height = _height + _head:getContentSize().height
            _head:setPosition(ccp(0, -_height))
            _mainNode:addChild(_head)
        end
        _index = 1
        local _cell = ReviveDetailCell:create({armyId=k,num=v})
        _height = _height + _cell:getContentSize().height
        _cell:setPosition(ccp(0, -_height))
        _mainNode:addChild(_cell)
        self.ui.m_labelEmpty:setVisible(false)
    end

    scrollView:addChild(_mainNode)
    _mainNode:setPosition(cc.p(0, _height))
    _mainNode:setAnchorPoint(cc.p(0, 1))
    scrollView:setContentSize(cc.size(viewSize.width, _height))
    scrollView:setContentOffset(cc.p(0, viewSize.height - _height))
end

-----------------------------

function ReviveDetailHead:create (type)
    local view = ReviveDetailHead.new()
    if view:initView(type) then
        return view
    end
    return nil
end

function ReviveDetailHead:initView (type)
    Dprint('ReviveDetailHead:initView+++')
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ReviveDetailPopupCell1_v2"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)

    self:addChild(node)

    self:setContentSize(node:getContentSize())

    if type == 1 then
        self.m_desTitleLabel:setString(getLang('165835'))   --165835=剩余流亡者
    else
        self.m_desTitleLabel:setString(getLang('165836'))   --165836=已召回流亡者
    end
    return true
end

-----------------------------

function ReviveDetailCell:create (info)
    local view = ReviveDetailCell.new()
    if view:initView(info) then
        return view
    end
    return nil
end

function ReviveDetailCell:initView (info)
    Dprint('ReviveDetailCell:initView')
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ReviveDetailPopupCell2_v2"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)

    self:addChild(node)

    self:setContentSize(node:getContentSize())

    local armyId = info.armyId

    self.m_picNode:removeAllChildren()
    local iconStr = CCCommonUtilsForLua:call("getPropByIdGroup","arms",armyId,"icon")
    iconStr = string.format("%s_small.png", iconStr)
    local icon = SoldierIconCell:call("create", iconStr, 100, armyId, true, 0)
    self.m_picNode:addChild(icon)

    local _name = CCCommonUtilsForLua:getPropByIdGroup("arms",armyId, "name")
    self.m_nameLabel:setString(getLang(_name))
    
    self.m_numLabel:setString(CC_CMDITOA(info.num))

    return true
end

------------------------

return ReviveDetailView