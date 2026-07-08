ActivityType =
{
    TYPE_1 = "57726",  --先祖试炼

}

ActivityBP12ewardStatus =
{
    REWARD_STATUS_YES = 1, --可以领取
    REWARD_STATUS_NO = 0, --不可领取
    REWARD_STATUS_FINISHED = 2 --已领取
}

ActivityBlessingPointsIconStatus =
{
    CLOSE = 0, --关闭
    OPEN = 1,  --打开
    LIGHT = 2  --发光
}

local Anniversary12BPCtl = class("Anniversary12BPCtl")

local _Anniversary12BPCtlInstance = nil

function Anniversary12BPCtl.getInstance()
    if not _Anniversary12BPCtlInstance then
        _Anniversary12BPCtlInstance = Anniversary12BPCtl.new()
    end
    return _Anniversary12BPCtlInstance
end

function Anniversary12BPCtl:ctor()
    self.activityId = "57775"
    self.isActOutTime1 = false --先祖活动是否过期
    self.isActOutTime2 = false --贤者活动是否过期
    self.inAncestorActi = false --先祖活动是否开启状态
    self.inSageActi = false --贤者活动是否开启状态
    self.inSageEndTime = 0 --贤者活动倒计时
    self.inAncestorEndTime = 0 --先祖活动倒计时
    self.cachedLevelTasks = {} --缓存等级任务数据
    self.hasRedDot = false --活动入口红点
    
end

-- 必须实现的函数:图片
function Anniversary12BPCtl:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NADrop_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_bg_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary12_face")
    CCLoadSprite:call("loadDynamicResourceByName", "57775_face")
    
    local icon = "12_tab_icon_shilian.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    self:sendCmdGetData()
    return tpic
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function Anniversary12BPCtl:getTipsCount()
    if not self.m_activityData then
        self:sendCmdGetData()
    end
    return self.hasRedDot and 1 or 0
end

function Anniversary12BPCtl:updateRedDot()
    local isExistReward1 = self:isExistCanGetReward(1)
	local isExistReward2 = self:isExistCanGetReward(2)

    local newRedDot = isExistReward1 or isExistReward2
    if newRedDot ~= self.hasRedDot then
        self.hasRedDot = newRedDot
        self:pushUpdateTipCountMsg()
    end
end

function Anniversary12BPCtl:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
end

function Anniversary12BPCtl:createView(viewSize)
    -- local view = Drequire("game.AbyssWar.AbyssWarShop"):create(146)
    -- PopupViewController:addPopupView(view)
    local view = Drequire("game.anniversary12.bp.Anniversary12BPView"):create(self.activityId, viewSize)
   -- local view = Drequire("game.anniversary12.Anniversary12Shop"):create(146, self.activityId)
    return view
end

-- 必须实现的函数，按钮显示
function Anniversary12BPCtl:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("anniversary12_bp_switch") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    return open
end

-- 必须实现的函数：名字
function Anniversary12BPCtl:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end



--获取资源名的索引
function Anniversary12BPCtl:getAniIdxByActId(actId)
	local idx = 1
	if actId == ActivityBlessingType.BLESS_TYPE_1 then
		idx = 2
	end
	return idx
end

function Anniversary12BPCtl:parseActivityData(dict)
    self.inAncestorActi = false
    self.inSageActi = false
    self.inSageEndTime = 0
    self.inAncestorEndTime = 0
    if dict ~= nil and not tolua.isnull(dict) then
        self.inAncestorActi = dict:valueForKey('inAncestorActi'):boolValue() or false
        self.inSageActi = dict:valueForKey('inSageActi'):boolValue() or false
        self.inSageEndTime = dict:valueForKey('inSageEndTime'):doubleValue()
        self.inAncestorEndTime = dict:valueForKey('inAncestorEndTime'):doubleValue()
    end
end

function Anniversary12BPCtl:sendCmdGetData()

    utils.requestServer('festival_main.data', {{"activityId", CCString:create(self.activityId)}}, nil, function (data)
		-- dump(data, "festivalview.data", 6)
        if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		self.m_activityData = data
        -- 更新活动入口红点
	    self:updateRedDot()
        gNotifierCenter:trigger("festival_main.data",data)
		
	end)
end

function Anniversary12BPCtl:sendCmdGetReward(level)

    utils.requestServer('festival_main.reward', {{"activityId", CCString:create(self.activityId)},{"level", CCInteger:create(level)}}, nil, function (data)
		-- dump(data, "festivalview.data", 6)
        if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		self.m_activityData = data
        gNotifierCenter:trigger("festival_main.data",data)
        if data.rewardArray1 and #data.rewardArray1 > 0 then
            createTableFlyReward(data.rewardArray1)
        end
		if data.rewardArray2 and #data.rewardArray2 > 0 then
             createTableFlyReward(data.rewardArray2)
        end
        if data.rewardArray3 and #data.rewardArray3 > 0 then
            createTableFlyReward(data.rewardArray3)
        end

	end)
end

function Anniversary12BPCtl:sendCmdGetReward2(taskId)

    utils.requestServer('festival_main.reward2', {{"activityId", CCString:create(self.activityId)},{"taskId", CCString:create(taskId)}}, nil, function (data)
		-- dump(data, "festivalview.data", 6)
        if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
        self.m_activityData = data
		-- 将扁平的 rewardArray 转换为 createTableFlyReward 所需的嵌套格式
		local total = {}
		if data.rewardArr then
			for _, rwd in ipairs(data.rewardArr) do
				local item = {
					type = tostring(rwd.type),
					value = {
						id = rwd.activityId and  "36014057" or tostring(rwd.value.itemId ),
						count = rwd.activityId and rwd.value or tostring(rwd.value.count) ,
						rewardAdd = rwd.activityId and  rwd.value  or tostring(rwd.value.rewardAdd ) ,
						useDate = rwd.activityId and  "0" or tostring(rwd.value.vanishTime )  ,
					}
				}
				-- type 49 C++不支持，转为 type 7
				if item.type == "49" then
					item.type = "7"
				end
				table.insert(total, item)
			end
		end
		if #total > 0 then
			createTableFlyReward(total)
		end
        gNotifierCenter:trigger("festival_main.reward2",data)
        gNotifierCenter:trigger("festival_main.data",data)
		
	end)
end

function Anniversary12BPCtl:getTaskReward()
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "para2")  

    local rewardArr = splitString(para2, ";")
    return rewardArr
end

function Anniversary12BPCtl:getAllItemList(arrLevelTasks)
    if arrLevelTasks then
        self.cachedLevelTasks = arrLevelTasks
    else
        arrLevelTasks = self.cachedLevelTasks or {}
    end
    local t = {}
    for _, info in ipairs(arrLevelTasks) do
        local reward = GlobalData:call("getCachedRewardData", tostring(info.payReward))
        local rewardData = arrayToLuaTable(reward)

        for _, itemData in ipairs(rewardData) do
            local id = itemData.value.id
            local num = tonumber(itemData.value.num)
            if not t[id] then
                t[id] = itemData
            else
                t[id].value.num = tostring(tonumber(t[id].value.num) + num)
            end
        end
    end
    local arr = {}
    for _, v in pairs(t) do
        table.insert(arr, v)
    end
    local arr1 = {}
    local reward = self:getTaskReward()
    for _, itemData in ipairs(reward) do
        local data = {
            value = {
                id = itemData,
            },
            type = "7"
        }
        table.insert(arr1, data)
    end
    return arr, arr1
end
--spring_festival_task表
function Anniversary12BPCtl:getTaskConfig(actId, taskId)
    local xmlData = luaXmlController:getGroupByKey("luaxml_festival_daily_task")
    if actId == "57775" then
        if table.isNilOrEmpty(self.taskConfig1)  then
            self.taskConfig1 = {}
            for k,v in pairs(xmlData) do
                if v.activityId == actId then
                    self.taskConfig1[v.id] = v
                end
            end
        end
        return  self.taskConfig1[taskId] or {}
    end
    return {}
end

--某页是否存在可以领取的奖励
function Anniversary12BPCtl:isExistCanGetReward(tab)
    if self.m_activityData == nil then 
        return false
    end

	local isExist = false
	if tab == 1 then
		for k,v in pairs(self.m_activityData.levelInfo or {}) do
			local receivesStatus = CCCommonUtilsForLua:splitString(v.receives, ",");
			for i=1, #receivesStatus do
				local state = tonumber(receivesStatus[i])
				if state == ActivityBP12ewardStatus.REWARD_STATUS_YES then
					isExist = true
					break
				end
			end

			if isExist then
				break
			end
		end

	elseif tab == 2 then
		for k,v in pairs(self.m_activityData.tasks or {}) do
			if tonumber(v.state) == ActivityBP12ewardStatus.REWARD_STATUS_YES then
				isExist = true
				break
			end
		end
	end
	return isExist
end
return Anniversary12BPCtl
