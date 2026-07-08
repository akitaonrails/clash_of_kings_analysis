--[[ 
    傲视群雄-新服战力排行榜活动
    2019.8.8   Awen
 ]]

local PowerRankController = class("PowerRankController")
local _PowerRankController = _PowerRankController or nil

--------------------------------------------------------------
function PowerRankController:getInstance()
    if not _PowerRankController then 
        _PowerRankController = PowerRankController.new() 
    end
    return _PowerRankController
end

-- 活动是否开启
function PowerRankController:isOpen(  )
    if CCCommonUtilsForLua:isFunOpenByKey("newserver_power_rank") then 
        local _actId = "57430"
        local _cityLv = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",_actId,"lv_show"))
        if FunBuildController:call("getMainCityLv") >= _cityLv then
            local obj = ActivityController:call("getActObj", _actId)
            if obj then
                local nowtime = getWorldTime()
                local sT = tonumber(obj:getProperty("startTime"))
                local eT = tonumber(obj:getProperty("endTime"))
                -- Dprint("PowerRankController:isOpen", nowtime, sT, eT)
                if nowtime >= sT  and nowtime < eT then
                    return true
                end
            end
        end
    end
    return false
end

-- ------------------------
-- 获取任务数据
local PowerRankTaskCmd = class("PowerRankTaskCmd",LuaCommandBase)
function PowerRankTaskCmd.create()
    local ret = PowerRankTaskCmd.new()
    ret:initWithName("newServerPower.info")
    ret:send()
end

function PowerRankTaskCmd:handleReceive(dict)
    Dprint("PowerRankTaskCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("PowerRankTaskCmd:handle error+++")
        return tbl
    end
    PowerRankController.getInstance():ackTaskData(tbl)
    return true
end

-- 请求获取任务数据
function PowerRankController:reqTaskData(  )
    PowerRankTaskCmd.create()
end

function PowerRankController:ackTaskData( data )
    if data == nil then
        return
    end

    self.v_taskData = {}
    self.v_taskData.endTime = (tonumber(data.end_time) or 0) / 1000
    self.v_taskData.resetTime = (tonumber(data.reset_time) or 0) / 1000
    self.v_taskData.items = {}
    
    local function getItem(itemdata, now, max, databaseId)
        now = tonumber(now) or 0
        max = tonumber(max) or 1

        local _allBox = {}
        for i,v in ipairs(itemdata or {}) do
            table.insert(_allBox, {
                reward = v.reward, 
                state = v.status,        --0 不满足 1 领过了 2 可以领
                target = v.num, 
                rewardIndex = v.id, 
                curPro = now, 
                maxPro = max
            })
        end
        table.sort(_allBox, function (a,b)
			return atoi(a.target) < atoi(b.target) 
        end)
        for i = 1, #_allBox do
            _allBox[i].getRewardFunc = function()
                self:reqReward(_allBox[i].rewardIndex)
			end
			if i == 1 then
				_allBox[1].bottom = "0"
			else
				_allBox[i].bottom = _allBox[i - 1].target
			end
        end

        return {
            icon = CCCommonUtilsForLua:call("getPropByIdGroup","newserver_power_theme",databaseId,"icon"),
            title = CCCommonUtilsForLua:call("getPropByIdGroup","newserver_power_theme",databaseId,"desc"),
            order = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","newserver_power_theme",databaseId,"order")),
            now = now,
            max = max,
            boxs = _allBox
        }
    end

    table.insert(self.v_taskData.items, getItem(data.all, data.all_now, data.all_config_max, "40210000"))

    if data.building then
        table.insert(self.v_taskData.items, getItem(data.building, data.building_now, data.building_config_max, "40210001"))
    end

    if data.tech then
        table.insert(self.v_taskData.items, getItem(data.tech, data.tech_now, data.tech_config_max, "40210002"))
    end

    if data.base then
        table.insert(self.v_taskData.items, getItem(data.base, data.base_now, data.base_config_max, "40210003"))
    end

    if data.equip then
        table.insert(self.v_taskData.items, getItem(data.equip, data.equip_now, data.equip_config_max, "40210004"))
    end

    if data.sky_piea then
        table.insert(self.v_taskData.items, getItem(data.sky_piea, data.sky_piea_now, data.sky_piea_config_max, "40210005"))
    end

    table.sort(self.v_taskData.items, function (a, b)
        return a.order < b.order
    end)
    
    CCSafeNotificationCenter:postNotification("integratePowerRankView:updateTask")
end

function PowerRankController:getTaskData()
    return self.v_taskData
end

-- ------------------------
-- 获取奖励
local PowerRankRewardCmd = class("PowerRankRewardCmd",LuaCommandBase)
function PowerRankRewardCmd.create(id)
    local ret = PowerRankRewardCmd.new()
    ret:initWithName("newServerPower.reward")
    ret:putParam("id", CCString:create(id))
    ret:send()
end

function PowerRankRewardCmd:handleReceive(dict)
    Dprint("PowerRankRewardCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("PowerRankRewardCmd:handle error+++")
        return tbl
    end
    -- dump(tbl, 'PowerRankRewardCmd:handleReceive')
    PowerRankController.getInstance():ackReward(tbl)
    return true
end

function PowerRankController:reqReward(id)
    PowerRankRewardCmd.create(id)
end

function PowerRankController:ackReward(tbl)
    if tbl then
        if tbl.reward then
            local allRewards = {}
            for k, v in pairs(tbl.reward) do
                allRewards[#allRewards + 1] = v
            end
            createTableFlyReward(allRewards)
        end

        for _,v in ipairs(self.v_taskData.items or {}) do
            for _,vv in ipairs(v.boxs or {}) do
                if vv.rewardIndex == tbl.infoDic.id then
                    vv.state = "1"
                    break
                end
            end
        end

        local dict = CCDictionary:create()
        dict:setObject(CCString:create("integratePowerRank"), "1")
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    end
end

function PowerRankController:getTipsCount()
    local _count = 0
    if self.v_taskData then
        for _,v in ipairs(self.v_taskData.items or {}) do
            for _,vv in ipairs(v.boxs or {}) do
                if vv.state == "2" then
                    _count = _count + 1
                end
            end
        end
    end
    return _count
end

function PowerRankController:refreshTips()
    if self.isOpen() then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

-- 清理数据
function PowerRankController:purge(  )
    self.v_taskData = nil
end

return PowerRankController