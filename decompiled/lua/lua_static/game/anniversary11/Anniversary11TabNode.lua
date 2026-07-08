local Anniversary11TabNode = class("Anniversary11TabNode", cc.Node)
local Anniversary11TabBtn = class("Anniversary11TabBtn", cc.TableViewCell)

function Anniversary11TabNode:create(params)
	local node = Anniversary11TabNode.new()
	if node:initNode(params) then return node end
end

function Anniversary11TabNode:initNode(params)
	self.params = params
	self:createTabs()
	return true
end

function Anniversary11TabNode:createTabs()
	local m_tabNode = self.params.m_tabNode
	self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:setViewSize(m_tabNode:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_scrollView:setAnchorPoint(cc.p(0, 0))
    self.m_scrollView:setClippingToBounds(false)
    self.m_scrollView:setSwallowsTouches(true)
	m_tabNode:addChild(self.m_scrollView)
  
    local tabList = self.params.tabList
    local tabCount = #tabList
	self.topTableView = {}
	local width = 0
	for i = 1, tabCount, 1 do
		local cell = Anniversary11TabBtn.new({ccbi=self.params.ccbi, tabIdx=i, selectCb=self.params.changeTabSelect, data=tabList[i], totalCount = tabCount})
		self.m_scrollView:addChild(cell)
		cell:setPosition(ccp(width, 0))
		width = width+cell:getContentSize().width
		self.topTableView[i] = cell
	end

	self.m_scrollView:setContentSize(cc.size(width, m_tabNode:getContentSize().height))
end

function Anniversary11TabNode:setOffsetByIdx(idx)
    if not self.m_scrollView then return end

    local tabBtn = self.topTableView[idx]
    if not tabBtn then return end
    local width = self.params.m_tabNode:getContentSize().width
    local tabWidth = tabBtn:getContentSize().width
    local num = width/tabWidth
    if idx>num then
        local offSetX = (num-idx)*tabWidth
        self.m_scrollView:setContentOffset(CCPoint(offSetX, 0))
    end
end

----------------------------------------------------------------
function Anniversary11TabBtn:ctor(param)
    utils.getExtendClass( "Template_ui" ):create(self,param.ccbi,0,nil,true,{})
	self.tabIdx = param.tabIdx
    self.selectCb = param.selectCb
    local tabData = param.data
    self.showLine = param.tabIdx~=param.totalCount
    local sf = CCLoadSprite:call("getSF", "anni11NA_st_num"..param.tabIdx..".png")
    if sf then
        self.ui.m_numSpr:setSpriteFrame(sf)
    else
        self.ui.m_numSpr:setVisible(false)
        self.ui.m_lbName:setString(param.tabIdx)
    end
    if self.ui.m_line then
        self.ui.m_line:setVisible(self.showLine)
    end
    self:updateRedPt(tabData.redNum)
    self:updateSelect(false)
    self:setUnSelectGray(false)

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end

function Anniversary11TabBtn:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function Anniversary11TabBtn:onTouchMoved(x, y)
end

function Anniversary11TabBtn:onTouchEnded( x,y )
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 then 
    	return 
    end
    if self.selectCb then
        self.selectCb(self.tabIdx)
    end
end

function Anniversary11TabBtn:updateSelect(selected)
    self.ui.m_selectSp:setVisible(selected)
	self.ui.m_unselectSp:setVisible(not selected)
    if self.ui.m_unselectSpGray then
        self.ui.m_unselectSpGray:setVisible(false)
    end
end

function Anniversary11TabBtn:setUnSelectGray(isGray)
    if self.ui.m_unselectSpGray then
        self.ui.m_unselectSpGray:setVisible(isGray)
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_unselectSp, isGray)
    end
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_numSpr, isGray)
end

function Anniversary11TabBtn:updateRedPt(redNum)
    self.redNum = atoi(redNum)
    if self.ui.m_redPointSpr then
        self.ui.m_redPointSpr:setVisible(self.redNum>0)
    end
end
----------------------------------------------------------------

return Anniversary11TabNode