BattlePassControllerNew = class("BattlePassControllerNew", cc.Node)
local ACT_ID = "57753"

BattlePassControllerNew.instance = nil

function BattlePassControllerNew.getInstance()
    if not BattlePassControllerNew.instance then
        BattlePassControllerNew.instance = BattlePassControllerNew.new()
    end
    return BattlePassControllerNew.instance
end

function BattlePassControllerNew.destroyInstance()
    if BattlePassControllerNew.instance then
        BattlePassControllerNew.instance:destroy()
        BattlePassControllerNew.instance = nil
    end
end

function BattlePassControllerNew:ctor()
    self:retain()
    self.freeMarks = {}
    self.payMarks = {}
    self.superPayMarks = {}
    self.keyPieceItemId = 36006209
    self:registerEvents()
end

function BattlePassControllerNew:destroy()
    self:unRegisterEvents()
    self:release()
end

function BattlePassControllerNew:registerEvents()
    registerScriptObserver(self, self.refreshVip, PAYMENT_COMMAND_RETURN)
end

function BattlePassControllerNew:unRegisterEvents()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function BattlePassControllerNew:refreshVip(ref)
    local id = ref and ref:getCString()
	if id then
		if id == self.exchangeId then
            self.isVipUnlock = true
		elseif id == self.superExchangeId then
            self.isSuperVipUnlock = true
		end
        gNotifierCenter:trigger("BattlePassControllerNew_vip_changed", {vipUnlockState=self.isVipUnlock, superVipUnlockState=self.isSuperVipUnlock})
	end
    self:refreshRedDot()
end

function BattlePassControllerNew:reqOpenView()
    self:reqActivityData(function()
        self:openView()
    end)
end

function BattlePassControllerNew:reqActivityDataForRedDot()
    self:reqActivityData(function()
        self:refreshRedDot()
    end)
end

function BattlePassControllerNew:calcRedDotNum()
    local function freeRewardNotGet(level)
        return not self:isFreeRewardAlreadyGet(level)
    end
    local function payRewardCanGetButNotGet(level)
        return self.isVipUnlock and not self:isPayRewardAlreadyGet(level)
    end
    local function superPayRewardCanGetButNotGet(level)
        return self.isSuperVipUnlock and not self:isSuperPayRewardAlreadyGet(level)
    end
    local notReceivedRewardCount = 0
    for i=1,self.level do
        if freeRewardNotGet(i) or payRewardCanGetButNotGet(i) or superPayRewardCanGetButNotGet(i) then
            notReceivedRewardCount = notReceivedRewardCount + 1
        end
    end
    local chestCount = self:getChestCount()
    local keyCount = self:getKeyInfo()
    notReceivedRewardCount = notReceivedRewardCount + math.min(chestCount, keyCount)
    return notReceivedRewardCount
end

function BattlePassControllerNew:refreshRedDot()
    local count = self:calcRedDotNum()
    gNotifierCenter:trigger("BattlePassControllerNew_refreshRedDot", count)
end

function BattlePassControllerNew:reqActivityData(cb)
    utils.requestServer('festivalview.data', {{"activityId", CCString:create(ACT_ID)}}, nil, function (data)
		-- dump(data, "festivalview.data", 6)
        if data.infoDic.activityId == ACT_ID then
            self:parseActivityData(data, cb)
        end
	end)
end

-- 一键领取所有奖励
function BattlePassControllerNew:reqGetAllReward()
    if self:hasNotReceivedReward() then
        local params = {
            {"activityId", CCString:create(ACT_ID)},
            {"rewardType", CCInteger:create(6)}
        }
        utils.requestServer("festivalview.reward", params, nil, function(data)
            self:dealReward(data)
            self:refreshRedDot()
        end)
    else
        print("no not received reward, do nothing")
    end
end

-- 开启宝箱
function BattlePassControllerNew:reqOpenChest(num)
    local params = nil
    if num == 1 then
        params = {
            {"activityId", CCString:create(ACT_ID)},
            {"rewardType", CCInteger:create(3)},
            {"num", CCInteger:create(1)}
        }
    elseif num > 1 then
        params = {
            {"activityId", CCString:create(ACT_ID)},
            {"rewardType", CCInteger:create(5)},
            {"num", CCInteger:create(num)}
        }
    else
        return
    end
    
    utils.requestServer("festivalview.reward", params, nil, function(data)
        gNotifierCenter:trigger("BattlePassBoxViewNew.getBoxRwd",data)
        self:refreshRedDot()
    end)
end

function BattlePassControllerNew:reqCompose(itemId,pernum,targetId,isUseGold)
    local params = {
        {"itemId",CCString:create(itemId)},
        {"pernum",CCInteger:create(pernum)},
        {"allneed",CCInteger:create(1)},
        {"targetId",CCString:create(targetId)},
        {"useGold",CCBool:create(isUseGold)}
    }
    utils.requestServer("item.compose", params, nil, function ( tbl )
       self:parseCompose(tbl)
       self:refreshRedDot()
    end )
end

function BattlePassControllerNew:parseCompose(tbl)
    local targetId = tbl.infoDic.targetId
    local pernum = atoi(tbl.infoDic.pernum)
    local itemId = tbl.infoDic.itemId
    local info = ToolController:call("getToolInfoByIdForLua",atoi(targetId))
    local count = info and info:call("getCNT") or 0
    ToolController:call("addTool", atoi(targetId), atoi(count) + pernum,tbl.uuid) 
    
    info =  ToolController:call("getToolInfoByIdForLua",atoi(itemId))
    if info then
        local useCount = atoi(CCCommonUtilsForLua:call("getPropById",itemId, "para3"))
        
        info:call("setCNT",math.max(info:call("getCNT") - pernum * useCount,0))
    end
   
    CCSafeNotificationCenter:postNotification(MSG_REFREASH_TOOL_DATA,CCString:create(itemId))
end

function BattlePassControllerNew:parseActivityData(data, cb)
    self:parseBaseData(data)
    self:parseChestConfig(data)
    self:parseRewardData(data)
    self:parseNoticeHistory(data)
    cb()
end

function BattlePassControllerNew:saveOldParams()
    self.oldExp = self.exp
    self.oldLevel = self.level
end

function BattlePassControllerNew:parseBaseData(data)
    self:saveOldParams()
    self.SuperVIPAddition = tonumber(data.SuperVIPAddition)
    self.SuperVIPAdditionExp = tonumber(data.SuperVIPAdditionExp)
    self.VIPAddition = tonumber(data.VIPAddition)
    self.VIPAdditionExp = tonumber(data.VIPAdditionExp)
    self.addingTime = tonumber(data.addingTime)
    self.exchangeId = data.exchangeId or ""             -- VIP礼包Id
    self.superExchangeId = data.superExchangeId or ""   -- 超级VIP礼包Id
    self.exp = tonumber(data.exp)
    self.freeMark = data.freeMark
    self.level = tonumber(data.level)

    self.maxLevel = tonumber(data.maxLevel)
    self.isVipUnlock = data.unlock ~= "0"                --解锁vip标识
    self.isSuperVipUnlock = data.superPayUnlock ~= "0"   --解锁超级vip标识

    self.boxItemCount = tonumber(data.boxItemCount) or 0 -- 宝箱数量
    self.boxKeyCount = tonumber(data.boxKeyCount) or 0 -- 宝箱钥匙数量

    self:parseFreeMark(data.freeMark)
    self:parsePayMark(data.payMark)
    self:parseSuperPayMark(data.superPayMark)
end

function BattlePassControllerNew:parseChestConfig(data)
    local openBoxCfg = data.openBoxCfg
    self.commonRewardId = openBoxCfg.commonRewardId
    self.grandPrizeId = openBoxCfg.grandPrizeId
    self.seniorRewardId = openBoxCfg.seniorRewardId
    self.goodsArr = {}
    local _goodsArr = string.split(openBoxCfg.cost or "", "|")
    for i,v in ipairs(_goodsArr or {}) do
        local _itemArr = string.split(_goodsArr[i], ";")
        if #_itemArr > 1 then
            table.insert(self.goodsArr, tonumber(_itemArr[1]))
        end
    end
    local rewards = GlobalData:call("getCachedRewardData", self.commonRewardId)
    if not rewards then
        GlobalData:call("requestRewardData", self.commonRewardId)
    end

    local rewards = GlobalData:call("getCachedRewardData", self.grandPrizeId)
    if not rewards then
        GlobalData:call("requestRewardData", self.grandPrizeId)
    end

    local rewards = GlobalData:call("getCachedRewardData", self.seniorRewardId)
    if not rewards then
        GlobalData:call("requestRewardData", self.seniorRewardId)
    end
end

function BattlePassControllerNew:parseNoticeHistory(data)
    local history = data.noticeHistoryArray
    self.history = {}
    if not table.isNilOrEmpty(history) then
        for k,v in pairs(history) do
            local nameStr = table.concat({"[",v.para[1],"]",v.para[3]})
            local itemStr = getLang(CCCommonUtilsForLua:call("getPropById",v.para[4], "name")).."x"..v.para[5]
            local data = {name = nameStr,item = itemStr,time = atoi(v.para[6]),uid = v.para[2]}
            table.insert(self.history,data)
        end
        table.sort( self.history, function (a,b)
            return a.time > b.time
        end)
    end
    print("dge")
end

-- 宝箱数量
function BattlePassControllerNew:getChestCount()
    local info = ToolController:call("getToolInfoByIdForLua",self.goodsArr[1])
	local count = info ==nil and 0 or info:call("getCNT")
    if count == 0 then
        count = self.boxItemCount or 0
    end
    return count, self.goodsArr[1]
end

-- 钥匙数量
function BattlePassControllerNew:getKeyInfo()
    local info = ToolController:call("getToolInfoByIdForLua",self.goodsArr[2])
	local count = info ==nil and 0 or info:call("getCNT")
    if count == 0 then
        count = self.boxKeyCount or 0
    end
    return count, self.goodsArr[2]
end

-- 钥匙碎片信息,数量和图片
function BattlePassControllerNew:getKeyPieceInfo()
    local info = ToolController:call("getToolInfoByIdForLua",self.keyPieceItemId)
	local count = info ==nil and 0 or info:call("getCNT")
    return count, self.keyPieceItemId
end

function BattlePassControllerNew:parseFreeMark(str)
    print("parseFreeMark", str)
    if string.isNilOrEmpty(str) then return end
    local marks = string.split(str, ";")
    self.freeMarks = {}
    for k,v in pairs(marks) do
        self.freeMarks[tonumber(v)] = true
    end
end

function BattlePassControllerNew:isFreeRewardAlreadyGet(level)
    print("isFreeRewardAlreadyGet", level, self.freeMarks[level])
    return self.freeMarks[level]
end

function BattlePassControllerNew:parsePayMark(str)
    print("parsePayMark", str)
    if string.isNilOrEmpty(str) then return end
    local marks = string.split(str, ";")
    self.payMarks = {}
    for k,v in pairs(marks) do
        self.payMarks[tonumber(v)] = true
    end
end

function BattlePassControllerNew:isPayRewardAlreadyGet(level)
    return self.payMarks[level]
end

function BattlePassControllerNew:parseSuperPayMark(str)
    print("parseSuperPayMark", str)
    if string.isNilOrEmpty(str) then return end
    local marks = string.split(str, ";")
    self.superPayMarks = {}
    for k,v in pairs(marks) do
        self.superPayMarks[tonumber(v)] = true
    end
end

function BattlePassControllerNew:isSuperPayRewardAlreadyGet(level)
    return self.superPayMarks[level]
end

-- 是否有可领取但未领取的奖励
function BattlePassControllerNew:hasNotReceivedReward()
    for i=1,self.level do
        if not self:isFreeRewardAlreadyGet(i) then
            return true
        end

        if self.isVipUnlock then
            if not self:isPayRewardAlreadyGet(i) then
                return true
            end
        end

        if self.isSuperVipUnlock then
            if not self:isSuperPayRewardAlreadyGet(i) then
                return true
            end
        end
    end
    return false
end

function BattlePassControllerNew:parseRewardData(data)
    self.totalFreeRewardData = {}
    self.totalPayRewardData = {}
    self.totalSuperPayRewardData = {}

    self.repeatRewardData = self:formatRewardData(data.levelConfigObject["-1"], false)
    self.normalRewardData = {}
    local index = 1
    local totalPoints = 0
    while data.levelConfigObject[tostring(index)] do
        self.normalRewardData[index] = self:formatRewardData(data.levelConfigObject[tostring(index)], true)
        totalPoints = totalPoints + self.normalRewardData[index].points
        self.normalRewardData[index].totalPoints = totalPoints

        index = index + 1
    end

    local totalFreeRewardData = {}
    for k,v in pairs(self.totalFreeRewardData) do
        table.insert(totalFreeRewardData, v)
    end
    self.totalFreeRewardData = totalFreeRewardData

    local totalPayRewardData = {}
    for k,v in pairs(self.totalPayRewardData) do
        table.insert(totalPayRewardData, v)
    end
    self.totalPayRewardData = totalPayRewardData

    local totalSuperPayRewardData = {}
    for k,v in pairs(self.totalSuperPayRewardData) do
        table.insert(totalSuperPayRewardData, v)
    end
    self.totalSuperPayRewardData = totalSuperPayRewardData
end

function BattlePassControllerNew:formatRewardData(data, addToPreview)
    local convertType = function(t)
        if t == RewardTypeConfig.R_EQUIP then
            return 1
        elseif t == RewardTypeConfig.R_DRAGON_SKILL_ID then
            return 2
        else
            return 0
        end
    end

    for k,v in pairs(data.freeReward) do
        v.type = convertType(tonumber(v.type))
        v.value = {id=v.value.id, num=tonumber(v.value.num)}
        if addToPreview then
            if not self.totalFreeRewardData[v.value.id] then
                self.totalFreeRewardData[v.value.id] = {itemNum=0,type=v.type,itemId=v.value.id}
            end
            self.totalFreeRewardData[v.value.id].itemNum = self.totalFreeRewardData[v.value.id].itemNum + v.value.num
        end
    end

    for k,v in pairs(data.payReward) do
        v.type = convertType(tonumber(v.type))
        v.value = {id=v.value.id, num=tonumber(v.value.num)}
        if addToPreview then
            if not self.totalPayRewardData[v.value.id] then
                self.totalPayRewardData[v.value.id] = {itemNum=0,type=v.type,itemId=v.value.id}
            end
            self.totalPayRewardData[v.value.id].itemNum = self.totalPayRewardData[v.value.id].itemNum + v.value.num
        end
    end

    for k,v in pairs(data.superPayReward) do
        v.type = convertType(tonumber(v.type))
        v.value = {id=v.value.id, num=tonumber(v.value.num)}
        if addToPreview then
            if not self.totalSuperPayRewardData[v.value.id] then
                self.totalSuperPayRewardData[v.value.id] = {itemNum=0,type=v.type,itemId=v.value.id}
            end
            self.totalSuperPayRewardData[v.value.id].itemNum = self.totalSuperPayRewardData[v.value.id].itemNum + v.value.num
        end
    end

    data.points = tonumber(data.points)
    return data
end

function BattlePassControllerNew:openView()
    local view = Drequire("game.activity.battlepass6.BattlePassViewNew").create()
    PopupViewController:addPopupView(view)
end

function BattlePassControllerNew:dealReward(data)
    local rewards = data.rewardArrayArray
    if table.isNilOrEmpty(rewards) then return end
    local list = {}
    local allRewards = {}
    local function mergeReward(temp)
		for i, v in ipairs(temp or {}) do
            local itemId = v.value.itemId
            if list[itemId] then
                local add = tonumber(list[itemId].value.rewardAdd) + tonumber(v.value.rewardAdd)
                list[itemId].value.rewardAdd = tostring(add)	
                list[itemId].value.count = v.value.count
            else
                list[itemId] = v
            end
        end
	end
    for index, rewardArray in ipairs(rewards) do
        mergeReward(rewardArray)
    end
    
    for k,v in pairs(list) do
        table.insert(allRewards,v)
    end
    
    createTableFlyReward(allRewards)

    self:parseFreeMark(data.freeMark)
    self:parsePayMark(data.payMark)
    self:parseSuperPayMark(data.superPayMark)
    gNotifierCenter:trigger("get_reward_success")
end

function BattlePassControllerNew:getRewardsByType(type)
    if type == 1 then       -- 青铜令牌
        return self.totalFreeRewardData
    elseif type == 2 then   -- 白银令牌
        return self.totalPayRewardData
    elseif type == 3 then   -- 黄金令牌
        return self.totalSuperPayRewardData
    else

    end
end

return BattlePassControllerNew