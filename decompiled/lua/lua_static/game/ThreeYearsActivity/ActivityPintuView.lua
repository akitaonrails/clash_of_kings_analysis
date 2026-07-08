ActivityPintuView = class("ActivityPintuView", function() return PopupBaseView:call("create") end)

local function getAnalyseStr( strs )
	if strs == "" then
		return ""
	end

	local t = string.split(strs, ";")
	local cnt = #t
	if cnt == 1 then
		return _lang(t[1])
	elseif cnt == 2 then
		return _lang_1(t[1], _lang(t[2]))
	elseif cnt == 3 then
		return _lang_2(t[1], _lang(t[2]), _lang(t[3]))
	elseif cnt == 4 then
		return _lang_3(t[1], _lang(t[2]), _lang(t[3]), _lang(t[4]))
	elseif cnt >= 5 then
		return _lang_4(t[1], _lang(t[2]), _lang(t[3]), _lang(t[4]), _lang(t[5]))
	else
		return ""
	end

	return ""
end

function ActivityPintuView:ctor( id )
	self.m_id = tostring(id)
end

function ActivityPintuView.create( id )
	local ret = ActivityPintuView.new(id)
	if ret:initSelf() == false then
		ret = nil
	end
	return ret
end

function ActivityPintuView:initSelf(  )
	MyPrint("ActivityPintuView:initSelf")
	self:init(true, 0)
    self:setHDPanelFlag(true)

    local resname = CCCommonUtilsForLua:call("getPropById", self.m_id, "resnames")
    if resname  ~= "" and DynamicResourceController2:call("checkDynamicResource", resname) == false then
    	-- E100091=领主大人，资源下载中，请稍后尝试操作。
    	CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
    	return false
    end
    CCLoadSprite:call("loadDynamicResourceByName", resname)

    local size = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(size)
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ActivityPintuView"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        MyPrint("nil == node")
        return false
    end
    self:addChild(node)

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	self.m_mainNode:setScale(2)
    end

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	local layer = cc.Layer:create()
    node:addChild(layer, -1)
    self.startTouchPt = cc.p(0, 0)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    layer:registerScriptTouchHandler(touchHandle)
    layer:setTouchEnabled(true)
    layer:setSwallowsTouches(false)

    self.m_picNode:removeAllChildren()

    MyPrint("self.m_id", self.m_id)
    local ids = CCCommonUtilsForLua:call("getPropById", self.m_id, "items")
    self.m_itemIds = string.split(ids, ";")
    local iconNames = string.split(CCCommonUtilsForLua:call("getPropById", self.m_id, "sprnames"), ";")
    local locations = string.split(CCCommonUtilsForLua:call("getPropById", self.m_id, "locations"), ";")
    dump(self.m_itemIds, "self.m_itemIds")
    dump(iconNames, "iconNames")
    dump(locations, "locations")
    if #self.m_itemIds ~= 4 or #iconNames ~= 4 or #locations ~= 4 then
    	MyPrint("count ~= 4 !!!!!!")
    	return false
    end

    self.m_picNode:removeAllChildren()
    self.m_sprs = {}
    for i=1,4 do
    	local spr = CCLoadSprite:call("createSprite", iconNames[i] .. ".png")
    	spr:setAnchorPoint(cc.p(0, 0))
    	local location = string.split(locations[i], ",")
    	if #location ~= 2 then
    		return false
    	end
		spr:setPosition(cc.p(tonumber(location[1]), tonumber(location[2])))
		self.m_picNode:addChild(spr)
		self.m_sprs[i] = spr
    end

    self.m_titleLabel:setString(getAnalyseStr(CCCommonUtilsForLua:call("getPropById", self.m_id, "name")))
    self.m_label1:setString(getAnalyseStr(CCCommonUtilsForLua:call("getPropById", self.m_id, "tips")))
    self.m_label2:setString(getAnalyseStr(CCCommonUtilsForLua:call("getPropById", self.m_id, "desc")))
    self.m_label3:setString(getAnalyseStr(CCCommonUtilsForLua:call("getPropById", self.m_id, "desc_rewards")))
    CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, _lang(CCCommonUtilsForLua:call("getPropById", self.m_id, "button")))

    local rwdItemId = CCCommonUtilsForLua:call("getPropById", self.m_id, "goodsid")
    MyPrint("rwdItemId", rwdItemId)
    local sprName = CCCommonUtilsForLua:call("getIcon", rwdItemId)
    MyPrint("sprName", sprName)

    local color = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(rwdItemId), "color"))
    local colorstr = CCCommonUtilsForLua:call("getToolBgByColor", color)
    local bg = CCLoadSprite:call("createSprite", colorstr)
    bg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_iconNode:addChild(bg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 105, true)
    local spr = CCLoadSprite:call("createSprite", sprName, CCLoadSpriteType.CCLoadSpriteType_GOODS)
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_iconNode:addChild(spr)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 105, true)

    self.m_labelNodes = {}
	self.m_labelNodes[1] = self.m_lt_label_node
	self.m_labelNodes[2] = self.m_rt_label_node
	self.m_labelNodes[3] = self.m_rb_label_node
	self.m_labelNodes[4] = self.m_lb_label_node

	self.m_picTouchNodes = {}
	self.m_picTouchNodes[1] = self.m_lt_touchNode
	self.m_picTouchNodes[2] = self.m_rt_touchNode
	self.m_picTouchNodes[3] = self.m_rb_touchNode
	self.m_picTouchNodes[4] = self.m_lb_touchNode

	return true
end



function ActivityPintuView:refresh(  )
	
	local valid = true
	for i=1,4 do
		-- 道具数量刷新
		local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemIds[i]))
		local cnt = 0
		if tinfo ~= nil then
			cnt = tinfo:call("getCNT")
		end
		local colorstr = "<c 1edc04ff>" -- 绿色
		if cnt < 1 then
			colorstr = "<c f3000fff>" -- 红色
			valid = false
		end
		local cntstr = "<s 20>" .. colorstr .. tostring(cnt) .. "<c eccf8fff>/1"

		local tlabel = cc.Label:create()
		tlabel:setString(tostring(cnt) .. "/1")
		tlabel:setSystemFontSize(20)
		local tsize = tlabel:getContentSize()

		local richText = IFHyperlinkText:call("create", cntstr, cc.size(tsize.width + 5, tsize.height + 2), true)
		if i == 2 or i == 3 then
			richText:setAnchorPoint(cc.p(1, 0.5))
		else
			richText:setAnchorPoint(cc.p(0, 0.5))
		end
		self.m_labelNodes[i]:removeAllChildren()
		self.m_labelNodes[i]:addChild(richText)

		-- 图片颜色刷新
		if cnt < 1 then
			CCCommonUtilsForLua:call("setSpriteGray", self.m_sprs[i], true)
		else
			CCCommonUtilsForLua:call("setSpriteGray", self.m_sprs[i], false)
		end
	end

	self.m_btn:setEnabled(valid)
end

function ActivityPintuView:onEnter(  )
	self:refresh()
	local function onGetMsgExcBack( ref )
		self:refresh()
	end
	local handler1 = self:registerHandler(onGetMsgExcBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_couplets_exchange_end")

end

function ActivityPintuView:onExit(  )
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_couplets_exchange_end")
	
end

function ActivityPintuView:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	self.m_iconNode:removeChildByTag(123123)
    if isTouchInside(self.m_touchNode, x, y) == false then
        return true
    end

    for i=1,4 do
    	if isTouchInside(self.m_picTouchNodes[i], x, y) == true then
    		return true
    	end
    end

    if isTouchInside(self.m_iconTouchNode, x, y) then
    	local rwdItemId = CCCommonUtilsForLua:call("getPropById", self.m_id, "goodsid")
    	local name = CCCommonUtilsForLua:call("getNameById", tostring(rwdItemId))
		local desc = CCCommonUtilsForLua:call("getPropById", tostring(rwdItemId), "description")
		desc = getLang(desc)
		local node = CommonItemDescNode:call("create", name, desc)
		local size = node:getContentSize()
		node:setTag(123123)
		node:setPosition(cc.p(0, size.height * 0.5 + 55))
		self.m_iconNode:addChild(node)
		return true
	end

	if isTouchInside(self.m_btn, x, y) then
		return true
	end

    return false
end

function ActivityPintuView:onTouchMoved( x, y )
	if isTouchInside(self.m_iconTouchNode, x, y) == false then
		self.m_iconNode:removeChildByTag(123123)
	end
end

function ActivityPintuView:onTouchEnded( x, y )
	self.m_iconNode:removeChildByTag(123123)

    local dis = 10
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        dis = 20
    end
    if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
        return
    end

    for i=1,4 do
    	if isTouchInside(self.m_picTouchNodes[i], x, y) then
    		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
			local view = ItemGetMethodView:create(self.m_itemIds[i])
			PopupViewController:call("addPopupView", view)
			return
		end
    end

    if isTouchInside(self.m_btn, x, y) and self:isToolCntEnough() == false then
    	-- 151865  还未收集齐指定道具，无法获得该奖励。
    	CCCommonUtilsForLua:call("flyHint", "", "", _lang("151865"))
    	return
    end

    if isTouchInside(self.m_touchNode, x, y) == false then
    	self:call("closeSelf")
    end
end

function ActivityPintuView:onClickCloseBtn(  )
	self:call("closeSelf")
end

function ActivityPintuView:onClickBtn(  )
	if self:isToolCntEnough() then
		TriggerEventUtils.startCharacterExchange(self.m_id)
	end
	self.m_btn:setEnabled(false)
end

function ActivityPintuView:isToolCntEnough(  )
	MyPrint("ActivityPintuView:isToolCntEnough")
	for i=1,4 do
		local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemIds[i]))
		if nil == tinfo then
			return false
		end
		if tinfo:call("getCNT") < 1 then
			return false
		end
	end
	MyPrint("ActivityPintuView:isToolCntEnough true")
	return true
end

