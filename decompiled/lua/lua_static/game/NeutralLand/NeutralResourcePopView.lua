NeutralResourcePopView = class("NeutralResourcePopView", function()
        return PopupBaseView:create()
    end
)
NeutralResourcePopView.__index = NeutralResourcePopView
local WorldDetailCommand = require("game.command.WorldDetailCommand")
------------------------------------------ NeutralResourcePopView Start --------------------------------------------
function NeutralResourcePopView:create(cityIndex)
	local view = NeutralResourcePopView.new()
	if view:initView(cityIndex) == false then
		return nil
	end
  	return view
end

function NeutralResourcePopView:initView(cityIndex)
	if self:init(true, 0) == false then
		MyPrint("NeutralResourcePopView init error")
    	return false
	end

	self:setHDPanelFlag(true)

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/NeutralResourcePopView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("NeutralResourcePopView loadccb error")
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

        MyPrint("NeutralResourcePopView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

	self.cityIndex = cityIndex
    self.m_occupyBeginTime = nil
	self:refreshView()
    return true
end

function NeutralResourcePopView:refreshView()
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

    local hyperText = "<s 22><c ac0000ff>"..getLang("149006").."<n><c 3d0000ff>"..getLang("149002", " <c 1b7e04ff>"..format_time(self.gatherTime).."<c 3d0000ff>")
    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(550,0),true)
    dateLabel:setAnchorPoint(cc.p(0.5,1))
    self.m_descNode:removeAllChildren()
    self.m_descNode:addChild(dateLabel)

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
    dump(NeutralLandManager, "dump NeutralLandManager")
    hyperText = "<s 20><c 3d0000ff>"..getLang("149005", "<c fffbdbff>"..CC_CMDITOA(NeutralLandManager.m_curLoad), CC_CMDITOA(totalLoad))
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

function NeutralResourcePopView:refreshOccupyTime(ref)
    if ref == nil then
        MyPrint("NeutralResourcePopView:refreshOccupyTime ref is nil")
        return
    end

    ref = dictToLuaTable(ref)
    if ref == nil then
        return
    end

    if ref.occupybegintime ~= nil then
        self.m_occupyBeginTime = tonumber(ref.occupybegintime) / 1000
    end
end

function NeutralResourcePopView:onEnter()
    local function onHandleRefresh( ref )
        MyPrint("NeutralResourcePopView:onHandleRefresh")
        self:refreshOccupyTime(ref)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onHandleRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "GET_WORLD_DETAIL_CMD_BACK")
    MyPrint("NeutralResourcePopView:onEnter registerScriptObserver")

    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function NeutralResourcePopView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    local scheduler = cc.Director:getInstance():getScheduler()
    if self.entry ~= nil and scheduler ~= nil then
        scheduler:unscheduleScriptEntry(self.entry)
    end
end

function NeutralResourcePopView:setTime()
    MyPrint("NeutralResourcePopView:setTime")
    if self.m_occupyBeginTime == nil then
        MyPrint("NeutralResourcePopView:setTime m_occupyBeginTime is nil")
        return
    end

    local now = LuaController:call("getTimeStamp")
    local startTime = self.m_occupyBeginTime
    MyPrint("NeutralResourcePopView:setTime now is "..tostring(now))
    MyPrint("NeutralResourcePopView:setTime startTime is "..tostring(startTime))
    local past = now - startTime
    local hyperText = "<s 22><c ac0000ff>"..getLang("149006").."<n><c 3d0000ff>"..getLang("149002", " <c 1b7e04ff>"..format_time(self.gatherTime).."<c 3d0000ff>").."<n>"..getLang("149003", " <c 1b7e04ff>"..format_time(past))
    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(550,0),true)
    dateLabel:setAnchorPoint(cc.p(0.5,1))
    self.m_descNode:removeAllChildren()
    self.m_descNode:addChild(dateLabel)
end

function NeutralResourcePopView:onTouchBegan(x, y)
	return true
end

function NeutralResourcePopView:onTouchMoved(x, y)
end

function NeutralResourcePopView:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		MyPrint("NeutralResourcePopView:onTouchEnded touchInside m_touchNode")
		self:call("closeSelf")
	end
end

return NeutralResourcePopView







