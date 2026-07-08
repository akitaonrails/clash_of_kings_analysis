local AllianceBossTipView = class("AllianceBossTipView", 
    function()
        return PopupBaseView:create()            
    end
)

function AllianceBossTipView:create()
	MyPrint("AllianceBossTipView:create")
    local view = AllianceBossTipView.new()
    Drequire("game.allianceBoss.AllianceBossTipView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function AllianceBossTipView:initView(  )
	
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	self:setData()
	
	return true
end

function AllianceBossTipView:setData()
	local _xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_boss_des")
    if not _xmlData then
        -- print('AllianceBossTipView:setData [alliance_boss_des is nil]')
        return false
    end
    local _infoData = {}
    for k,v in pairs(_xmlData) do
        table.insert(_infoData, v)
    end

    table.sort(_infoData, function ( a,b )
        return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
    end)
    if table_is_empty(_infoData) then
        -- print('AllianceBossTipView:setData [_infoData is empty]')
        return false
    end

	-- 创建表格
	self.ui.m_listNode:removeAllChildren()
    local _scrollView = cc.ScrollView:create()
    local _viewSize = self.ui.m_listNode:getContentSize()
    
    _scrollView:setViewSize(_viewSize)
    _scrollView:setPosition(CCPoint(0,0))
    _scrollView:setScale(1.0)
    _scrollView:ignoreAnchorPointForPosition(true)
    _scrollView:setDirection(1)
    _scrollView:setClippingToBounds(true)
    _scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(_scrollView)

    local _height = 0
    local _offsetX = 5  --x偏移
    local _txtWidth = _viewSize.width - _offsetX - _offsetX
    local _mainNode = cc.Node:create()
    local flag = true
    local _height2 = 0
    for i,v in ipairs(_infoData) do
    	local _txtWord = ''
    	_txtWord = getLang(v.des)
    	local _fontSize = tonumber(v.size) or 20
        local _txt = cc.Label:createWithSystemFont(_txtWord, "Helvetica", _fontSize, cc.size(0.0,0))
        local _colorTable = {0, 0, 0}
        local _colorList = string.split(v.color, ';')
        for i,v in ipairs(_colorList or {}) do
            _colorTable[i] = tonumber(v) or 0                
        end
        _txt:setColor(cc.c3b(_colorTable[1],_colorTable[2],_colorTable[3]))
        _txt:setDimensions(_txtWidth, 0)
        _txt:setAnchorPoint(cc.p(0, 0))
        _mainNode:addChild(_txt)
        _height = _height + _txt:getContentSize().height
        _txt:setPosition(cc.p(_offsetX, -_height))
        if flag then 
            _height2 = _txt:getContentSize().height
            flag = false
        end
    end
    _scrollView:addChild(_mainNode)
    _mainNode:setPosition(cc.p(0, math.max(_height, _viewSize.height-_height2)))
    -- _mainNode:setPosition(cc.p(0, _height))
    _mainNode:setAnchorPoint(cc.p(0, 1))
    _scrollView:setContentSize(cc.size(_viewSize.width, _height))
    -- _scrollView:setViewSize(cc.size(_viewSize.width, math.min(_viewSize.height,_height)))
    if _viewSize.height > _height then
        _scrollView:setContentOffset(cc.p(0, 0))
        _scrollView:setTouchEnabled(false)
    else
        _scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))
    end





end

function AllianceBossTipView:onTouchBegan( x,y )
	return true
end

function AllianceBossTipView:onTouchMoved( x,y )
		
end

function AllianceBossTipView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg, x ,y) then 
		self:call("closeSelf")
	end
end

function AllianceBossTipView:onCloseButtonClick(  )
    self:call("closeSelf")
end

return AllianceBossTipView