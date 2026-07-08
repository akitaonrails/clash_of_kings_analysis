----------------------------
-- 逐步替换C++的GlobalData控制类接口
-- 目前已有的是:
-- GlobalDataCtr.getAnalyticID()       取渠道名
-- GlobalDataCtr.getUuid()             取uuid
-- GlobalDataCtr.getRegCountry()       取注册地
-- GlobalDataCtr.getTimeZone()         取时区
-- GlobalDataCtr.getTimeStamp()        取系统时间
-- GlobalDataCtr.getWorldTime()        取带时区的时间
-- GlobalDataCtr.changeTime(time)      转换为时区时间
-- GlobalDataCtr.getTomorrowTime()     取明日0点时间
----------------------------

GlobalDataCtr = {}
GlobalDataCtr.tomorrow_time = 0
GlobalDataCtr.worldTime = 0
GlobalDataCtr.localTime = 0
GlobalDataCtr.timeZone = 0
GlobalDataCtr.moraleBase = 0
GlobalDataCtr.pfList =  nil 
function GlobalDataCtr.initConfigData(dict, dataConfig)
    if dataConfig == nil then
        return
    end
    local morale_base = dataConfig:objectForKey("morale_base")
    if morale_base then
        GlobalDataCtr.moraleBase = dataConfig:valueForKey("morale_base"):intValue()
    end

    local worldAllianceWar =  dataConfig:objectForKey("world_alliancewar")     
    if worldAllianceWar then
        local tbl = dictToLuaTable(worldAllianceWar)
        GlobalDataCtr.world_alliance_war_k1 = tonumber(tbl.k1)
        GlobalDataCtr.world_alliance_war_k2 = tonumber(tbl.k2)
    else 
        GlobalDataCtr.world_alliance_war_k1 = 0
        GlobalDataCtr.world_alliance_war_k2 = 0
    end
end

-------------------- 数据初始化和更新部分 Start --------------------
function GlobalDataCtr.setTomorrowTime(time)
    GlobalDataCtr.tomorrow_time = time
    -- 因时间问题没有弹出时间限制，所以在此添加一个
    DataController.AntiAddictionController:checkState()
end

function GlobalDataCtr.updateWorldTime(dict)
    local tbl = dictToLuaTable(dict)
    GlobalDataCtr.worldTime = tbl.worldTime
    GlobalDataCtr.localTime = os.time()
end
function GlobalDataCtr.setWorldTime(dict)
    local tbl = dictToLuaTable(dict)
    GlobalDataCtr.worldTime = tbl.worldTime
    GlobalDataCtr.timeZone = tbl.timeZone
    GlobalDataCtr.localTime = os.time()
end

local funcitonMap = {
    ["updateWorldTime"] = GlobalDataCtr.updateWorldTime,
    ["setWorldTime"] = GlobalDataCtr.setWorldTime,
}
function GlobalDataCtr.updateFireEvent(key, dict)
    if funcitonMap[key] then
        funcitonMap[key](dict)
    end
end
-------------------- 数据初始化和更新部分 Ended --------------------

function GlobalDataCtr.getMonthCardInfoList()
    local t = GlobalData:call("shared")
    local list = t:toTable("monthCardInfoList")
    return list["monthCardInfoList"]
end

function GlobalDataCtr.getPlayerName()
    local playerInfo = GlobalData:comFunc("getPlayerInfo",0)
    local name =  playerInfo:getProperty("name")
    return name
end

function GlobalDataCtr.getPlayerGold()
    local num = 0
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo ~= nil then
        num = playerInfo:getProperty("gold")
    end

    return num
end



function GlobalDataCtr.setGoldButtonByBullionPaymement(isShow,name)
    if not GlobalDataCtr.isOpenCokPayment()  then
        return  
    end 

    local m_goldNewNode = UIComponent:call("getInstance"):getProperty(name or "m_goldNewNode1")
    if m_goldNewNode then 
        m_goldNewNode:setVisible(isShow)
    end 
	
end 


function GlobalDataCtr.getContentSizeByCokPayment(owner,size,offestY)
    if not GlobalDataCtr.isOpenCokPayment()  then
        return  size
    end

    if size  then 
        return cc.size(size.width, size.height - offestY)
    end 
    
    local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    if owner and owner.isPad then isPad = owner.isPad end
    local isAutoHd = owner.isAutoHd or true

    local conSize =  cc.Director:getInstance():getIFWinSize()
   
    if getIsLowView() then
        conSize = cc.size(640, 1136)
    elseif isPad and isAutoHd then
        if ("PopupBaseView" == typeName or "ArcPopupBaseView" == typeName)
            or (owner.isPadScale == 1 
                or (type(isAutoHd) == "number" and isAutoHd == 1))
            then
            conSize = cc.size(640, 1136)
        else
            conSize = cc.size(640, 852)
        end
    end

   return  conSize
end 

function GlobalDataCtr.LoadLayerByCokPayment(path,view,viewType,winSize,offestY,offestNode)
    if not GlobalDataCtr.isOpenCokPayment()  then
        Drequire(path):create(view, viewType,winSize)
        return 0
    end 

    local  oldWinSize = cc.Director:getInstance():getIFWinSize()
	

	if oldWinSize.height < 1136 then 
		offestY = offestY * (1136/oldWinSize.height)
	end 

    local viewSize = cc.size(winSize.width, winSize.height - offestY)
    Drequire(path):create(view, viewType,viewSize)
     
    if view.ui[offestNode] then
        view.ui[offestNode]:setPositionY(-offestY)
    end 
    return offestY
end 



function GlobalDataCtr.setViewCokPaymentLayerOffestY(rootNode,offestY)
    if not GlobalDataCtr.isOpenCokPayment()  then
        return  0
    end 
   
    local offestY = rootNode:getPositionY() - offestY
	rootNode:setPositionY(offestY)
end 

function GlobalDataCtr.setViewCokPaymentLayerSize(viewSize,offestY)
    if not GlobalDataCtr.isOpenCokPayment()  then
        return  viewSize
    end 
    return   cc.size(viewSize.width, viewSize.height - offestY)
end 
function GlobalDataCtr.setViewCokPaymentNoTittle(rootNode,offsetY)
    if not GlobalDataCtr.isOpenCokPayment()  then
        return  0
    end 

    local size =  rootNode:getContentSize() 
    rootNode:setContentSize(cc.size(size.width, size.height  - offsetY))
    return offsetY
end 

function GlobalDataCtr.setViewCokPaymentNoConsize(isView,isGoods)
    
    if not GlobalDataCtr.isOpenCokPayment()  then
        return  
    end 
    UiCompoentControoller.layer:setBullionPaymentTittleView(isView,isGoods)
end 
function GlobalDataCtr.setViewCokPayment(isView,parmas,isGoods)
    if not GlobalDataCtr.isOpenCokPayment()  then
        return  0
    end 
     
    local isView = isView
    local isGoods = isGoods or  false
    
    
    if isView then 

        local offestY = parmas.offestY or 0
        local rootNode = parmas.rootNode
        local offestNode =  parmas.offestNode or parmas.rootNode
        UiCompoentControoller.layer:setBullionPaymentTittleView(isView,isGoods)
        local size =  rootNode:getContentSize() 
        offestNode:setPositionY(-offestY)
        rootNode:setContentSize(cc.size(size.width, size.height  - offestY))
        return offestY
    else 
        UiCompoentControoller.layer:setBullionPaymentTittleView(isView)
        return 0
    end 
    
    
end 
function GlobalDataCtr.isOpenCokPayment()

    local isBullionPayment = CCCommonUtilsForLua:isFunOpenByKey("cokgold_pay") --开关
      
    if  not ((GlobalDataCtr.getPlayerQiziWhite() == 1)  or isBullionPayment)  then 
        return false 
    end 

    if  not GlobalDataCtr.pfList then 
        local tmp =  CCCommonUtilsForLua:getPropByIdGroup("data_config","cokgold_pay","ban_bf")
        tmpList = string.split(tmp,";")
        GlobalDataCtr.pfList = {}
        for i = 1,#tmpList do
            GlobalDataCtr.pfList[tmpList[i]] = true
        end 
    end 
    
    --排除平台
    local pf  = GlobalDataCtr.getAnalyticID() --平台
    if   GlobalDataCtr.pfList[pf] then
        return false
    end 

    local num = GlobalDataCtr.getPlayerQiziGold() --金条数量
    if tonumber(num) > 0 then
        return true
    end

    local level =  FunBuildController:call("getMainCityLv")
    local tagLevel =  CCCommonUtilsForLua:getPropByIdGroup("data_config","cokgold_pay","mb_level")
    
    if tagLevel == "" then
        tagLevel = 30
    end
    return tonumber(level) >= tonumber(tagLevel) --城堡等级

end 

function GlobalDataCtr.getPlayerQiziWhite()
    local num = 0
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo ~= nil then
        num = playerInfo:getProperty("qiezi_white")
    end

    return num
end

function GlobalDataCtr.getPlayerQiziGold()
    local num = 0
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo ~= nil then
        num = playerInfo:getProperty("qiezi_gold")
    end

    return num
end

function GlobalDataCtr.setPlayerGold(nowGold, isAbsolute)
    local playerInfo = GlobalData:call("getPlayerInfo")
    if isAbsolute == nil then
        isAbsolute = true
    end
    if playerInfo ~= nil then
        if not isAbsolute then
            nowGold = GlobalDataCtr.getPlayerGold()+ tonumber(nowGold)
        end

        playerInfo:setProperty("gold", nowGold)
        CCSafeNotificationCenter:postNotification("city_resources_update")
    end
end

function GlobalDataCtr.getAnalyticID()
    if GlobalDataCtr.analyticID == nil then
        local t = GlobalData:call("shared")
        GlobalDataCtr.analyticID = t:getProperty("analyticID")
    end
    return GlobalDataCtr.analyticID
end

function GlobalDataCtr.getUuid()
    return PlayerInfoController:getUid()
end

function GlobalDataCtr.getRegCountry()
    return PlayerInfoController:getRegCountry()
end

function GlobalDataCtr.getTimeZone()
    return GlobalDataCtr.timeZone
end

function GlobalDataCtr.getTimeStamp()
    return GlobalDataCtr.worldTime + (os.time() - GlobalDataCtr.localTime)
end

function GlobalDataCtr.getWorldTime()
    return GlobalDataCtr.worldTime + (os.time() - GlobalDataCtr.localTime) + GlobalDataCtr.timeZone * 3600
end

-- 返回精确到毫秒的时间戳,单位为秒,包含小数部分
-- 如1757319956.7622
function GlobalDataCtr.getTimeStampWithMicroSeconds()
    return GlobalDataCtr.worldTime + (cc.utils:gettime() - GlobalDataCtr.localTime)
end

function GlobalDataCtr.changeTime(time)
    if time < 0 then
        return 0
    end
    return time + GlobalDataCtr.timeZone * 3600
end

function GlobalDataCtr.getTomorrowTime()
    local tomorrow_time = GlobalDataCtr.tomorrow_time
    local curTime = GlobalDataCtr.getTimeStamp()

    if tomorrow_time > 0 then
        if curTime > tomorrow_time then
            tomorrow_time = tomorrow_time + 86400
        end
    else
        tomorrow_time = curTime - (curTime % 86400) + 86400
    end

    return tomorrow_time
end


function GlobalDataCtr.getCurServerId()
    local id = tonumber(GlobalData:call("getPlayerInfo"):getProperty("currentServerId"))
    return id
end

-- 获取vip等级
function GlobalDataCtr.getPlayerVipLevel()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local SVIPLevel = playerInfo:getProperty("SVIPLevel")
    local vipPoints = playerInfo:getProperty("vipPoints")
    
    local vipLevel = VipUtil:call("getVipLevel", vipPoints) + SVIPLevel
    return vipLevel
end

-- 获取vip结束时间
function GlobalDataCtr.getPlayerVipEndTime()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local vipEndTime = playerInfo:getProperty("vipEndTime")

    return vipEndTime
end

-- 更新资源数据
-- "resource" = {
--     "chip"         = "10000"
--     "diamond"      = "62"
--     "diamondstone" = "0"
--     "dragonFood"   = "0"
--     "dragonGold"   = "0"
--     "food"         = "1134777"
--     "food_bind"    = "60"
--     "granite"      = "0"
--     "iron"         = "2934395"
--     "iron_bind"    = "169828"
--     "limestone"    = "0"
--     "marble"       = "0"
--     "sandstone"    = "0"
--     "silver"       = "589849"
--     "stone"        = "41457"
--     "stone_bind"   = "361242"
--     "wood"         = "46095031"
--     "wood_bind"    = "1159149"
-- }
local resKey = {
    ["food"] = "lFood",
    ["wood"] = "lWood",
    ["stone"] = "lStone",
    ["iron"] = "lIron",
}
function GlobalDataCtr.updateResourceInfo(resouorce)
    if not resouorce or table_is_empty(resouorce) then
        return
    end
    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    for key, value in pairs(resKey) do
        if resouorce[key] then
            resourceInfo:setProperty(value, tonumber(resouorce[key]))
        end

        if resouorce[key.."_bind"] then
            resourceInfo:setProperty(value.."_bind", tonumber(resouorce[key.."_bind"]))
        end
    end
    CCSafeNotificationCenter:call("postNotification", MSG_CITY_RESOURCES_UPDATE)
end

function GlobalDataCtr.getMainCityLevel()
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv == 30 then
        mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    end
    return mainCityLv
end

--@description:判断当前是否为怀旧服 
--@param : nil
--@return: bool
function GlobalDataCtr.checkIsGreenServer()
    GlobalDataCtr.isGreenServer = GlobalData:call('checkIsGreenServer')
    return GlobalDataCtr.isGreenServer
end

function GlobalDataCtr.getGreenServerCache(  )
    return CCUserDefault:sharedUserDefault():getBoolForKey(SHARED_USERDEFAULT_IS_GREEN_SERVER, false)
end

--@description:维护怀旧服本地记录值 
--@param : bool
--@return: nil
function GlobalDataCtr.setGreenServerCache(isGreenServer)
    if nil == isGreenServer then
        isGreenServer = false
    end
    GlobalData:call('setGreenServerCache', isGreenServer)
    GlobalDataCtr.isGreenServer = isGreenServer
end

--@description:判断当前是否为回归服
--@param : nil
--@return: bool
function GlobalDataCtr.checkIsRegressionServer()
    if GlobalDataCtr.inRegressionServer == nil then 
        return false
    end
    return GlobalDataCtr.inRegressionServer
end

--@description:维护回归服本地记录值 
--@param : bool
--@return: nil
function GlobalDataCtr.setRegressionServerCache(inRegressionServer)
    GlobalDataCtr.inRegressionServer = inRegressionServer
end

--@description: 玩家账号是否已绑定第三方平台
--@param : nil
--@return: bool
function GlobalDataCtr.isAccountBind()
    local res = false
	local FB_USERID = "facebookUserID"
	local FB_USERNAME =	"FaceBook_Name"
	local GP_USERID = "googlePlayID"
	local GP_USERNAME = "googlePlayName"

	local m_facebookUid = CCUserDefault:sharedUserDefault():getStringForKey(FB_USERID, "")
	local m_facebookName = CCUserDefault:sharedUserDefault():getStringForKey(FB_USERNAME,"")
	local m_googleplayId = CCUserDefault:sharedUserDefault():getStringForKey(GP_USERID,"")
	local m_googleplayName = CCUserDefault:sharedUserDefault():getStringForKey(GP_USERNAME,"")

	local isBind = false
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local platFormBindInfo = playerInfo:toTable("m_platFormBindInfo")
	platFormBindInfo = platFormBindInfo["m_platFormBindInfo"]

	local bindId = ""
	local bindPf = ""
	for k,v in pairs(platFormBindInfo or {}) do
		bindPf = v:getProperty("bindPf")
		bindId = v:getProperty("bindId")
		if bindId ~= "" and bindPf ~= "" then
			isBind = true
			break
		end
	end
	
	if m_facebookUid == "" and m_facebookName == "" and m_googleplayId == "" and m_googleplayName == "" and not isBind then
		res = false
	else
		res = true
	end
	return res
end

-- 是否怀旧版Google包
function GlobalDataCtr.isGoogleGreen()
    if nil == GlobalDataCtr._isGoogleGreen then
        GlobalDataCtr._isGoogleGreen = GlobalData:call("shared"):call("isGoogleGreen")
    end
    return GlobalDataCtr._isGoogleGreen
end

function GlobalDataCtr.purge(  )
    GlobalDataCtr.isGreenServer = nil
end