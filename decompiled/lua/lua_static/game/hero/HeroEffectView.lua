HeroEffectView = class("HeroEffectView", function()
        return PopupBaseView:create()
    end
)
HeroEffectView.__index = HeroEffectView

-- package.loaded["game.hero.HeroManager"] = nil
local HeroManager = require("game.hero.HeroManager")

local HeroEffect_Cell_Height = 30
local HeroEffect_Cell_Width = 540

------------------------------------------ HeroEffectCell Start --------------------------------------------
local HeroEffectCell = class("HeroEffectCell", function()
    return cc.Node:create()
end)

function HeroEffectCell:create(itemId,heroId)
    local ret = HeroEffectCell.new()
    if ret:init(itemId,heroId) == false then
    	return nil
    end
    return ret
end

function HeroEffectCell:init(itemId,heroId)
	--初始化界面
	self.m_itemId = itemId
	self.m_heroId = heroId

	self:setContentSize(CCSizeMake(HeroEffect_Cell_Width, HeroEffect_Cell_Height))

	-- "name"名称
	-- "effect"作用号
	-- "show"0为百分比1为数值
	-- "buff"0:不加1：减号2：加号
	MyPrint("HeroEffectCell:effect itemId is "..self.m_itemId)
	local name = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "name")
	MyPrint("HeroEffectCell:effect name is "..name)
	local tmpStr = getLang(name)
	local label1 = cc.Label:createWithSystemFont(tmpStr, "Helvetica", 22, cc.size(0.0,0))
	label1:setAnchorPoint(cc.p(0, 0.5))
	label1:setColor(cc.c3b(63,33,16))
	label1:setPosition(cc.p(10, HeroEffect_Cell_Height / 2))
	self:addChild(label1)

	local effect = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "effect")
	local show = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "show")
	local buff = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "buff")

	local num = 0
  	local heroEffect = HeroManager.getHeroEffectInfo(self.m_heroId)
  	local now = LuaController:call("getTimeStamp")
	local effecTable = string.split(effect, "|")
	if heroEffect ~= nil then
		for i,v in ipairs(effecTable) do
			local effId = v
			local tmp = string.split(effId, ";")
			if #tmp > 0 then
				local effId = tmp[1]
				MyPrint("tmpTable size is larger than 0 effId is "..effId)
				for i,v in ipairs(heroEffect) do
					if effId == tostring(v.effectId) then
				  		local endTime = tonumber(v.endTime)
				  		local effectNum = tonumber(v.effectNum)
				  		if endTime > now then
				  			num = num + effectNum
				  		end
				  	end
			  	end
			end
		end
	end 	

	tmpStr = ""
	if buff == "1" then
		tmpStr = "-"..string.format("%0.1f",num)
	elseif buff == "2" then
		tmpStr = "+"..string.format("%0.1f",num)
	else
		tmpStr = string.format("%0.1f",num)
	end

	if show == "0" then
		tmpStr = tmpStr.."%"
	end

	MyPrint("HeroEffectCell:effect value is "..tmpStr)
	local label2 = cc.Label:createWithSystemFont(tmpStr, "Helvetica", 22, cc.size(0.0,0))
	label2:setAnchorPoint(cc.p(1.0, 0.5))
	label2:setColor(cc.c3b(100,0,0))
	label2:setPosition(cc.p(HeroEffect_Cell_Width - 10, HeroEffect_Cell_Height / 2))
	self:addChild(label2)
	return true
end
------------------------------------------ HeroEffectCell End --------------------------------------------

------------------------------------------ HeroEffectView Start --------------------------------------------

function HeroEffectView:create(heroId)
	local view = HeroEffectView.new()
	if view:initView(heroId) == false then
		return nil
	end
  	return view
end

function HeroEffectView:initView(heroId)
	if self:init(true, 0) == false then
		MyPrint("HeroEffectView init error")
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
		MyPrint("HeroEffectView loadccb error")
		return false
	end

	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)

  	-- 读前台表获取数据
  	local xmlData = CCCommonUtilsForLua:getGroupByKey("general_detail")
  	-- dump(xmlData, "HeroEffectView: m_data is ")

  	local sortData = {}
  	for k,v in pairs(xmlData) do
  		table.insert(sortData,{itemId = k, order = v.order})
  	end

  	function sortByOrder(a, b)
		return tonumber(a.order) < tonumber(b.order)
	end
	table.sort(sortData, sortByOrder)

	self.heroId = heroId
  	self.m_data = sortData
  	-- dump(self.m_data, "HeroEffectView: m_data with heroId "..self.heroId)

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
        for i,v in ipairs(self.m_data) do
        	local num = 1
			local cell = HeroEffectCell:create(v.itemId,self.heroId)
        	mainNode:addChild(cell)
        	height = height + HeroEffect_Cell_Height
    		cell:setPosition(cc.p(0, 0 - height))
        end

        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        scrollView:setContentSize(CCSize(HeroEffect_Cell_Width,height))
        scrollView:setContentOffset(CCPoint(0, cH - height))
        self.m_infoList:addChild(scrollView);
    end
    self.m_titleTxt:setString(getLang("169636"))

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

        MyPrint("HeroEffectView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

    return true
end

function HeroEffectView:onEnter()
end

function HeroEffectView:onExit()
end

function HeroEffectView:onTouchBegan(x, y)
	return true
end

function HeroEffectView:onTouchMoved(x, y)
end

function HeroEffectView:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		MyPrint("HeroEffectView:onTouchEnded touchInside m_touchNode")
		self:call("closeSelf")
	end
end

return HeroEffectView







