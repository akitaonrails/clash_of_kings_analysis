NeutralResourceDetailView = class("NeutralResourceDetailView", function()
        return PopupBaseView:create()
    end
)
NeutralResourceDetailView.__index = NeutralResourceDetailView
local WorldMarchDetailUpdateCommand = require("game.command.WorldMarchDetailUpdateCommand")
------------------------------------------ NeutralResourceDetailView Start --------------------------------------------
function NeutralResourceDetailView:create(cityIndex)
	local view = NeutralResourceDetailView.new()
	if view:initView(cityIndex) == false then
		return nil
	end
  	return view
end

function NeutralResourceDetailView:initView(cityIndex)
	if self:init(true, 0) == false then
		MyPrint("NeutralResourceDetailView init error")
    	return false
	end
	CCLoadSprite:call("loadDynamicResourceByName", "newHero")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	self:setHDPanelFlag(true)

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/NeutralResourceDetailView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("NeutralResourceDetailView loadccb error")
		return false
	end

	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)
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
	self.cityIndex = cityIndex
    self.soldiersNum = 0
	local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.m_listNode:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_listNode:addChild(scrollView);
    end
    self.m_scrollView = scrollView
    self:refreshView()
    return true
end

function NeutralResourceDetailView:refreshView()
	self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    MyPrint("NeutralResourceTilePopup:refreshView")
    local dataMap = self.cityInfo:call("getLuaMap")
    dump(dataMap, "NeutralResourceTilePopup:refreshView dump dataMap ")

    if dataMap == nil then
    	return
    end

    if dataMap.id == nil then
    	return
    end

    local resId = tostring(dataMap.id)
    local resType = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "type"))
    local itemId = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "goods"))
    local count = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "num"))
    local load = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "load"))
    self.gatherTime = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "gather_time"))
    local level = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "level"))
    local name = CCCommonUtilsForLua:call("getPropById", resId, "name")

    self.m_titleLabel:setString(getLang("149000", tostring(level), getLang(name)))
	local point = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
	self.m_posLabel:setString(getLang("149001", tostring(point.x), tostring(point.y)))

    if resType == 2 then -- 资源矿
        local pic = CCCommonUtilsForLua:call("getResourceIconByType", itemId)
       	local spr = CCLoadSprite:call("createSprite", pic)
       	self.m_picNode:removeAllChildren()
       	self.m_picNode:addChild(spr)
       	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
       	self.m_itemLabel:setString(CCCommonUtilsForLua:call("getResourceNameByType", itemId))
       	self.m_resLabel:setString(tostring(count))
       	self.m_goodsLabel:setVisible(false)
    elseif resType == 1 then -- 道具矿
    	local color = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "color")
    	local picBg = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(color))
    	local sprBg = CCLoadSprite:call("createSprite", picBg)
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
        local spr = CCLoadSprite:call("createSprite", pic)
       	self.m_picNode:removeAllChildren()
       	self.m_picNode:addChild(sprBg)
       	self.m_picNode:addChild(spr)
       	CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 100, true)
       	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
       	self.m_itemLabel:setString(CCCommonUtilsForLua:call("getNameById", tostring(itemId)))
       	self.m_goodsLabel:setString("X"..tostring(count))
       	self.m_resLabel:setVisible(false)
    end

    hyperText = "<s 20><c 3d0000ff>"..getLang("149004", "<c fffbdbff>"..CC_CMDITOA(load))
    local dateLabel1 = IFHyperlinkText:call("create",hyperText,cc.size(550,0),true)
    dateLabel1:setAnchorPoint(cc.p(0.5,0.5))
    self.m_loadNode:removeAllChildren()
    self.m_loadNode:addChild(dateLabel1)

    local totalLoad = 0
    local mainCityLv = FunBuildController:call("getMainCityLv")
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    local tempData = CCCommonUtilsForLua:getGroupByKey("sp_load")
    for key,value in pairs(tempData) do
        if tonumber(key) % 100 == mainCityLv then
            totalLoad = value.load
        end
    end
    totalLoad = (100 + NeutralLandManager.m_addLoad) / 100 * totalLoad

    hyperText = "<s 22><c 3d0000ff>"..getLang("149005", "<c fffbdbff>"..CC_CMDITOA(NeutralLandManager.m_curLoad), CC_CMDITOA(totalLoad))
    local dateLabel2 = IFHyperlinkText:call("create",hyperText,cc.size(550,0),true)
    dateLabel2:setAnchorPoint(cc.p(0.5,0.5))
    self.m_myLoadNode:removeAllChildren()
    self.m_myLoadNode:addChild(dateLabel2)

    local scheduler = cc.Director:getInstance():getScheduler()
	if self.entry ~= nil and scheduler ~= nil then
        scheduler:unscheduleScriptEntry(self.entry)
    end
	local function onEnterFrame()
		self:setTime()
	end
    if scheduler ~= nil then
        self.entry = scheduler:scheduleScriptFunc(onEnterFrame, 1.0, false)
    end
    onEnterFrame()
end

function NeutralResourceDetailView:refreshTroopsInfo(ref)
	MyPrint("NeutralResourceDetailView:refreshTroopsInfo")
	if ref == nil then
		return
	end

	ref = dictToLuaTable(ref)
	if ref == nil then
		return
	end

	local data = {}
    self.soldiersNum = 0
	if ref.petDragon ~= nil then
		local tbl = ref.petDragon
		tbl.type = "dragon"
		data[#data + 1] = tbl
	end

	if ref.newGeneral ~= nil then
		local tbl = ref.newGeneral
		tbl.type = "newGeneral"
		data[#data + 1] = tbl
	end

	if ref.soldiers ~= nil then
		local tbl = ref.soldiers
		for i=1,#tbl do
			local subTbl = tbl[i]
			subTbl.type = "soldier"
			data[#data + 1] = subTbl
            self.soldiersNum = self.soldiersNum + subTbl.count
		end
	end
	dump(data, "NeutralResourceDetailView refreshTroopsInfo dump data")

	if self.m_scrollView ~= nil then
		self.m_scrollView:getContainer():removeAllChildren()
		local cH = self.m_listNode:getContentSize().height
	    local height = 0
	    local x = 0
	    local mainNode = cc.Node:create();
	    for i=1,#data do
	    	local dict = luaToDict(data[i])
	    	local cell = ResourceTroopInfo:call("create", dict)
	    	mainNode:addChild(cell)
	    	if i % 2 == 1 then
		    	height = height + 150
		    	x = 25
		    else
		    	x = 275
		    end
	    	cell:setPosition(cc.p(x, 0 - height))
		end

	    self.m_scrollView:addChild(mainNode);
	    mainNode:setPosition(cc.p(0, height))
	    self.m_scrollView:setContentSize(CCSize(self.m_listNode:getContentSize().width,height))
	    self.m_scrollView:setContentOffset(CCPoint(0, cH - height))
    end
end

function NeutralResourceDetailView:onEnter()
	local function onHandleRefresh( ref )
		MyPrint("NeutralResourceDetailView:onHandleRefresh")
		self:refreshTroopsInfo(ref)
	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onHandleRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "GET_MARCH_DETAIL_UPDATE_COMMAND")
	MyPrint("NeutralResourceDetailView:onEnter registerScriptObserver")
	local uuid = WorldController:call("isSelfMarchAtCityIndex", self.cityIndex)
	if uuid ~= "" then
		local cmd = WorldMarchDetailUpdateCommand:create(uuid)
		cmd:send()
	end
end

function NeutralResourceDetailView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_MARCH_DETAIL_UPDATE_COMMAND")
    local scheduler = cc.Director:getInstance():getScheduler()
	if self.entry ~= nil and scheduler ~= nil then
        scheduler:unscheduleScriptEntry(self.entry)
    end
end

function NeutralResourceDetailView:setTime()
	MyPrint("NeutralResourceDetailView:setTime")
	local marchUuid = WorldController:call("isSelfMarchAtCityIndex", self.cityIndex)
	if marchUuid == "" then
		MyPrint("NeutralResourceDetailView:setTime marchUuid is empty")
	end
	local marchInfo = WorldController:call("getWorldMarchInfoByUuid", marchUuid)
	if marchInfo == nil then
		MyPrint("NeutralResourceDetailView:setTime marchInfo is nil")
	end

    local now = LuaController:call("getTimeStamp")
    local startTime = marchInfo:getProperty("digStartTime") / 1000
    MyPrint("NeutralResourceDetailView:setTime now is "..tostring(now))
    MyPrint("NeutralResourceDetailView:setTime startTime is "..tostring(startTime))
    
    local realGatherTime = self.gatherTime
    if NeutralLandManager.soldierMinusTimeStr ~= "" then 
        local soldierMinusTimeVec = string.split(NeutralLandManager.soldierMinusTimeStr, "|")
        if #soldierMinusTimeVec == 2 then 
            realGatherTime = realGatherTime - math.min((realGatherTime * math.floor(self.soldiersNum / tonumber(soldierMinusTimeVec[1])) * tonumber(soldierMinusTimeVec[2])/100), realGatherTime * NeutralLandManager.soldierMinusTimeMax / 100)
        end
    end
    local past = startTime + realGatherTime - now
    local hyperText = "<s 22><c ac0000ff>"..getLang("149006").."<n><c 3d0000ff>"..getLang("149002", " <c 1b7e04ff>"..format_time(realGatherTime).."<c 3d0000ff>").."<n>"..getLang("149003", " <c 1b7e04ff>"..format_time(past))
    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(550,0),true)
    dateLabel:setAnchorPoint(cc.p(0.5,1))
    self.m_descNode:removeAllChildren()
    self.m_descNode:addChild(dateLabel)
end

function NeutralResourceDetailView:onTouchBegan(x, y)
	return true
end

function NeutralResourceDetailView:onTouchMoved(x, y)
end

function NeutralResourceDetailView:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		MyPrint("NeutralResourceDetailView:onTouchEnded touchInside m_touchNode")
		self:call("closeSelf")
	end
end

return NeutralResourceDetailView