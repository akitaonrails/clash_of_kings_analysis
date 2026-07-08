ProtectorTile = class("ProtectorTile",function()
        return NewBaseTileLuaInfo:call("create")
    end
)

function ProtectorTile.create( index )
	local ret = ProtectorTile.new()
	if ret:initView(index) == false then
		ret = nil
	end
	return ret
end

function ProtectorTile:initView( index )
    self.cityIndex = index
    self:call("setCityIndex", index)

    if self:call("initTile", true) == false then
        return false
    end

    -- 刷新数据
    CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE_SINGLE", CCInteger:create(self.cityIndex))

    local function onNodeEvent(event)
        MyPrint("KingdomBuildingTile:onNodeEvent event is "..tostring(event))
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    self:registerScriptHandler(onNodeEvent)

    self:call("addToParent")
    self:refreshView()

	return true
end

function ProtectorTile:onEnter(  )
	
end

function ProtectorTile:onExit(  )
	-- body
end

function ProtectorTile:refreshView(  )
	MyPrint("ProtectorTile:refreshView")

	local cityInfo = self:call("getCityInfo")
	if nil == cityInfo then
		return 
	end

	local luaData = cityInfo:call("getLuaData")
	if nil == luaData then
		return
	end

	local uid = luaData:valueForKey("uid"):getCString()
    local uname = luaData:valueForKey("n"):getCString()
    local pic = luaData:valueForKey("pic"):getCString()
    local allianceId = luaData:valueForKey("a"):getCString()

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")

    MyPrint("myUid", myUid)
    MyPrint("uid", uid)
    if myUid == uid then
    	-- 玩家自己
    	self:call("setButtonCount", 2)

    	-- 115331=查看详情
        self:call("setButtonName", 2, getLang("115331"))
        self:call("setButtonState", 2, TileButtonState.ButtonInformation)
        local function callback() self:clickInformation() end
        self:call("setButtonCallback", 2, cc.CallFunc:create(callback))

        local marchUuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
        if marchUuid == "" then
        	-- 115333=驻守
	        self:call("setButtonName", 3, getLang("115333"))
	        self:call("setButtonState", 3, TileButtonState.ButtonStation)
	        local function callback2() self:clickStation() end
	        self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
        else
        	-- 108725=返回
        	self:call("setButtonName", 3, getLang("108725"))
        	self:call("setButtonState", 3, TileButtonState.ButtonGoHome)
        	local function callback2(  )
        		self:clickGoHome()
        	end
        	self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
        end
    else
    	-- 盟友
    	if myAllianceId == allianceId and allianceId ~= "" then
    		self:call("setButtonCount", 1)

    		-- 115331=查看详情
	        self:call("setButtonName", 1, getLang("115331"))
	        self:call("setButtonState", 1, TileButtonState.ButtonInformation)
	        local function callback() self:clickInformation() end
	        self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
    	else
    		-- 敌人
    		self:call("setButtonCount", 3)

    		-- 108722=侦查
	        self:call("setButtonName", 1, getLang("108722"))
	        self:call("setButtonState", 1, TileButtonState.ButtonScout)
	        local function callback() self:clickScout() end
	        self:call("setButtonCallback", 1, cc.CallFunc:create(callback))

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
	    end
	end

end

-- 详情
function ProtectorTile:clickInformation(  )
	MyPrint("ProtectorTile:clickInformation")
	if 1 == LUA_DEBUG then
		package.loaded["game.protector.ProtectorDetailView"] = nil
	end
	require("game.protector.ProtectorDetailView")
	local view = ProtectorDetailView.create(self.cityIndex)
	PopupViewController:call("addPopupInView", view)
	self:call("closeThis")
end

-- 派兵驻守
function ProtectorTile:clickStation( ... )
	local uuid1 = WorldController:call("getMyMarchUuidToIndex", self.cityIndex)
	local uuid2 = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
	if uuid1 ~= "" or uuid2 ~= "" then
		-- 153017=只可派遣一队士兵参与该活动。
		CCCommonUtilsForLua:call("flyText", getLang("153017"))
		self:call("closeThis")
		return
	end
	WorldController:call("openMarchDeploy", self.cityIndex, 0)
	self:call("closeThis")
end

-- 撤兵
function ProtectorTile:clickGoHome(  )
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
function ProtectorTile:clickScout(  )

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
function ProtectorTile:clickMarch(  )
	local function doMarch(  )
		WorldController:call("openMarchDeploy", self.cityIndex, 0)
	end

	local warningTips = ToolController:call("getBeforeBattleWarning")
	if warningTips ~= "" then
		YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
	else
		doMarch()
	end 
	
	self:call("closeThis")
end
