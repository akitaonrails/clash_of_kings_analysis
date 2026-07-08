NeutralLandMinimapIntroView = class("NeutralLandMinimapIntroView", function()
        return PopupBaseView:create()
    end
)
NeutralLandMinimapIntroView.__index = NeutralLandMinimapIntroView

local NeutralLandMinimapIntro_Cell_Height = 110
local NeutralLandMinimapIntro_Cell_Width = 520
local NeutralLandMinimapGoods_Width = 70
local data = {}--1,2,3,4
local cellData = {}--"0;1;3;200101", "2;3;5;200101", "200101;200102", "200103;200104;200105"
------------------------------------------ NeutralLandMinimapIntroCell Start --------------------------------------------
local NeutralLandMinimapIntroCell = class("NeutralLandMinimapIntroCell", function()
    return cc.Node:create()
end)

function NeutralLandMinimapIntroCell:create(index)
    local ret = NeutralLandMinimapIntroCell.new()
    if ret:init(index) == false then
    	return nil
    end
    return ret
end

function NeutralLandMinimapIntroCell:init(index)
	--初始化界面
	self.m_index = index

	local str = getLang("165188", tostring(self.m_index))
	local label = cc.Label:createWithSystemFont(str, "Helvetica", 22, cc.size(0.0,0))
	label:setAnchorPoint(cc.p(0, 1))
	label:setColor(cc.c3b(63,33,16))
	label:setPosition(cc.p(0, NeutralLandMinimapIntro_Cell_Height))
	self:addChild(label)

	if cellData[index] == nil or cellData[index] == "" then
		return false
	end

	local tempData = cellData[index]
	local tempTbl = string.split(tempData, ";")
	if tempTbl == nil or table_is_empty(tempTbl) then
		return false
	end

	local dataNum = #tempTbl
	if dataNum > 7 then
		dataNum = 7
	end
	local x = 15 + (7 - dataNum) / 2 * NeutralLandMinimapGoods_Width
	for i=1,dataNum do
		local node = cc.Node:create()
		node:setScale(0.6)

		local bg = CCLoadSprite:call("createSprite", "icon_kuang.png")
		bg:setAnchorPoint(cc.p(0,0))
		node:addChild(bg)

		local itemId = tonumber(tempTbl[i])
		if itemId < 10 then
			local pic = CCCommonUtilsForLua:call("getResourceIconByTypeNew", itemId)
			local spr = CCLoadSprite:call("createSprite", pic)
			spr:setPosition(cc.p(57, 57))
			CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
			node:addChild(spr)
		else
			local color = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "color")
	    	local picBg = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(color))
	    	local sprBg = CCLoadSprite:call("createSprite", picBg)
	        local pic = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
	        local spr = CCLoadSprite:call("createSprite", pic)
			CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 100, true)
			CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
			sprBg:setPosition(cc.p(57, 57))
			spr:setPosition(cc.p(57, 57))
	       	node:addChild(sprBg)
	       	node:addChild(spr)
	    end

		self:addChild(node)
		node:setPosition(cc.p(x + (i - 1) * NeutralLandMinimapGoods_Width, 10))
	end
	return true
end
------------------------------------------ NeutralLandMinimapIntroCell End --------------------------------------------

------------------------------------------ NeutralLandMinimapIntroView Start --------------------------------------------

function NeutralLandMinimapIntroView:create()
	local view = NeutralLandMinimapIntroView.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function NeutralLandMinimapIntroView:initView()
	if self:init(true, 0) == false then
		MyPrint("NeutralLandMinimapIntroView init error")
    	return false
	end

	self:setHDPanelFlag(true)

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/NeutralMinimapResourceIntroView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("NeutralLandMinimapIntroView loadccb error")
		return false
	end

	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)

  	self.m_titleLabel:setString(getLang("165190"))
  	self.m_descLabel:setString(getLang("165189"))
  	self.m_tipLabel:setString(getLang("165189"))
  	local height = self.m_descLabel:getContentSize().height
  	if height > 50 then
  		self.m_infoBg:setContentSize(CCSize(self.m_infoBg:getContentSize().width, self.m_infoBg:getContentSize().height - height))
		self.m_infoList:setContentSize(CCSize(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height - height))  		
	end

	local tempData = CCCommonUtilsForLua:getGroupByKey("item_neutralServer_resource_show")
  	for key,value in pairs(tempData) do
  		if value.level ~= nil and value.item ~= nil then
	  		data[#data + 1] = tonumber(value.level)
	  		cellData[tonumber(value.level)] = value.item
	  	end
  	end
  	-- function sort(a,b)
   --  	return a.quality > b.quality
  	-- end
  	table.sort(data)
	dump(data, "NeutralLandMinimapIntroView: data is ")
	dump(cellData, "NeutralLandMinimapIntroView: cellData is ")
	
  	local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

		local cH = self.m_infoList:getContentSize().height
        local height = 0
        local mainNode = cc.Node:create();
        for i=1,#data do
			local cell = NeutralLandMinimapIntroCell:create(data[i])
        	mainNode:addChild(cell)
        	height = height + NeutralLandMinimapIntro_Cell_Height
    		cell:setPosition(cc.p(0, 0 - height))
        end

        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        scrollView:setContentSize(CCSize(NeutralLandMinimapIntro_Cell_Width,height))
        scrollView:setContentOffset(CCPoint(0, cH - height))
        self.m_infoList:addChild(scrollView);
    end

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

        MyPrint("NeutralLandMinimapIntroView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

    return true
end

function NeutralLandMinimapIntroView:onEnter()
end

function NeutralLandMinimapIntroView:onExit()
end

function NeutralLandMinimapIntroView:onTouchBegan(x, y)
	return true
end

function NeutralLandMinimapIntroView:onTouchMoved(x, y)
end

function NeutralLandMinimapIntroView:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		MyPrint("NeutralLandMinimapIntroView:onTouchEnded touchInside m_touchNode")
		self:call("closeSelf")
	end
end

return NeutralLandMinimapIntroView







