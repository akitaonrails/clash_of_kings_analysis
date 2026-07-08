--联盟宝箱
local AllianceBoxRewardCtl = class("AllianceBoxRewardCtl")

local _AllianceBoxRewardCtlInstance = nil

function AllianceBoxRewardCtl.getInstance()
    if not _AllianceBoxRewardCtlInstance then
        _AllianceBoxRewardCtlInstance = AllianceBoxRewardCtl.new()
    end
    return _AllianceBoxRewardCtlInstance
end

function AllianceBoxRewardCtl:ctor()
    self.arrTab1Data = {}
    self.arrTab2Data = {}
    self.anon = false --是否匿名'
    self.todayClaimed = 0
    self.todayClaimedMax = nil 
end

function AllianceBoxRewardCtl:purge()
    _AllianceBoxRewardCtlInstance = nil
end

function AllianceBoxRewardCtl:isOpen()
    local isOpen = CCCommonUtilsForLua:isFunOpenByKey("alliance_chest")
    return isOpen
end

--- 今日领取次数上限（todayClaimed / todayClaimedMax / K6）是否启用；关闭时不做客户端次数校验与展示
function AllianceBoxRewardCtl:isRewardLimitOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("alliance_chest_reward_limit")
end

function AllianceBoxRewardCtl:getRewardMax()

    if not self.todayClaimedMax then
        self.todayClaimedMax = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config", "alliance_chest", "k6"))
    end
    return self.todayClaimedMax or 0
end
--请求数据
function AllianceBoxRewardCtl:sendCmdGetData(type)
    utils.requestServer( 'allianceChest.info', 
        {{"type", CCInteger:create(type)}}, nil, function ( tbl ,params)
            if tbl.errorCode and tbl.errorCode ~= "" then
                LuaController:flyHint("", "", getLang(tbl.errorCode))
                return true
            end

            --匿名
            self.anon = tbl.anon == "1" and true or false
            self.todayClaimed = tonumber(tbl.todayClaimed) or 0
            --解析数据
            self:parseData(tbl.chestInfos)
    end ,nil)
end

function AllianceBoxRewardCtl:parseData(chestInfos)
    --增加type
    self.arrTab1Data = {}
    self.arrTab2Data = {}
    if chestInfos then
        for k, v in ipairs(chestInfos) do
            if v.type == "0" then
                table.insert(self.arrTab1Data, v)
            elseif v.type == "1" then
                table.insert(self.arrTab2Data, v)
            end
        end
        
        self:sortDataByExpireTime()
        self:sendCmdRequestMultiRewardData(chestInfos)
    end
    CCSafeNotificationCenter:postNotification("MSG_ALLIANCE_BOX_REWARD_MAIN_DATA")
end

-- 按到期时间排序
function AllianceBoxRewardCtl:sortDataByExpireTime()
    local compare = function (chestInfos1, chestInfos2)
        local leftTime1 = tonumber(chestInfos1.expireTime)/1000 - getTimeStamp()
        local leftTime2 = tonumber(chestInfos2.expireTime)/1000 - getTimeStamp()
       
        return leftTime1 > leftTime2
    end
    
    table.sort(self.arrTab1Data, compare)
    table.sort(self.arrTab2Data, compare)
end

--要是下发的rewardId缓存不存在即请求
function AllianceBoxRewardCtl:sendCmdRequestMultiRewardData(arrData)
    local rewardIds = {}
	local list = {}
    for k, v in ipairs(arrData) do
        if not string.isNilOrEmpty(v.rewardId) then
            local isFind = false
            for k1, v1 in ipairs(rewardIds) do
                if v.rewardId == v1 then
                    isFind = true
                    break
                end
            end
            if not isFind then
                table.insert(rewardIds, v.rewardId)
            end
        end
    end
    
	for j = 1, #rewardIds do
		local rewardId = rewardIds[j]
		if not string.isNilOrEmpty(rewardId) then
			local rewardsData = GlobalData:call("getCachedRewardData", rewardId)
			if not rewardsData then
				table.insert(list,rewardId)
			end
		end
	end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
end

--请求领取奖励(uid为空则为全领)
function AllianceBoxRewardCtl:sendCmdGetReward(type, uid)
     
     if self:isRewardLimitOpen() then
        if  self.todayClaimed >= self:getRewardMax() and tonumber(type) == 0 then
            LuaController:flyHint("", "", getLang("53142941")) --今日已领取最大次数
            return true
        end
     end
    
    utils.requestServer( 'allianceChest.reward', 
        {{"type", CCInteger:create(tonumber(type))},{"uid", CCString:create(uid)}}, nil, function ( tbl ,params)
            if tbl.errorCode and tbl.errorCode ~= "" then
                LuaController:flyHint("", "", getLang(tbl.errorCode))
                return true
            end

            self:parseCollectOrDeletData(tbl)
            self.todayClaimed = tonumber(tbl.todayClaimed) or 0

            if tbl.reward and #tbl.reward > 0 then
                local rwdArr = luaToArray(tbl.reward) 
                RewardController:call("retReward", rwdArr)
                local view = Drequire('game.alliance.AllianceBoxRewardResult'):create(tbl.reward)
                PopupViewController:addPopupView(view)
            else
                LuaController:flyHint("", "", getLang("53142824")) --暂无可领取宝箱
            end
            CCSafeNotificationCenter:postNotification("MSG_ALLIANCE_BOX_REWARD_GET")
    end ,nil)
end

--请求删除过期任务(uid为空则为全删)
function AllianceBoxRewardCtl:sendCmdDelete(type, uid)
    utils.requestServer( 'allianceChest.delete', 
        {{"type", CCInteger:create(tonumber(type))},{"uid", CCString:create(uid)}}, nil, function ( tbl ,params)
            if tbl.errorCode and tbl.errorCode ~= "" then
                LuaController:flyHint("", "", getLang(tbl.errorCode))
                return true
            end

            self:parseCollectOrDeletData(tbl)
            
            CCSafeNotificationCenter:postNotification("MSG_ALLIANCE_BOX_REWARD_DELETE")
    end ,nil)
end

--删除或者领取后更新列表数据
function AllianceBoxRewardCtl:parseCollectOrDeletData(tbl)
    if tbl.type == "0" then
        if not string.isNilOrEmpty(tbl.uid) then --领取完成删除单个
            for k, v in ipairs(self.arrTab1Data) do
                if v.uid == tbl.uid then
                    table.remove(self.arrTab1Data, k)
                end
            end
        else --删除全部
            if tbl.chestInfos then
                self:parseData(tbl.chestInfos)
            else
                self:sendCmdGetData(tbl.type)
            end
        end
    else
        if not string.isNilOrEmpty(tbl.uid) then --领取完成删除单个
            for k, v in ipairs(self.arrTab2Data) do
                if v.uid == tbl.uid then
                    table.remove(self.arrTab2Data, k)
                end
            end
        else --删除全部已领取的
            if tbl.chestInfos then
                self:parseData(tbl.chestInfos)
            else
                self:sendCmdGetData(tbl.type)
            end
        end
    end
end

--请求匿名
function AllianceBoxRewardCtl:sendCmdAnon(anon)
    utils.requestServer( 'allianceChest.anon', 
        {{"anon", CCBool:create(anon)}}, nil, function ( tbl ,params)
            if tbl.errorCode and tbl.errorCode ~= "" then
                LuaController:flyHint("", "", getLang(tbl.errorCode))
                return true
            end

            self.anon = tbl.anon == "1" and true or false
            
            CCSafeNotificationCenter:postNotification("MSG_ALLIANCE_BOX_REWARD_ANON")
    end ,nil)
end

--C++调用lua接口
function AllianceBoxRewardCtl:AllianceBoxRewardAction(dict)
    local action = dict:objectForKey("action"):getCString()
    if action == "open_AlliacneBoxRewardView" then
        require("game.alliance.AllianceBoxRewardCtl").getInstance():showPopView()
    elseif action == "getIsOpen" then
        local isOpen = self:isOpen() and "1" or "0"
        if isOpen then
            CCLoadSprite:call("loadDynamicResourceByName", "AllianceBoxReard_face")
        end
        dict:setObject(CCString:create(isOpen),"isOpen")
    end
end

--显示联盟宝箱界面
function AllianceBoxRewardCtl:showPopView()
    --没有联盟，跳转加入联盟界面
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if not playerInfo:call("isInAlliance") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
		PopupViewController:call("removeAllPopupView")
    	LuaController:call("openJoinAllianceView")
		return
    end

    CCLoadSprite:call("loadDynamicResourceByName", "AllianceBoxReward_face")
    local view = Drequire("game.alliance.AllianceBoxRewardMainView"):create()
    PopupViewController:addPopupInView(view)
end

return AllianceBoxRewardCtl
