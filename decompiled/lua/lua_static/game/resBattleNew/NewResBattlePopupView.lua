local NewResBattlePopupView = class("NewResBattlePopupView", function (  )
	return PopupBaseView:call("create")
end)
local NewResBattlePopupResCell = class("NewResBattlePopupResCell", function (  )
	return cc.Node:create()
end)
local NewResBattlePopupSoldierCell = class("NewResBattlePopupSoldierCell", function (  )
	return cc.Node:create()
end)
local ResBattleMarchGetCmd = class("ResBattleMarchGetCmd", LuaCommandBase)

function ResBattleMarchGetCmd.create(index)
    MyPrint("ResBattleMarchGetCmd.create ", index)
  local ret = ResBattleMarchGetCmd.new()
  ret:initWithName("newResourcebattle.get.march")
  ret:putParam("pointId", CCInteger:create(index))
  return ret
end

function ResBattleMarchGetCmd:handleReceive( dict )
    MyPrint("ResBattleMarchGetCmd:handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "newResourcebattle.get.march" then
        return false
    end
    
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        MyPrint("ResBattleMarchGetCmd:handleReceive ... errorCode .. " .. errorCode)
        return true
    end

    CCSafeNotificationCenter:call("postNotification", "msg_res_battle_march_detail_back", params)

    return true
end

function NewResBattlePopupView:ctor( index )
	self.m_index = index
end

function NewResBattlePopupView.create( index )
	local ret = NewResBattlePopupView.new(index)
	if ret:initSelf() == false then
		ret = nil
	end
	return ret
end

function NewResBattlePopupView:getCityInfo(  )
	if nil == self.m_index then
		return nil
	end
	return WorldController:call("getCityInfoByIndex", self.m_index)
end

function NewResBattlePopupView:getRwdId(  )
    MyPrint("NewResBattlePopupView:getRwdId", self.resId)
	return CCCommonUtilsForLua:call("getPropById", self.resId, "reward")	
end

function NewResBattlePopupView:initSelf(  )
	-- body
	MyPrint("NewResBattlePopupView:initView")
	self:init(true, 0)
	self:setHDPanelFlag(true)
    CCLoadSprite:call("loadDynamicResourceByName", "activity_res")
    self:setContentSize(cc.Director:getInstance():getIFWinSize())
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ResourceBattlePopViewNew"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)


    local index = self.m_index


	local info = self:getCityInfo()
	if nil == info then
        MyPrint("cityInfo null !!!")
		return false
	end
	local dic = info:call("getLuaData")
    if nil == dic then
        return false
    end
    self.resId = dic:valueForKey("t1"):getCString()
    self.isHasRes = dic:objectForKey("resInitValue"):getValue() > 0

    local marchUuid = self:getOccupyMarchId()

    if marchUuid ~= "" then
        -- 请求部队详情
        -- local MarchCmd = require("game.command.WorldMarchDetailUpdateCommand")
        -- local cmd = MarchCmd:create(marchUuid)
        -- cmd:putParam("uid",CCString:create(uid))
        local cmd = ResBattleMarchGetCmd.create(index)
        cmd:send()
    end

    self.soldierData = {}

    local view = cc.ScrollView:create()
    view:setViewSize(self.m_listNode:getContentSize())
    view:setContentSize(self.m_listNode:getContentSize())
    view:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - view:getContentSize().height))
    view:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_listNode:addChild(view)
    self.scrollView = view

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)


    self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

    local rwdId = self:getRwdId()
    MyPrint("ijijij ", rwdId)
    GlobalData:call("checkAndRequestRewardData", rwdId)

    self.mountNode = cc.Node:create()
    self.scrollView:addChild(self.mountNode)
    self.mountNode:setPositionX(0)

    self.marchNode = cc.Node:create()
    self.scrollView:addChild(self.marchNode)
    self.marchNode:setPositionX(0)


-- enum PlayerType {
--     PlayerNone = -1
--     ,PlayerSelf
--     ,PlayerAlliance
--     ,PlayerOther
-- };
    -- 149637 抢占
    -- 108660=提前撤退
    local playerType = self:getPlayerType()
    if playerType == 0 then
    	self.m_btn:setVisible(true)
    	CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("108660"))
	elseif playerType == 2 or playerType == -1 then
		self.m_btn:setVisible(true)
		CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("149637"))
	else
		self.m_btn:setVisible(false)
	end

	-- 153000=当前倍数:
	self.m_para1Label:setString(getLang("153000"))
	local multi = CCCommonUtilsForLua:call("getPropById", self.resId, "multi")
	self.m_nowMultiLabel:setString("×" .. multi)
	self.m_nowMultiLabel:setPositionX(self.m_para1Label:getPositionX() + self.m_para1Label:getContentSize().width)

	-- 149635	采集完成后，您将会有几率获得以下物品：
	self.m_para2Label:setString(getLang("149635"))

	self.m_titleLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", self.resId, "name")))
	-- Vec2 pos = WorldController::getPointByIndex(m_index);
    -- string str = "(";
    -- str.append(CC_ITOA(pos.x)).append(",").append(CC_ITOA(pos.y)).append(")");
	local pos = WorldController:call("getPointByIndex", self.m_index)
	local str = "(" .. tostring(pos.x) .. "," .. tostring(pos.y) .. ")"
	self.m_posLabel:setString(str)

    local picStr = "goodsResBg.png"
    local under = CCLoadSprite:call("createSprite", picStr)
    under:setAnchorPoint(cc.p(0.5, 0.5))
    under:setPosition(cc.p(0, -10))
    self.m_picNode:addChild(under)

    local iconstr = CCCommonUtilsForLua:call("getPropById", self.resId, "icon") .. ".png"
    local icon = CCLoadSprite:call("createSprite", iconstr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
    icon:setPosition(cc.p(122, 110))
    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 66, true)
    under:addChild(icon)

    CCCommonUtilsForLua:call("setSpriteMaxSize", under, 220, true)

	-- local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getPropById", self.resId, "pic") .. ".png")
	-- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 160, true)
	-- self.m_picNode:addChild(spr)

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.m_mainNode:setScale(2)
    end

	return true
end

local t = 
{
    [0] = RewardTypeConfig.R_WOOD,
    [1] = RewardTypeConfig.R_STONE,
    [2] = RewardTypeConfig.R_IRON,
    [3] = RewardTypeConfig.R_FOOD,
}

function NewResBattlePopupView:refreshScrollView(  )
	
	self.mountNode:removeAllChildren()
	self.marchNode:removeAllChildren()

	local cury = 0
    local data = {}

    local resource = CCCommonUtilsForLua:call("getPropById", self.resId, "resource")
    MyPrint("resource", resource)
    if resource ~= "" then
        resource = string.split(resource, "|")
        for i=1,#resource do
            local v = resource[i]
            v = string.split(v, ";")
            if #v == 2 and tonumber(v[1]) <= 3 then
                local tdata = {}
                tdata.type = t[tonumber(v[1])]
                tdata.value = v[2]
                data[#data + 1] = tdata
            end
        end
    end
    dump(data, "data")

	local tdata = GlobalData:call("getCachedRewardData", self:getRwdId())
    MyPrint("hahahahahdfefe ", self:getRwdId())
	tdata = arrayToLuaTable(tdata)
    for i=1,#tdata do
        data[#data + 1] = tdata[i]
    end
	for i=1,#data do
		local cell = NewResBattlePopupResCell.new(data[i], self.resId)
		self.mountNode:addChild(cell)
		cell:setPositionX(38)
		cell:setPositionY(-10 - 51 * (i - 1) - 26)
	end
    local count = #data
	if count > 0 then
		local spr = CCLoadSprite:call("createScale9Sprite", "bg_grey.png")
		spr:setAnchorPoint(cc.p(0, 1))
		spr:setContentSize(cc.size(self.m_listNode:getContentSize().width, count * 51 + 20))
		spr:setPreferredSize(cc.size(self.m_listNode:getContentSize().width, count * 51 + 20))
		spr:setPosition(cc.p(0, 0))
		self.mountNode:addChild(spr, -1)
	end
	cury = cury - (20 + count * 51)

	local curMarchY = -5
	local total = 0
	for i=1,#self.soldierData do
		local tdata = self.soldierData[i]
		if tdata.type == "soldier" then
			total = total + tonumber(tdata.count)
		end
	end
	-- 108638=士兵总数
	local str = getLang("108638") .. CC_CMDITOA(total)
	local label = cc.Label:create()
	label:setString(str)
    label:setSystemFontSize(24)
    label:setColor(cc.c3b(254, 215, 158))
    label:setDimensions(518, 0)
    label:setAnchorPoint(cc.p(0.5, 0.5))
    label:setPosition(cc.p(self.m_listNode:getContentSize().width * 0.5, curMarchY - 18))
    label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    label:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    self.marchNode:addChild(label)

    local spr = CCLoadSprite:call("createScale9Sprite", "mail_zibg.png")
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    spr:setContentSize(cc.size(self.m_listNode:getContentSize().width - 10, 36))
    spr:setPreferredSize(cc.size(self.m_listNode:getContentSize().width - 10, 36))
    spr:setPosition(label:getPosition())
    self.marchNode:addChild(spr, -1)

    curMarchY = curMarchY - 46

    for i=1,#self.soldierData do
    	local tdata = self.soldierData[i]
    	local cell = NewResBattlePopupSoldierCell.new(tdata)
    	self.marchNode:addChild(cell)
    	cell:setPositionY(curMarchY)
    	if (i - 1) % 2 == 0 then
    		cell:setPositionX(30)
    	else
    		cell:setPositionX(self.m_listNode:getContentSize().width * 0.5 + 30)
    	end
    	if (i - 1) % 2 == 1 or i == #self.soldierData then
    		curMarchY = curMarchY - 97
    	end
    end

    if math.abs(curMarchY) > 50 then
    	local bg = CCLoadSprite:call("createScale9Sprite", "bg_grey.png")
    	bg:setPreferredSize(cc.size(self.m_listNode:getContentSize().width, math.abs(curMarchY)))
    	bg:setContentSize(cc.size(self.m_listNode:getContentSize().width, math.abs(curMarchY)))
    	bg:setAnchorPoint(cc.p(0, 1))
    	self.marchNode:addChild(bg, -2)
    end

    cury = cury - math.abs(curMarchY)
    self.mountNode:setPositionY(math.abs(cury))
    self.marchNode:setPositionY(math.abs(curMarchY))

    self.scrollView:setContentSize(cc.size(self.m_listNode:getContentSize().width, math.abs(cury)))
    self.scrollView:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - math.abs(cury)))
end

function NewResBattlePopupView:getOccupyMarchId(  )
	local marchUuid = ""
    local function func( marchInfo )
        MyPrint("hahahahah ", marchInfo)
        MyPrint("stateType  ", marchInfo:getProperty("stateType"))
        if marchInfo:getProperty("stateType") == MarchStateType.StateOccupy
            and marchInfo:getProperty("endPointIndex") == self.m_index
            then
            marchUuid = marchInfo:getProperty("uuid")
            return false
        end

        return true
    end
    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)
    return marchUuid
end

function NewResBattlePopupView:getOccupyMarchInfo(  )
	local marchUuid = self:getOccupyMarchId()
	return WorldController:call("getWorldMarchInfoByUuid", marchUuid)
end

-- enum PlayerType {
--     PlayerNone = -1
--     ,PlayerSelf
--     ,PlayerAlliance
--     ,PlayerOther
-- };

function NewResBattlePopupView:getPlayerType(  )
	local info = self:getOccupyMarchInfo()
	if nil == info then
		return -1
	end
	return info:getProperty("ownerType")
end

function NewResBattlePopupView:onEnter(  )
	self:refreshScrollView()
	local function onGetMarchDataBack( ref )
        MyPrint("onGetMarchDataBack", ref)
        if nil == ref then
        	return
        end
        self.soldierData = {}
        if ref:objectForKey("petDragon") then
        	local petDragon = ref:objectForKey("petDragon")
        	local itemId = petDragon:valueForKey("itemId"):getCString()
        	if  "" ~= itemId then
        		local data = {}
        		local intimacy = petDragon:valueForKey("friendShip"):intValue()
        		data.itemId = tostring(itemId)
        		data.friendShip = intimacy
        		data.type = "dragon"
        		self.soldierData[#self.soldierData + 1] = data
        	end
        end
        if isFunOpenByKey('formation_train') and ref:objectForKey("formationTrain") then
            local formationTrain = ref:valueForKey("formationTrain"):intValue()
            local data = {}
            data.itemId = formationTrain
            data.type = "formation"
            self.soldierData[#self.soldierData + 1] = data
        elseif ref:objectForKey("aormationId") and CCCommonUtilsForLua:isFunOpenByKey("aormation_new") then
            local aormationId = ref:valueForKey("aormationId"):getCString()
            if aormationId ~= "" then
                local data = {}
                data.itemId = aormationId
                data.type = "aormation"
                self.soldierData[#self.soldierData + 1] = data
            end
        
        end
        if  BattleBookCtl.getInstance():isWearZhenFaOpen() and ref:objectForKey("battleBookUuid") then
            local battleBookUuid = ref:valueForKey("battleBookUuid"):getCString()
            if battleBookUuid ~= "" then
                local data = {}
                data.itemId = battleBookUuid
                data.type = "battleBookUuid"
                self.soldierData[#self.soldierData + 1] = data
            end
        end
        local arr = ref:objectForKey("soldiers")
        arr = arrayToLuaTable(arr)
        for i=1,#arr do
        	local tdata = arr[i]
        	local num = tonumber(tdata.count)
        	local armyId = tostring(tdata.armyId)
        	local data = {}
        	data.count = tostring(num)
        	data.armyId = armyId
        	data.type = "soldier"
        	self.soldierData[#self.soldierData + 1] = data
        end
        self:refreshScrollView()
    end
    local handler1 = self:registerHandler(onGetMarchDataBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_res_battle_march_detail_back")

    local function onGetRwdBack( ref )
        self:refreshScrollView()    
    end
    local handler1 = self:registerHandler(onGetRwdBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")

    self:onEnterFrame()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        self:onEnterFrame()
    end, 1.0, false))
end

function NewResBattlePopupView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)

    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_res_battle_march_detail_back")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")

end

function NewResBattlePopupView:onHelpBtnClick()
    local pf = cc.Application:getInstance():getTargetPlatform()
    if (pf ~= cc.PLATFORM_OS_IPHONE and pf ~= cc.PLATFORM_OS_IPAD) then
         GlobalData:call("shared"):setProperty("isBind", true)
    end
    FaqHelper:call("showSingleFAQ", "45263")
end

function NewResBattlePopupView:onEnterFrame(  )
	local info = self:getOccupyMarchInfo()
	-- 149636	占领剩余时间：
	if nil == info then
		self.m_para0Label:setString(getLang("149636") .. "00:00:00")
	else
		local now = GlobalData:call("getTimeStamp")
		local endTime = info:getProperty("occupyEndTime") / 1000
		local left = endTime - now
		left = math.max(0, left)
		self.m_para0Label:setString(getLang("149636") .. format_time(left))
	end
end


function NewResBattlePopupView:onClickBtn(  )
	-- enum PlayerType {
--     PlayerNone = -1
--     ,PlayerSelf
--     ,PlayerAlliance
--     ,PlayerOther
-- };
	local playerType = self:getPlayerType()
    if playerType == 0 then
    	local fun = function (  )
    		local uuid = self:getOccupyMarchId()
    		local dic = CCDictionary:create()
    		dic:setObject(CCString:create(uuid), "marchId")
    		WorldMapView:call("instance"):call("afterMarchCancel", dic)
            self:call("closeSelf")
    	end
        local dialog = YesNoDialog:call("show", _lang("153018"), cc.CallFunc:create(fun))
        if (dialog ~= nil) then
        	dialog:call("showCancelButton")
        	dialog:call("setNoButtonTitle", getLang("cancel_btn_label"))
        end
	elseif playerType == 2 or playerType == -1 then
		
		local minLv = require("game.resBattleNew.NewResBattleData").minLv or 0
        local curLv = FunBuildController:call("getMainCityLv")
        if curLv < minLv then
            -- // 153016    您的城堡等级不够，请升级城堡到10级参与此活动
            CCCommonUtilsForLua:call("flyText", getLang("153016", tostring(minLv)))
            return
        end

        local warningTips = ToolController:call("getBeforeBattleWarning")
        local fun = function (  )
            self:call("closeSelf")
            WorldController:call("openMarchDeploy", self.m_index, 1)
        end
        if warningTips == "" then
            fun()
        else
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(fun))
        end
	end
end

function NewResBattlePopupView:onClickCloseBtn(  )
	self:call("closeSelf")
end

function NewResBattlePopupView:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x, y) == false then
		return true
	end

	return false
end

function NewResBattlePopupView:onTouchEnded( x, y )
	if isTouchInside(self.m_touchNode, x, y) then
		return
	end
	self:call("closeSelf")
end

function NewResBattlePopupResCell:ctor( data, resId )
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ResourceBattlePopToolCellNew.ccbi"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        MyPrint("node == nil")
        return false
    end
    self:addChild(node)
    local multi = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "multi"))
    data.type = tonumber(data.type)
    if data.type == 7 or data.type == 14 then
        local value = data.value
        local itemId = tonumber(value.id)
        local num = tonumber(value.num)
        local color = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "color"))
        local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", color))
        CCCommonUtilsForLua:call("setSpriteMaxSize", iconBg, 50, true)
        self.m_iconNode:addChild(iconBg)

        local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getIcon", tostring(itemId), CCLoadSpriteType.CCLoadSpriteType_GOODS))
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 45, true)
        self.m_iconNode:addChild(spr)

        self.m_nameLabel:setString(CCCommonUtilsForLua:call("getNameById", tostring(itemId)))
        self.m_nameLabel:setColor(cc.c3b(255, 229, 109))

        -- num = num * multi
        self.m_numLabel:setString("×" .. CC_CMDITOA(num))
    else
        local name = RewardController:call("getNameByType", data.type)
        self.m_nameLabel:setString(name)
        self.m_nameLabel:setColor(cc.c3b(255, 229, 109))

        local picstr = RewardController:call("getPicByType", data.type)
        local spr =CCLoadSprite:call("createSprite", picstr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 45, true)
        self.m_iconNode:addChild(spr)

        local num = tonumber(data.value)
        -- num = num * multi
        self.m_numLabel:setString("×" .. CC_CMDITOA(num))
    end
end

function NewResBattlePopupSoldierCell:ctor( data )
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ResourceBattlePopCellNew.ccbi"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        MyPrint("node == nil")
        return false
    end
    self:addChild(node)

    if data.type == "soldier" then
        local armyId = data.armyId
        local name = getLang(CCCommonUtilsForLua:call("getPropById", armyId, "name"))
        self.m_nameLabel:setString(name)
        self.m_numLabel:setString(CC_CMDITOA(data.count))
        local armyInfo = GlobalData:call("getArmyInfoById", armyId)
        if nil ~= armyInfo then
            local picName = armyInfo:call("getHeadIcon")
            local star = ArmyController:call("getStarlvById", armyId)
            local pic = SoldierIconCell:call("create", picName, 90, armyId, true, star)
            self.m_iconNode:addChild(pic)
            local num = tonumber(CCCommonUtilsForLua:call("getPropById", armyId, "level"))
            local pic1 = CCCommonUtilsForLua:call("getRomanSprite", num)
            self.m_levelNode:addChild(pic1)
        end
    elseif data.type == "dragon" then
        local dragonId = data.itemId
        local baseId = CCCommonUtilsForLua:call("getPropById", dragonId, "base_id")
        local name = getLang(CCCommonUtilsForLua:call("getPropById", baseId, "name"))
        self.m_nameLabel:setString(name)
        local intimacy = tonumber(data.friendShip)
        local intimacyTotal = tonumber(CCCommonUtilsForLua:call("getPropById", dragonId, "friendship"))
        local per = 0
        if intimacyTotal and intimacyTotal > 0 then
            per = intimacy * 100 / intimacyTotal
        end
        local perStr = CC_ITOA(per) .. "%"
        self.m_numLabel:setString(getLang("164330", perStr))

        local levelLabel = cc.Label:create()
        local lvStr = "Lv." .. CCCommonUtilsForLua:call("getPropById", dragonId, "level")
        levelLabel:setString(lvStr)
        levelLabel:setSystemFontSize(18)
        levelLabel:setColor(cc.c3b(77, 37, 0))
        levelLabel:setAnchorPoint(cc.p(0.5, 0.5))
        self.m_levelNode:addChild(levelLabel)

        local pic = CCCommonUtilsForLua:call("getPropById", baseId, "head_icon") .. ".png"
        local spr = CCLoadSprite:call("createSprite", pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
        self.m_iconNode:addChild(spr)
    elseif data.type == "aormation" then
        local aormationId = data.itemId
        local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "Aormation_info", aormationId, "name"))
        self.m_nameLabel:setString(name)
        self.m_numLabel:setString("")
        self.m_levelNode:removeAllChildren()
        self.m_iconNode:removeAllChildren()
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("icon_battle_book.png")
        if not sf then
            CCLoadSprite:doResourceByCommonIndex(7, true)
        end
        local spr = CCLoadSprite:call("createSprite", "icon_battle_book.png")            
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)        
        self.m_iconNode:addChild(spr)
    elseif data.type == 'formation' then
        local formationTrain = data.itemId
        local name = getLang('9711884')--9711884=阵法
        self.m_nameLabel:setString(name)
        self.m_numLabel:setString("")
        self.m_levelNode:removeAllChildren()
        self.m_iconNode:removeAllChildren()
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("icon_battle_book.png")
        if not sf then
            CCLoadSprite:doResourceByCommonIndex(7, true)
        end
        local spr = CCLoadSprite:call("createSprite", "icon_battle_book.png")            
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)        
        self.m_iconNode:addChild(spr)
    elseif data.type == 'battleBookUuid' then
        local formationTrain = data.itemId
        self.m_numLabel:setString("")
        self.m_levelNode:removeAllChildren()
        self.m_iconNode:removeAllChildren()
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("set_book_name_pic"), "action")
        dict:setObject(CCString:create(data.itemId), "battleBookUuid")
        dict:setObject(self.m_iconNode, "bookNode")
        BattleBookCtl.getInstance():todoBattleBook(dict)
        self.m_nameLabel:setString(dict:objectForKey("bookName"):getCString())
    end
    
end

return NewResBattlePopupView
