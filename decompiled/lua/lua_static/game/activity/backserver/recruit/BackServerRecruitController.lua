--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        回归招募 控制器                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerRecruitController = class("BackServerRecruitController")

 --[[********************************************************************************************
 * getInstance                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
local _BackServerRecruitCtl_ = _BackServerRecruitCtl_ or nil
function BackServerRecruitController.getInstance()
    if  _BackServerRecruitCtl_ == nil then
        _BackServerRecruitCtl_ = BackServerRecruitController.new()
        _BackServerRecruitCtl_.actId = "57705"
    end
    return _BackServerRecruitCtl_
end

 --[[********************************************************************************************
 * checkIcon -- 确认创建icon                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:checkIcon()
    if not self:checkOpen() then
        return
    end
    
    self:tryCreateIcon()
end

 --[[********************************************************************************************
 * checkOpen -- 确认活动开启状态                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("backserver_recruit") then 
        return false
    end

    local obj = ActivityController:call("getInstance"):call("getActObj", self.actId)

	local m_startTime = nil
	if obj and obj:getProperty("startTime") then
		m_startTime = tonumber(obj:getProperty("startTime"))
	end
	if m_startTime==nil or m_startTime == 0 or getTimeStamp() < m_startTime then
		return false
	end

	local m_endTime = nil
	if obj and obj:getProperty("endTime") then
		m_endTime = tonumber(obj:getProperty("endTime"))
	end
	if m_startTime==nil or m_endTime == 0 or getTimeStamp() > m_endTime then
		return false
	end

    --如果确认活动可以打开，先加载配置表，然后拉取rewardid
    self:initConfigAndRewardInfo()

    return true
end

 --[[********************************************************************************************
 * getIconConfig -- icon配置                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:getIconConfig()
    return {iconName = "game.activity.backserver.recruit.BackServerRecruitIcon", iconType = 6, order = 2.13}
end

 --[[********************************************************************************************
 * tryCreateIcon -- 尝试创建icon                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

 --[[********************************************************************************************
 * initConfigAndRewardInfo -- 加载配置表，然后拉取rewardid                                         *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:initConfigAndRewardInfo()
    self.cfg = luaXmlController:getGroupByKey('luaxml_call_return_task')
    local rewardids = {}
    for _, v in pairs(self.cfg) do
        local reward = GlobalData:call("getCachedRewardData", tostring(v.one_reward))
        if reward == nil then
            table.insert(rewardids, v.one_reward)
        end
        if v.two_reward ~= nil then 
            local reward = GlobalData:call("getCachedRewardData", tostring(v.two_reward))
            if reward == nil then
                table.insert(rewardids, v.two_reward)
            end
        end
        if v.three_reward ~= nil then 
            local reward = GlobalData:call("getCachedRewardData", tostring(v.three_reward))
            if reward == nil then
                table.insert(rewardids, v.three_reward)
            end
        end
        if v.four_reward ~= nil then 
            local reward = GlobalData:call("getCachedRewardData", tostring(v.four_reward))
            if reward == nil then
                table.insert(rewardids, v.four_reward)
            end
        end
    end
    --拿到所有没有的奖励id，直接请求
    GlobalData:call("shared"):call("requestMultiRewardData", rewardids)
end

 --[[********************************************************************************************
 * findTaskById -- 根据任务id，查找对应的任务配置信息                                               *
 *                                                                                             *
 * PARAM                                                                                       *
 *      id: 任务唯一id                                                                          *
 *                                                                                             *
 * RETURN                                                                                      *
 *       返回配置object，如果未查询到，返回nil                                                      *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:findTaskById(id)
    if self.cfg == nil then 
        self:initConfigAndRewardInfo()
    end
    for k, v in pairs(self.cfg) do
        if k == id then 
            return v
        end
    end
    return nil
end

 --[[********************************************************************************************
 * openView -- 打开窗口                                                                         *
 *             根据玩家类型，打开不同的窗口                                                         *
 *             callReturnState 1 活跃用户 2 回归用户                                              *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:openView()
    local view = nil
    local obj = ActivityController:call("getInstance"):call("getActObj", self.actId)
    local type = obj.callReturnState
    if type == "1" then 
        view = Drequire("game.activity.backserver.recruit.BackServerRecruitView"):create()
    else
        view = Drequire("game.activity.backserver.recruit.BackServerBeRecruitView"):create()
    end
	PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openPlayerReward -- 普通游戏玩家打开 针对每个槽位的奖励界面                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:openPlayerReward(data)
    local view = Drequire("game.activity.backserver.recruit.BackServerRecruitRewardView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * parseSlotData -- 解析slotArr字段                                                             *
 *                  针对活跃玩家                                                                 *
 *                  根据服务器的slotArr字段，和配置表中数据组合成 self.slot 数据                      *
 *                                                                                             *
 *  self.slot 结构体                                                                            *
 *       slot:{                                                                                *
 *                slotId:{                                                                     *
 *                           slotId:1234                                                       *
 *                           userInfo:{}                                                       *
 *                           tasks:[                                                           *
 *                                  {                                                          *
 *                                    taskId:{                                                 *
 *                                              id,title,curNum,totalNum,geted,canget,rewardid *
 *                                            }                                                *
 *                                    taskId:{                                                 *
 *                                              id,title,curNum,totalNum,geted,canget,rewardid *
 *                                            }                                                *
 *                                  },{2星的任务数据},{3星的任务数据},{4星的任务数据}                *
 *                            ]                                                                *
 *                       },                                                                    *
 *                slotId:{}                                                                    *
 *                ...                                                                          *
 *            }                                                                                *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:parseSlotData(tbl)
    if tbl.slotArr == nil then 
        return
    end
    if self.cfg == nil then 
        self:initConfigAndRewardInfo()
    end

    --创建默认的任务数据结构，此结构在cell ui中使用
    local function createDefaultData(config, star, slotId)
        local data = {}
        data.id  = config.id
        data.title = getLang( config.title, config.target_num )
        data.curNum = 0
        data.totalNum = config.target_num
        data.geted = "0"
        data.canget = "0"
        data.star = star
        data.slotId = slotId
        return data
    end

    --根据配置表，将所有配置的任务添加到对应 1-4 星的数据中
    local function createConfigTaskData(tasks, slotId)
        for _, v in pairs(self.cfg) do
            if v.type == "1" then
                local star1task = createDefaultData(v,1,slotId)
                star1task.rewardid = v.one_reward
                tasks[1][v.id] = star1task
    
                local star2task = createDefaultData(v,2,slotId)
                star2task.rewardid = v.two_reward
                tasks[2][v.id] = star2task
    
                local star3task = createDefaultData(v,3,slotId)
                star3task.rewardid = v.three_reward
                tasks[3][v.id] = star3task
    
                local star4task = createDefaultData(v,4,slotId)
                star4task.rewardid = v.four_reward
                tasks[4][v.id] = star4task
            end
        end
    end

    --先创建默认的数据结构
    local len = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.actId, "starnum")

    self.slot = {}
    for slotId, _ in pairs(tbl.slotArr) do
        self.slot[slotId] = {}
        self.slot[slotId].slotId = slotId
        self.slot[slotId].userInfo = nil
        self.slot[slotId].tasks = {}
        for index = 1, tonumber(len) do
            local data = {}
            table.insert(self.slot[slotId].tasks, data)
        end
        createConfigTaskData(self.slot[slotId].tasks, slotId)
    end

    --根据 服务器 slotArr 字段，修改动态数据[ curNum, totalNum, canget, geted, ]
    for slotId, v in ipairs(tbl.slotArr) do
        local slot = self.slot[slotId]
        slot.id = v.id
        slot.userInfo = v.userInfo

        local star = tonumber( v.star )

        for _, task in pairs(v.taskArr) do
            for index = 1, tonumber(len) do
                local taskData = slot.tasks[index][task.taskId]
                taskData.curNum = task.process
                taskData.totalNum = task.targetNum
                if index <= star and (tonumber(task.process)>=tonumber(task.targetNum)) then 
                    taskData.canget = "1"
                end
            end

            if task.rewardStr ~= "" then 
                local getedStars = string.split(task.rewardStr, ";")
                for _, starIndex in pairs(getedStars) do
                    slot.tasks[tonumber(starIndex)][task.taskId].geted = "1"
                end
            end
        end
    end
end

 --[[********************************************************************************************
 * parseBackUserTaskData -- 解析taskArr字段                                                     *
 *                  针对回归玩家                                                                 *
 *                  根据服务器的taskArr字段，和配置表中数据组合成 self.tasks 数据                     *
 *                                                                                             *
 *  self.tasks 结构体                                                                           *
 *       tasks:{                                                                               *
 *               taskId:{                                                                      *
 *                         id,title,curNum,totalNum,geted,canget,rewardid                      *
 *                       }                                                                     *
 *               taskId:{                                                                      *
 *                         id,title,curNum,totalNum,geted,canget,rewardid                      *
 *                       }                                                                     *
 *             }                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:parseBackUserTaskData(tbl)
    if tbl.taskArr == nil then 
        return
    end
    if self.cfg == nil then 
        self:initConfigAndRewardInfo()
    end

    local function createDefaultData(config)
        local data = {}
        data.id  = config.id
        data.title = getLang( config.title, config.target_num )
        data.curNum = 0
        data.totalNum = config.target_num
        data.geted = "0"
        data.canget = "0"
        data.rewardid = config.one_reward
        return data
    end

    self.tasks = {}

    for _, task in pairs(tbl.taskArr) do
        local config = self:findTaskById( task.taskId )
        local data = createDefaultData(config)
        data.curNum = task.process
        data.totalNum = task.targetNum
        
        if task.rewardStr ~= nil and task.rewardStr ~= "" then 
            data.geted = "1"
        end
        if tonumber(task.process)>=tonumber(task.targetNum) then 
            data.canget = "1"
        end
        -- table.insert(self.tasks, data)
        self.tasks[data.id] = data
    end
end

 --[[********************************************************************************************
 * getData -- 发送 call_return.data 协议，获取模块信息                                             *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:getData(callback)
    utils.requestServer("call_return.data",nil,nil,function ( tbl )
        --活跃玩家
        self.code = tbl.code
        self:parseSlotData(tbl)
        --回归玩家
        self.bindUserInfo = tbl.bindUserInfo
        self:parseBackUserTaskData(tbl)
        --回调
        if callback then
            callback()
        end
    end)
end

 --[[********************************************************************************************
 * bindPlayer -- 发送 call_return.bind 协议，绑定 邀请码 对应的玩家                                 *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:bindPlayer(code, callback)
    utils.requestServer("call_return.bind",
        {{"code",CCString:create(code)}},nil, function ( tbl )
            self.bindUserInfo = tbl.bindUserInfo
            if callback then
                callback()
            end
    end)
end

 --[[********************************************************************************************
 * deletePlayer -- 发送 call_return.unbind 协议，解除 绑定的玩家                                   *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:deletePlayer(slotId, callback)

    local function yesUnbind()
        utils.requestServer("call_return.unbind",
            {{"slot",CCInteger:create(slotId)}},nil,function ( tbl )
                self.slot[slotId].userInfo = nil

                if callback then
                    callback()
                end
            
                --解除绑定后，发送通知，让view刷新绑定列表
                CCSafeNotificationCenter:postNotification("BACKSERVER_RECRUIT_UNBIND_PLAYER")
        end)
    end
    --365017=是否要解除绑定？
    YesNoDialog:call("showYesNoFun",getLang("365017"), cc.CallFunc:create(yesUnbind), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

 --[[********************************************************************************************
 * getReward -- 发送 call_return.award 协议，获取奖励                                             *
 *              如果玩家点击的是一键领取，则发送消息 统一更新列表                                      *
 *              如果是单独领取，则调用callback，由cell自己更新领奖按钮状态                             *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitController:getReward(rewardids, star, slot, isAll, callback)
    local taskId = ""
    for i, v in pairs(rewardids) do
        taskId = taskId..v
        if i ~= #rewardids then 
            taskId = taskId..";"
        end
    end

    utils.requestServer("call_return.award",
        {{"taskIds",CCString:create(taskId)},
        {"star",CCInteger:create(star)},
        {"slot",CCInteger:create(slot)}},nil,function ( tbl )
            if not table.isNilOrEmpty(tbl.rewardArr) then
                createTableFlyReward(tbl.rewardArr)
            else
                return
            end
            --更新本地数据
            for _, v in pairs(rewardids) do
                if self.slot then 
                    self.slot[slot].tasks[tonumber(star)][v].geted = "1"
                end
                if self.tasks then 
                    self.tasks[v].geted = "1"
                end
            end
            --发送消息或回调
            if isAll then 
                CCSafeNotificationCenter:postNotification("BACKSERVER_RECRUIT_GETREWARD_ONCE")
            else
                if callback then
                    callback()
                end
            end
    end)
end

return BackServerRecruitController