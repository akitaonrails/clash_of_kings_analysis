DragonEffectView = class("DragonEffectView", function()
        return PopupBaseView:create()
    end
)
DragonEffectView.__index = DragonEffectView

local DragonEffect_Cell_Height = 30
local DragonEffect_Cell_Width = 540

------------------------------------------ DragonEffectCell Start --------------------------------------------
local DragonEffectCell = class("DragonEffectCell", function()
    return cc.Node:create()
end)

function DragonEffectCell:create(itemId, title)
    local ret = DragonEffectCell.new()
    if ret:init(itemId, title) == false then
    	return nil
    end
    return ret
end

function DragonEffectCell:init(itemId, title)
	--初始化界面
	self.m_itemId = itemId
	self.m_title = title

	if self.m_title ~= "" then
		MyPrint("DragonEffectCell:effect title is "..self.m_title)
		local spr = CCLoadSprite:call("createScale9Sprite", "rect_2.png")
		spr:setAnchorPoint(cc.p(0, 0))
		spr:setContentSize(CCSizeMake(DragonEffect_Cell_Width, DragonEffect_Cell_Height))
		spr:setPosition(cc.p(0, DragonEffect_Cell_Height))
		self:addChild(spr)
		local label = cc.Label:createWithSystemFont(self.m_title, "Helvetica", 24, cc.size(0.0,0))
		label:setAnchorPoint(cc.p(0.5, 0.5))
		label:setColor(cc.c3b(219,202,170))
		label:setPosition(cc.p(DragonEffect_Cell_Width / 2, DragonEffect_Cell_Height * 1.5))
		self:addChild(label)
		self:setContentSize(CCSizeMake(DragonEffect_Cell_Width, DragonEffect_Cell_Height * 2))
	else
		self:setContentSize(CCSizeMake(DragonEffect_Cell_Width, DragonEffect_Cell_Height))
	end

	-- "name"名称
	-- "effect"作用号
	-- "show"0为百分比1为数值
	-- "buff"0:不加1：减号2：加号
	MyPrint("DragonEffectCell:effect itemId is "..self.m_itemId)
	local name = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "name")
	MyPrint("DragonEffectCell:effect name is "..name)
	local tmpStr = getLang(name)
	local label1 = cc.Label:createWithSystemFont(tmpStr, "Helvetica", 22, cc.size(0.0,0))
	label1:setAnchorPoint(cc.p(0, 0.5))
	label1:setColor(cc.c3b(63,33,16))
	label1:setPosition(cc.p(10, DragonEffect_Cell_Height / 2))
	self:addChild(label1)

	local effect = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "effect")
	MyPrint("DragonEffectCell:effect is "..effect)
	local show = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "show")
	MyPrint("DragonEffectCell:effect show is "..show)
	local buff = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "buff")
	MyPrint("DragonEffectCell:effect buff is "..buff)
	local num = CCCommonUtilsForLua:call("getEffectValueByNum", tonumber(effect))
	MyPrint("DragonEffectCell:effect num is "..num)

	tmpStr = ""
	if buff == "1" then
		tmpStr = "-"..tostring(num)
	elseif buff == "2" then
		tmpStr = "+"..tostring(num)
	else
		tmpStr = tostring(num)
	end

	if show == "0" then
		tmpStr = tmpStr.."%"
	end

	MyPrint("DragonEffectCell:effect value is "..tmpStr)
	local label2 = cc.Label:createWithSystemFont(tmpStr, "Helvetica", 22, cc.size(0.0,0))
	label2:setAnchorPoint(cc.p(1.0, 0.5))
	label2:setColor(cc.c3b(100,0,0))
	label2:setPosition(cc.p(DragonEffect_Cell_Width - 10, DragonEffect_Cell_Height / 2))
	self:addChild(label2)
	return true
end
------------------------------------------ DragonEffectCell End --------------------------------------------

------------------------------------------ DragonEffectView Start --------------------------------------------

function DragonEffectView:create()
	local view = DragonEffectView.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function DragonEffectView:initView()
	if self:init(true, 0) == false then
		MyPrint("DragonEffectView init error")
    	return false
	end

	self:setHDPanelFlag(true)

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonEffectView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("DragonEffectView loadccb error")
		return false
	end

	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)

  	-- 读前台表获取数据
  	local tempData = CCCommonUtilsForLua:getGroupByKey("dragon_detail")
  	local sortData = {}
  	self.m_data = sortData
  	for key,value in pairs(tempData) do
  		table.insert(sortData, key)
  	end
  	table.sort(sortData)
	dump(self.m_data, "DragonEffectView: m_data is ")
	
  	local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        -- scrollView:setClippingToBounds(true)
        -- scrollView:setBounceable(true)

		local cH = self.m_infoList:getContentSize().height
        local height = 0
        local i = 0
        local mainNode = cc.Node:create();
        for i,v in ipairs(self.m_data) do
        	local title = ""
        	if i == 0 then
        		title = getLang("164664")
        	end
			local cell = DragonEffectCell:create(v, title)
        	mainNode:addChild(cell)
        	height = height + DragonEffect_Cell_Height
        	if i == 0 then
        		height = height + DragonEffect_Cell_Height
    		end
    		cell:setPosition(cc.p(0, 0 - height))
        	i = i + 1
        end

        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        scrollView:setContentSize(CCSize(DragonEffect_Cell_Width,height))
        scrollView:setContentOffset(CCPoint(0, cH - height))
        self.m_infoList:addChild(scrollView);
    end
    self.m_titleTxt:setString(getLang("164663"))

	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
	local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

        MyPrint("DragonEffectView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

    return true
end

function DragonEffectView:onEnter()
end

function DragonEffectView:onExit()
end

function DragonEffectView:onTouchBegan(x, y)
	return true
end

function DragonEffectView:onTouchMoved(x, y)
end

function DragonEffectView:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		MyPrint("DragonEffectView:onTouchEnded touchInside m_touchNode")
		self:call("closeSelf")
	end
end

return DragonEffectView







