local DragonFireController = class("DragonFireController")
local _instance = nil
function DragonFireController.getInstance()
	if _instance == nil then
		_instance = DragonFireController.new()
	end
	return _instance
end

function DragonFireController:ctor()
	self.activityId = "57777"
    self.m_boxCount = {
        num = 0
    }
end

-- 必须实现的函数，按钮显示
function DragonFireController:checkOpen()
    local isFunOpen = CCCommonUtilsForLua:isFunOpenByKey("anniversary12_draw")
    local isActOpen = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    local isResReady = DynamicResourceController2:call("checkDynamicResource", "DragonFire_face")
    if isFunOpen and isActOpen and isResReady then
        return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function DragonFireController:getTipsCount()
    if not self.m_activityData then
        self:requestAllData()
    end
    self:updataTipsNum()
    return self.m_boxCount.num
end

--请求所有数据
function DragonFireController:requestAllData(updMain)
    if self:isInAlliance() then
        self:reqAllianceSupport(updMain)
    end
    self:reqActivityInfor(updMain)
end

-- 必须实现的函数，创建对应页面
function DragonFireController:createView(viewSize)
    local view = Drequire("game.anniversary11.DragonFire.DragonFireView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function DragonFireController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function DragonFireController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "DragonFire_face")
    local icon = "DragonFire_activity_Icon.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function DragonFireController:reqActivityInfor(updMain)
    utils.requestServer( 'festival_main.data', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl )
        self.m_activityData = tbl
        self.needItemId = tbl.needItemId
        self:updataBox()
        if updMain then
            self:pushUpdateTipCountMsg(true)
        end
        CCSafeNotificationCenter:postNotification("DragonFireController_reqActivityInfor_callback")
    end )
end

function DragonFireController:isInAlliance()
    local playerInfo = GlobalData:call("getPlayerInfo")
    return playerInfo and playerInfo:call("isInAlliance") == true
end

function DragonFireController:reqAllianceSupport(updMain)
    if not self:isInAlliance() then
        self.m_allianceSupportData = nil
        return
    end
    utils.requestServer( 'festival_main.data2', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl )
        self.m_allianceSupportData = tbl
        self:updataBox()
        if updMain then
            self:pushUpdateTipCountMsg(true)
        end
        CCSafeNotificationCenter:postNotification("DragonFireController_reqAllianceSupport_callback")
    end )
end

--领取联盟助力奖励
function DragonFireController:reqGetAllianceSupport(uid)
    if not self:isInAlliance() then
        return
    end
    local param = {{"activityId", CCString:create(self.activityId)}}
    if uid then
        table.insert(param, {"uid", CCString:create(uid)})
    end
    utils.requestServer( 'festival_main.reward2', param, nil, function ( tbl )
        self.m_allianceSupportData = tbl
        self:addAllianceSupportReward(tbl)
        self:updataBox()
        CCSafeNotificationCenter:postNotification("DragonFireController_reqGetAllianceSupport_callback")
    end )
end

function DragonFireController:isCanGetAllianceHelp()
    if not self.m_allianceSupportData then
        return false
    end
    local getTimes = tonumber(self.m_allianceSupportData.getTimes) or 0
    local limitTimes = tonumber(self.m_allianceSupportData.limitTimes) or 0
    return limitTimes > 0 and getTimes < limitTimes
end

function DragonFireController:addAllianceSupportReward(tbl)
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

function DragonFireController:reqAttack(num)
    utils.requestServer( 
        'festival_main.play', 
        {{"activityId", CCString:create(self.activityId)},
        {"num", CCInteger:create(tonumber(num))}}, 
        nil, 
        function ( tbl )
            self.m_activityData = tbl
            self.m_drawRewardArr = self:parseDrawRewardArr(tbl)
            self:updataBox()
            local rwdArr = luaToArray(self.m_drawRewardArr)
		    RewardController:call("retReward", rwdArr)
            CCSafeNotificationCenter:postNotification("DragonFireController_reqAttack_callback", CCBool:create(true))
        end, 
        nil, 
        function ( tbl )
            CCSafeNotificationCenter:postNotification("DragonFireController_reqAttack_callback", CCBool:create(false))
        end, 
        function ( tbl )
            CCSafeNotificationCenter:postNotification("DragonFireController_reqAttack_callback", CCBool:create(false))
        end) 
end

function DragonFireController:parseDrawRewardArr(tbl)
    local rewards = {}
    local goodsArr = tbl and tbl.drawObj and tbl.drawObj.goodsArr
    if table.isNilOrEmpty(goodsArr) then
        return rewards
    end
    RewardController:call("retReward", goodsArr)
    
    for _, goods in ipairs(goodsArr) do
        if goods and not string.isNilOrEmpty(goods.itemId) then
            table.insert(rewards, {
                type = RewardTypeConfig.R_GOODS,
                value = {
                    id = goods.itemId,
                    num = goods.addNum or goods.baseNum or goods.num or 0,
                    rewardAdd = goods.addNum,
                    multiple = goods.multiple,
                    baseNum = goods.baseNum,
                    special = goods.special,
                },
            })
        end
    end
    return rewards
end

function DragonFireController:getCostNum()
    if string.isNilOrEmpty(self.needItemId) then return 0 end
    local tinfo = ToolController:call("getToolInfoForLua", atoi(self.needItemId))
    if tinfo then
        return tonumber(tinfo:call("getCNT"))
    end
    return 0
end

function DragonFireController:getNeedItemCountConfigList(data)
    data = data or self.m_activityData
    local config = data and data.needItemCount or ""
    local list = {}
    if string.isNilOrEmpty(config) then
        return list
    end

    local groups = string.split(config, "|")
    for _, group in ipairs(groups) do
        local fields = string.split(group, ";")
        local times = tonumber(fields[1]) or 0
        local cost = tonumber(fields[2]) or 0
        if times > 0 and cost > 0 then
            table.insert(list, {
                times = times,
                cost = cost,
            })
        end
    end
    return list
end

function DragonFireController:getNeedItemCostByTimes(times, data)
    local list = self:getNeedItemCountConfigList(data)
    for _, config in ipairs(list) do
        if config.times == tonumber(times) then
            return config.cost
        end
    end
    return 0
end

function DragonFireController:checkCostNum()
    if not self.m_activityData or string.isNilOrEmpty(self.needItemId) then
        return false
    end

    local list = self:getNeedItemCountConfigList()
    local num = list[1] and list[1].cost or 0
    if num <= 0 then
        return false
    end
    return self:getCostNum() >= num
end

function DragonFireController:openGift()
    if string.isNilOrEmpty(self.needItemId) then
        return
    end

    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.needItemId)
    PopupViewController:call("addPopupView", view)
end

--领取进度宝箱奖励
function DragonFireController:reqGetDailyReward()
    utils.requestServer( 'festival_main.reward3', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl )
        self.m_activityData = tbl
        self:updataBox()
        createTableFlyReward(tbl.rewardArr)
        if self:isInAlliance() then
            self:reqAllianceSupport()-- 刷新一下联盟帮助列表数据
        end
        CCSafeNotificationCenter:postNotification("DragonFireController_reqGetDailyReward_callback")
    end )
end

-- 检查活动灰度期开关
function DragonFireController:getActRunningOpenKey()
    return "anniversary12_draw_sub"
end

function DragonFireController:getInfo()
    return self.m_activityData
end

function DragonFireController:updataBox()
    self:updataTipsNum()
    self:pushUpdateTipCountMsg()
end

function DragonFireController:updataTipsNum()
    self.m_boxCount.num = 0
    if self:checkRedPoint() then
        self.m_boxCount.num = self.m_boxCount.num + 1
    end

    if not self.m_activityData then
        return
    end

    if not self:isReceiveTodyAward() then
        local myTimes = tonumber(self.m_activityData.myTimes) or 0
        local need_times = tonumber(self.m_activityData.need_times) or 0
        if need_times > 0 and myTimes >= need_times then
            self.m_boxCount.num = self.m_boxCount.num + 1
        end
    end

    if self:checkCostNum() then
        self.m_boxCount.num = self.m_boxCount.num + 1
    end

    if self:getAllianceHelpRedPoint() then
        self.m_boxCount.num = self.m_boxCount.num + 1
    end
end

function DragonFireController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

function DragonFireController:reqSupplyReward()
    utils.requestServer( 'festival_main.reward4', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl, params)
        if not table.isNilOrEmpty(tbl.rewardArr) then
            createTableFlyReward(tbl.rewardArr)
        end
        self.m_activityData = tbl
        self:updataBox()
        CCSafeNotificationCenter:postNotification("DragonFireController_reqSupplyReward_callback", params)
    end )
end

function DragonFireController:isReceiveTodyAward()
    if not self.m_activityData then
        return false
    end
    return self.m_activityData.myDailyReward == "1"
end

-- 解析 activity_panel.para1：goodsId;数量;倍数;概率|goodsId;数量;倍数;概率
function DragonFireController:getRewardRateList()
    if self.m_rewardRateList then
        return self.m_rewardRateList
    end

    self.m_rewardRateList = {}
    local config = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "para1")
    if string.isNilOrEmpty(config) then
        return self.m_rewardRateList
    end

    local groups = string.split(config, "|")
    for _, group in ipairs(groups) do
        local fields = string.split(group, ";")
        local goodsId = fields[1]
        if not string.isNilOrEmpty(goodsId) then
            table.insert(self.m_rewardRateList, {
                goodsId = goodsId,
                goodsCount = tonumber(fields[2]) or 0,
                multiple = tonumber(fields[3]) or 1,
                rate = tonumber(fields[4]) or 0,
            })
        end
    end
    return self.m_rewardRateList
end

-- 创建“x倍数”的图片节点，例如传入 10 返回 x10 节点；align 支持 left/right，默认居中。
function DragonFireController:createMultipleNode(value, align)
    CCLoadSprite:call("loadDynamicResourceByName", "DragonFire_face")

    local node = cc.Node:create()
    local chars = {"x"}
    local valueStr = tostring(math.max(tonumber(value) or 0, 0))
    for i = 1, string.len(valueStr) do
        table.insert(chars, string.sub(valueStr, i, i))
    end

    local sprites = {}
    local totalWidth = 0
    local maxHeight = 0
    local gap = -2
    for _, char in ipairs(chars) do
        local frameName = char == "x" and "DragonFire_num_x.png" or ("DragonFire_num_" .. char .. ".png")
        local sprite = CCLoadSprite:createSprite(frameName)
        if sprite then
            table.insert(sprites, sprite)
            local size = sprite:getContentSize()
            totalWidth = totalWidth + size.width
            maxHeight = math.max(maxHeight, size.height)
        end
    end

    if #sprites > 1 then
        totalWidth = totalWidth + gap * (#sprites - 1)
    end

    local posX = -totalWidth / 2
    if align == "left" then
        posX = 0
    elseif align == "right" then
        posX = -totalWidth
    end
    for _, sprite in ipairs(sprites) do
        local size = sprite:getContentSize()
        sprite:setAnchorPoint(cc.p(0, 0.5))
        sprite:setPosition(cc.p(posX, 0))
        node:addChild(sprite)
        posX = posX + size.width + gap
    end
    node:setContentSize(cc.size(totalWidth, maxHeight))
    return node
end

-- 获取联盟帮助奖励红点
function DragonFireController:getAllianceHelpRedPoint()
    if not self:isInAlliance() then
        return false
    end
    if not self.m_allianceSupportData or not self.m_allianceSupportData.userList then
        return false
    end
    if not self:isCanGetAllianceHelp() then
        return false
    end

    local canGet = false
    for index, value in ipairs(self.m_allianceSupportData.userList) do
        if value.isReceive == "0" then
            canGet = true
            break
        end
    end
    return canGet
end

function DragonFireController:saveRedPoint()
    if not self:checkOpen() then return end

    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:updataBox()
    self:pushUpdateTipCountMsg()
end

function DragonFireController:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function DragonFireController:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
	local key = "ANNI11_DRILL_RED_SAVE_" .._playerUid.."_".. startTime
    return key
end

return DragonFireController