local ArmsDrillController = class("ArmsDrillController")
local _instance = nil
function ArmsDrillController.getInstance()
	if _instance == nil then
		_instance = ArmsDrillController.new()
	end
	return _instance
end

function ArmsDrillController:ctor()
	self.activityId = "57735"
    self.m_lastState = -1
end

-- 必须实现的函数，按钮显示
function ArmsDrillController:checkOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("festival_11thAnnivesary_a") and ActivityController.getInstance():isActivityOpenWithTime(self.activityId) then
        return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function ArmsDrillController:getTipsCount()
    if not self.m_boxCount then
        self.m_boxCount = {
            num = 0
        }
        self:reqActivityInfor()
    end
    return self.m_boxCount.num
end

-- 必须实现的函数，创建对应页面
function ArmsDrillController:createView(viewSize)
    local view = Drequire("game.anniversary11.ArmsDrill.ArmsDrillView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function ArmsDrillController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function ArmsDrillController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11ArmsDrill_face")
    local icon = "anni11NA_ArmsDrill_icon.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function ArmsDrillController:getEffectBgAction()
    local str = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "bgEffectAction")
    return str == "1"
end

function ArmsDrillController:reqActivityInfor()
    utils.requestServer( 'festival_main.data', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl )
        self.m_activityData = tbl
        self.m_costItemId = tbl.needItemId
        self.m_lastState = tbl.state
        self:updataBox()
        CCSafeNotificationCenter:postNotification("ArmsDrillController_reqActivityInfor_callback")
    end )
end

function ArmsDrillController:reqAllianceSupport()
    utils.requestServer( 'festival_main.data2', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl )
        self.m_allianceSupportData = tbl
        self:updataBox()
        CCSafeNotificationCenter:postNotification("ArmsDrillController_reqAllianceSupport_callback")
    end )
end

function ArmsDrillController:reqRankInfo(page)
    utils.requestServer( 'festival_main.rank_info', 
        {{"activityId", CCString:create(self.activityId)}, {"page", CCInteger:create(page)}}, nil, function ( tbl )
        self.m_rankInfo = tbl.allRankInfo[1]
        CCSafeNotificationCenter:postNotification("ArmsDrillController_reqRankInfo_callback")
    end )
end

function ArmsDrillController:reqGetAllianceSupport(uid)
    local param = {{"activityId", CCString:create(self.activityId)}}
    if uid then
        table.insert(param, {"uid", CCString:create(uid)})
    end
    utils.requestServer( 'festival_main.reward2', param, nil, function ( tbl )
        self.m_allianceSupportData = tbl
        self:addAllianceSupportReward(tbl)
        self:updataBox()
        CCSafeNotificationCenter:postNotification("ArmsDrillController_reqGetAllianceSupport_callback")
    end )
end

function ArmsDrillController:isCanGetAllianceHelp()
    if not self.m_allianceSupportData then
        return false
    end
    return tonumber(self.m_allianceSupportData.getTimes) < tonumber(self.m_allianceSupportData.limitTimes)
end

function ArmsDrillController:addAllianceSupportReward(tbl)
    local array = CCArray:create()
    local arrdic = CCDictionary:create()
    local value = CCDictionary:create()
    value:setObject(CCString:create(tbl.goodsObj.itemId), "id")
    value:setObject(CCString:create(tbl.goodsObj.addNum), "num")
    arrdic:setObject(CCString:create("7"), "type")
    value = tolua.cast(value, "cc.Ref")
    arrdic:setObject(value, "value")
    arrdic = tolua.cast(arrdic, "cc.Ref")
    array:addObject(arrdic)    
    PortActController:call("flyReward", array, true)
    RewardController:call("retReward", array)
end

function ArmsDrillController:reqAttack()
    utils.requestServer( 
        'festival_main.play', 
        {{"activityId", CCString:create(self.activityId)}}, 
        nil, 
        function ( tbl )
            self.m_activityData = tbl
            self:updataBox()
            local rwdArr = luaToArray(tbl.rewardArr)    
		    RewardController:call("retReward", rwdArr)
            CCSafeNotificationCenter:postNotification("ArmsDrillController_reqAttack_callback", CCBool:create(true))
        end, 
        nil, 
        function ( tbl )
            CCSafeNotificationCenter:postNotification("ArmsDrillController_reqAttack_callback", CCBool:create(false))
        end, 
        function ( tbl )
            CCSafeNotificationCenter:postNotification("ArmsDrillController_reqAttack_callback", CCBool:create(false))
        end) 
end

function ArmsDrillController:getCostNum()
    if self.m_costItemId == nil then return 0 end
    local tinfo = ToolController:call("getToolInfoForLua", atoi(self.m_costItemId))
    if tinfo then
        return tonumber(tinfo:call("getCNT"))
    end
    return 0
end

function ArmsDrillController:checkCostNum()
    local num = tonumber(self.m_activityData.needItemCount)
    return self:getCostNum() >= num
end

function ArmsDrillController:openGift()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.m_costItemId)
    PopupViewController:call("addPopupView", view)
end

function ArmsDrillController:reqGetDailyReward()
    utils.requestServer( 'festival_main.reward3', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl )
        self.m_activityData = tbl
        self:updataBox()
        createTableFlyReward(tbl.rewardArr)
        self:reqAllianceSupport()-- 刷新一下联盟帮助列表数据
        CCSafeNotificationCenter:postNotification("ArmsDrillController_reqGetDailyReward_callback")
    end )
end

-- 检查活动进行期开关
function ArmsDrillController:getActRunningOpenKey()
    return "festival_11thAnnivesary_sub_a"
end

function ArmsDrillController:getInfo()
    return self.m_activityData
end

function ArmsDrillController:reqRewardLogData()
    utils.requestServer( 'festival_main.log', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl )
        self.m_rewardLogData = tbl
        CCSafeNotificationCenter:postNotification("ArmsDrillController_reqRewardLogData_callback")
    end )
end

function ArmsDrillController:reqGetBoxReward(quality)
    local boxData = self.m_activityData.boxInfo
    if boxData[quality] and tonumber(boxData[quality].count) > 0 then
        utils.requestServer( 'festival_main.reward', 
            {{"activityId", CCString:create(self.activityId)}, {"quality", CCInteger:create(quality)}}, nil, function ( tbl )
            self.m_activityData = tbl
            self:updataBox()
            CCSafeNotificationCenter:postNotification("ArmsDrillController_reqGetBoxReward_callback")
        end )
        return true
    end
    return false
end

function ArmsDrillController:updataBox()
    self.m_boxCount.num = 0
    if self:checkRedPoint() then
        self.m_boxCount.num = self.m_boxCount.num + 1
    end

    if self.m_activityData and not self.m_activityData.boxInfo then
        return
    end
    local boxData = self.m_activityData.boxInfo
    local redPoint = 0
    for k,v in pairs(boxData) do
        if tonumber(v.count) > 0 then
            redPoint = redPoint + 1
        end
    end
    self.m_boxCount.num = self.m_boxCount.num + redPoint

    if self.m_activityData and not self:isReceiveTodyAward() then
        if tonumber(self.m_activityData.todayPoints) >= tonumber(self.m_activityData.needPoints) then
            self.m_boxCount.num = self.m_boxCount.num + 1
        end
    end

    if self:checkCostNum() then
        self.m_boxCount.num = self.m_boxCount.num + 1
    end

    if self:getAllianceHelpRedPoint() then
        self.m_boxCount.num = self.m_boxCount.num + 1
    end
    self:pushUpdateTipCountMsg()
end

function ArmsDrillController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

function ArmsDrillController:reqSupplyReward()
    utils.requestServer( 'festival_main.reward4', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl, params)
        if not table.isNilOrEmpty(tbl.rewardArr) then
            createTableFlyReward(tbl.rewardArr)
        end
        self.m_activityData = tbl
        self:updataBox()
        CCSafeNotificationCenter:postNotification("ArmsDrillController_reqSupplyReward_callback", params)
    end )
end

function ArmsDrillController:isReceiveTodyAward()
    if not self.m_activityData then
        return false
    end
    return self.m_activityData.dailyReward == "1"
end

function ArmsDrillController:getBoxRewardId(index)
    if not self.m_activityData or not self.m_activityData.boxInfo then
        return ""
    end
    if not self.m_activityData.boxInfo[index] then
        return ""
    end
    return self.m_activityData.boxInfo[index].rewardId
end

function ArmsDrillController:getBoxRewardArray(index)
    local id = self:getBoxRewardId(index)
    if id == "" then
        return {}
    end
    local array = GlobalData:call("getCachedRewardData", id)
    array = arrayToLuaTable(array)
	return array
end
-- 获取每日奖励红点
function ArmsDrillController:getDailyBoxRedPoint()
    if not self.m_activityData then
        return false
    end
    local isShow = false
    local isGet = self:isReceiveTodyAward()
    local isPoint = tonumber(self.m_activityData.todayPoints) >= tonumber(self.m_activityData.needPoints) and true or false
    if not isGet and isPoint then
        isShow = true
    end
    return isShow
end

-- 获取联盟帮助奖励红点
function ArmsDrillController:getAllianceHelpRedPoint()
    if not self.m_allianceSupportData then
        return false
    end
    local isShow = false
    local isGetNum = self:isCanGetAllianceHelp()
    local canGet = false
    for index, value in ipairs(self.m_allianceSupportData.userList) do
        if value.isReceive == "0" then
            canGet = true
            break
        end
    end
    if isGetNum and canGet then
        isShow = true
    end
    return isShow
end

function ArmsDrillController:saveRedPoint()
    if not self:checkOpen() then return end

    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:updataBox()
    self:pushUpdateTipCountMsg()
end

function ArmsDrillController:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function ArmsDrillController:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
	local key = "ANNI11_DRILL_RED_SAVE_" .._playerUid.."_".. startTime
    return key
end

return ArmsDrillController