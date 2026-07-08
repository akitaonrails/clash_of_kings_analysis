NewResBattleTile = class("NewResBattleTile",function()
        return NewBaseTileLuaInfo:call("create")
    end
)
-- 状态
ActivityNowState = 
{
    nowStateInit = 0, -- 初始
    nowStatePreFight = 1, -- 刷新争夺
    nowStateFight = 2, -- 争夺
    nowStatePreCarry = 3, -- 刷新采集
    nowStateCarry = 4 -- 采集
}
function NewResBattleTile.create( index )
	local ret = NewResBattleTile.new()
	if ret:initView(index) == false then
		ret = nil
	end
	return ret
end

function NewResBattleTile:initView( index )
	MyPrint("NewResBattleTile:initView", index)
    self.cityIndex = index
    self:call("setCityIndex", index)

    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
	if nil == cityInfo then
		return false
	end

	local luaData = cityInfo:call("getLuaData")
	if nil == luaData then
		return false
	end

	WorldController:call("getInstance"):setProperty("m_alertStateFlag", 0)

    -- 刷新数据
    CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE_SINGLE", CCInteger:create(self.cityIndex))

    local function onNodeEvent(event)
        MyPrint("NewResBattleTile:onNodeEvent event is "..tostring(event))
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    self:registerScriptHandler(onNodeEvent)

    self:call("addToParent")
    

    local cmd = require("game.command.WorldDetailCommand"):create(self.cityIndex, cityInfo:getProperty("tileServerId"))
    cmd:send()
    self.m_playerUid = ""

    local isHasRes = false
	if luaData:objectForKey("resInitValue") and luaData:objectForKey("resInitValue"):getValue() > 0 then
		isHasRes = true
	end
    local stage, left = self:getCurStageAndLeftTime()
    local marchInfo = self:getOccupyMarchInfo()
    if nil == marchInfo then
    	if stage == 2 then
    		if isHasRes == false then
    			-- 149647  该秘藏已被抢空了……
    			MyPrint("149647  该秘藏已被抢空了……")
    			CCCommonUtilsForLua:call("flyHint", "", "", getLang("149647"))
    		end
		elseif stage == 1 then
			-- 149645  {0}后开始采集
    			MyPrint("149645  {0}后开始采集")
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("149645", format_time(left)))
		elseif stage == 0 then
			-- 149644  {0}后活动开始
			MyPrint("149644  {0}后活动开始")
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("149644", format_time(left)))
		end
	end


    self:refreshView()
	return true
end

function NewResBattleTile:onEnter(  )
	MyPrint("NewResBattleTile:onEnter")
	 local function onDetailBack( ref )
        MyPrint("onDetailBack")
        if ref then
	        self.m_playerUid = ref:valueForKey("uid"):getCString()
	        MyPrint("self.m_playerUid ", self.m_playerUid)
	    end
    end
    local handler1 = self:registerHandler(onDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "GET_WORLD_DETAIL_CMD_BACK")

end

function NewResBattleTile:onExit(  )
	 CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function NewResBattleTile:getOccupyMarchId(  )
	local marchUuid = ""
    local function func( marchInfo )
        MyPrint("hahahahah ", marchInfo)
        MyPrint("stateType  ", marchInfo:getProperty("stateType"))
        if marchInfo:getProperty("stateType") == MarchStateType.StateOccupy
            and marchInfo:getProperty("endPointIndex") == self.cityIndex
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

function NewResBattleTile:getTowardsMarchId(  )
	local marchUuid = ""
    local function func( marchInfo )
        MyPrint("hahahahah ", marchInfo)
        MyPrint("stateType  ", marchInfo:getProperty("stateType"))
        if marchInfo:getProperty("stateType") == MarchStateType.StateMarch
            and marchInfo:getProperty("endPointIndex") == self.cityIndex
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

function NewResBattleTile:getOccupyMarchInfo(  )
	local marchUuid = self:getOccupyMarchId()
	return WorldController:call("getWorldMarchInfoByUuid", marchUuid)
end

function NewResBattleTile:getCurStageAndLeftTime(  )

	-- NONE_STATE(0),// 活动没开始
 --        WAITING_STATE(1),// 准备阶段
 --        COLLECT_STATE(2),// 采集阶段
	local obj = ActivityController:call("getActObj", "57158")
	if nil == obj then
		return 0, 0
	end
	local endTime = obj:getProperty("endTime")
	local now = GlobalData:call("getWorldTime")
	local left = endTime - now
	left = math.max(0, left)
	return obj.state, left
end

function NewResBattleTile:refreshView(  )
	MyPrint("NewResBattleTile:refreshView")

	local cityInfo = self:call("getCityInfo")
	if nil == cityInfo then
		return 
	end

	local luaData = cityInfo:call("getLuaData")
	if nil == luaData then
		return
	end

	local resId = luaData:valueForKey("t1"):getCString()
	local rwdId = CCCommonUtilsForLua:call("getPropById", resId, "reward")
	GlobalData:call("checkAndRequestRewardData", rwdId)
	local isHasRes = false
	if luaData:objectForKey("resInitValue") and luaData:objectForKey("resInitValue"):getValue() > 0 then
		isHasRes = true
	end

	-- enum PlayerType {
--     PlayerNone = -1
--     ,PlayerSelf
--     ,PlayerAlliance
--     ,PlayerOther
-- };
	
	local playerType = PlayerType.PlayerNone
    local marchInfo = self:getOccupyMarchInfo()
    if marchInfo then
    	playerType = marchInfo:getProperty("ownerType")
    end

    if marchInfo then
    	-- 如果有人
    	if playerType == PlayerType.PlayerSelf then
    		-- 如果是自己
    		self:call("setButtonCount", 2)

    		-- 115331=查看详情
	        self:call("setButtonName", 2, getLang("115331"))
	        self:call("setButtonState", 2, TileButtonState.ButtonInformation)
	        local function callback() self:clickInformation() end
	        self:call("setButtonCallback", 2, cc.CallFunc:create(callback))

	        -- 108725=返回
        	self:call("setButtonName", 3, getLang("108725"))
        	self:call("setButtonState", 3, TileButtonState.ButtonGoHome)
        	local function callback2(  )
        		self:clickGoHome()
        	end
        	self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
        elseif playerType == PlayerType.PlayerOther then
        	-- 有别人就可以攻打
        	self:call("setButtonCount", 3)

        	-- 115331=查看详情
	        self:call("setButtonName", 2, getLang("115331"))
	        self:call("setButtonState", 2, TileButtonState.ButtonInformation)
	        local function callback() self:clickInformation() end
	        self:call("setButtonCallback", 2, cc.CallFunc:create(callback))

	        -- 108723=攻击
	        self:call("setButtonName", 3, getLang("108723"))
	        self:call("setButtonState", 3, TileButtonState.ButtonMarch)
	        local function callback() self:clickMarch() end
	        self:call("setButtonCallback", 3, cc.CallFunc:create(callback))

	       -- 108721=领主详情
	        self:call("setButtonName", 1, getLang("108721"))
	        self:call("setButtonState", 1, TileButtonState.ButtonProfile)
	        local function callback() self:clickProfile() end
	        self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
	    else
	    	self:call("setButtonCount", 2)

	    	-- 115331=查看详情
	        self:call("setButtonName", 2, getLang("115331"))
	        self:call("setButtonState", 2, TileButtonState.ButtonInformation)
	        local function callback() self:clickInformation() end
	        self:call("setButtonCallback", 2, cc.CallFunc:create(callback))

	        -- 108721=领主详情
	        self:call("setButtonName", 3, getLang("108721"))
	        self:call("setButtonState", 3, TileButtonState.ButtonProfile)
	        local function callback() self:clickProfile() end
	        self:call("setButtonCallback", 3, cc.CallFunc:create(callback))
	    end
    else
    	      --   -- 	NONE_STATE(0),// 活动没开始
      --   -- WAITING_STATE(1),// 准备阶段
      --   -- COLLECT_STATE(2),// 采集阶段
    	local stage, left = self:getCurStageAndLeftTime()
    	if stage == 0 then
    		self:call("setButtonCount", 1)

	    	-- 108730=说明
	        self:call("setButtonName", 1, getLang("108730"))
	        self:call("setButtonState", 1, TileButtonState.ButtonInformation)
	        local function callback() self:clickNotice() end
	        self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
		elseif stage == 1 then
			self:call("setButtonCount", 1)

			-- 108730=说明
	        self:call("setButtonName", 1, getLang("108730"))
	        self:call("setButtonState", 1, TileButtonState.ButtonInformation)
	        local function callback() self:clickNotice() end
	        self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
        elseif stage == 2 then
        	if isHasRes then
        		self:call("setButtonCount", 2)

        		-- 108730=说明
		        self:call("setButtonName", 2, getLang("108730"))
		        self:call("setButtonState", 2, TileButtonState.ButtonInformation)
		        local function callback() self:clickNotice() end
		        self:call("setButtonCallback", 2, cc.CallFunc:create(callback))

		        -- // 108720=占领
		        self:call("setButtonName", 3, getLang("108720"))
		        self:call("setButtonState", 3, TileButtonState.ButtonOccupy)
		        local function callback() self:clickOccupy() end
		        self:call("setButtonCallback", 3, cc.CallFunc:create(callback))
		    else
		    	self:call("setButtonCount", 1)

		    	-- 108730=说明
		        self:call("setButtonName", 1, getLang("108730"))
		        self:call("setButtonState", 1, TileButtonState.ButtonInformation)
		        local function callback() self:clickNotice() end
		        self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
		    end
		end
    end
end

-- 详情
function NewResBattleTile:clickInformation(  )
	MyPrint("NewResBattleTile:clickInformation")
	local view = myRequire("game.resBattleNew.NewResBattlePopupView").create(self.cityIndex)
	PopupViewController:call("addPopupView", view)
	self:call("closeThis")
end


-- 撤兵
function NewResBattleTile:clickGoHome(  )
	local uuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
	
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(uuid), "marchId")
	local world = WorldMapView:call("instance")
	if nil == world then
		self:call("closeThis")
		return
	end
	world:call("afterMarchCancel", dict)
	self:call("closeThis")
end

-- 侦查
function NewResBattleTile:clickScout(  )

	local current = WorldController:call("getCurrentMarchCount")
	local max = WorldController:call("getMaxMarchCount")

	if current >= max then
		WorldController:call("showMarchAlert", max)
	end

	local function doScout(  )
		local dic = CCDictionary:create()
		dic:setObject(CCInteger:create(self.cityIndex), "targetIndex")
		dic:setObject(CCInteger:create(0), "haveOwner")
		local world = WorldMapView:call("instance")
		if nil == world then
			return
		end
		world:call("afterMarchDeploy", dic, 1)
	end

	local warningTips = ToolController:call("getBeforeBattleWarning")
	if warningTips ~= "" then
		YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
	else
		doScout()
	end
	self:call("closeThis")
end

-- 攻击
function NewResBattleTile:clickMarch(  )
	local function doMarch(  )
		-- WorldController::getInstance()->m_alertStateFlag
		WorldController:call("getInstance"):setProperty("m_alertStateFlag", 2)
		WorldController:call("openMarchDeploy", self.cityIndex, 0)
	end
	
	local cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
	local cityType = cityInfo:getProperty("cityType")
	local neutralState = ActivityController:call("getInstance"):getProperty("m_neutralState")
	local warningTips = ToolController:call("getBeforeBattleWarning")
	if warningTips ~= "" then
		YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
	else
		doMarch()
	end 
	self:call("closeThis")

end

-- 占领
function NewResBattleTile:clickOccupy(  )
	local uuid1 = WorldController:call("getMyMarchUuidToIndex", self.cityIndex)
	local uuid2 = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
	if uuid1 ~= "" or uuid2 ~= "" then
		-- 153017=只可派遣一队士兵参与该活动。
		CCCommonUtilsForLua:call("flyText", getLang("153017"))
		self:call("closeThis")
		return
	end
	local limit = require("game.resBattleNew.NewResBattleData").minLv
	if FunBuildController:call("getMainCityLv") < limit then
		CCCommonUtilsForLua:call("flyText", getLang("153016", tostring(limit)))
		self:call("closeThis")
		return
	end

	local uuid = self:getTowardsMarchId()
	if uuid ~= "" then
		WorldController:call("getInstance"):setProperty("m_alertStateFlag", 1)
	end
	WorldController:call("openMarchDeploy", self.cityIndex, 0)
	self:call("closeThis")
end

-- 
function NewResBattleTile:clickProfile(  )
	self:call("closeThis")
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("RoleInfoView"), "name")
	dict:setObject(CCString:create(self.m_playerUid), "uid")
	LuaController:call("openPopViewInLua", dict)
end

function NewResBattleTile:clickNotice(  )
	self:call("closeThis")
	myRequire("game.WorldMapView.TipsWithPicView")
	local view = TipsWithPicView:create(WorldGuideType.NewResBattle)
  	PopupViewController:call("addPopupView", view)
  	
end
