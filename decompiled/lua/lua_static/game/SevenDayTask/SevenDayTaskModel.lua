

local SevenDayTaskModel = class("SevenDayTaskModel")

function SevenDayTaskModel:create()
    local model = SevenDayTaskModel.new()
    model:initData()
    return model
end

function SevenDayTaskModel:initData()
    self.title = CCCommonUtilsForLua:getPropByIdGroup("data_config","sevenDayTask","k1")
    self.des = CCCommonUtilsForLua:getPropByIdGroup("data_config","sevenDayTask","k2")
    self.des2 = CCCommonUtilsForLua:getPropByIdGroup("data_config","sevenDayTask","k3")
    self.hero = {}

    -- k4 xxxxx;yyyyy;0.5;x;y  xxxxx所在zip包名称，yyyyy纹理名称 0.5缩放比例
    local heroStr = CCCommonUtilsForLua:getPropByIdGroup("data_config","sevenDayTask","k4")
    local heroStrs = string.split(heroStr,";")
    self.hero.heroGroup =  heroStrs[1]
    self.hero.heroSpr = heroStrs[2]
    self.hero.heroScale = tonumber(heroStrs[3])
    self.hero.heroX = tonumber(heroStrs[4])
    self.hero.heroY = tonumber(heroStrs[5])

    --<ItemSpec id="sevenDayTask" k1="52527221" k2="52527222" k3="52527223" k4="kingdom_collect" k5="sheyao_face_out;0.8;30_40"/>
    --<!--k1=标题 k2=描述dialog k3=详细dialog k4=奖励的图片 k5=spine动画名称;缩放比例;位置偏移（x_y）-->
    local k5str = CCCommonUtilsForLua:getPropByIdGroup("data_config","sevenDayTask","k5")
    if string.isNilOrEmpty(k5str) then k5str = ";0.5;0_0" end
    local k5strs = string.split(k5str,";")
    self.hero.anim = {}
    self.hero.anim.filename = k5strs[1]
    self.hero.anim.scale = tonumber(k5strs[2])
    local xy = string.split(k5strs[3],"_")
    self.hero.anim.position = ccp(tonumber(xy[1]), tonumber(xy[2]))

    --测试模拟数据
    -- self.title = "221044"
    -- self.des = "221038"
    -- self.des2 = "221030"
    -- self.hero = "hero_spine_53543_181521"

    --<ItemSpec id="3" name="10003" des="52226966" unlocktime="1" gotype="13" gotype_para="1" task_type="1" task_para="450000" task_num="50" count_type="1" rewardid="43004850"/>
    

    self.heroData = {}
    self.heroData.hero = self.hero --英雄动画
    self.heroData.status = 1 --领取按钮状态 1 未领取 ， 2 已领取，3 未解锁

    --创建7日 按钮的数据
    self.days = {}
    for i = 1, 7, 1 do
        local data = { 
            index = i, 
            status = 3, --此数据来源于服务器
            selected = false
        }
        table.insert(self.days, data)
    end
end

--根据任务id 获取条状数据
function SevenDayTaskModel:getGoTypeInfo(taskId)
    for _,v in pairs(self.tasks) do
        if v.id == taskId then 
            return { gotype=v.gotype, gotype_para=v.gotype_para }
        end
    end
end

--当前是否是最后一天
-- function SevenDayTaskModel:isLastDay()
--     return false
-- end

-- 获取ui界面所有的数据
function SevenDayTaskModel:getUIDataAll(dayIndex)
    local day = 1
    if dayIndex ~= nil then 
        day = dayIndex
    end
    local data = {
        title = self.title ,
        des = self.des,
        des2 =  self.des2,
        hero = self:getUIHeroRewardData(),
        dates = self:getUIDateDataWithAll(day),
        tasks = self:getUITaskDataWithDate(day)
    }
    return data
end

function SevenDayTaskModel:getUIHeroRewardData()
    return self.heroData
end

--获取对应天数的任务列表数据
function SevenDayTaskModel:getUITaskDataWithDate(index)
    local getRewardDatas = {}
    local canGetRewardDatas = {}
    local otherDatas = {}

    if self.dateTasks == nil then
        self.dateTasks  = {}
    end

    local day = tonumber(index)
    if self.dateTasks[day] ~= nil then
        for _,v in pairs(self.dateTasks[day]) do 
            local data = {}
            data.cur = v.cur --来源于服务器
            data.target = tonumber(v.target)
            data.taskId = v.id
            data.title = v.name
            data.des = v.des
            data.rewardId = v.rewardid
            data.getReward = v.getReward --来源于服务器
            --这里需要做一个排序
            if data.getReward then 
                table.insert(getRewardDatas, data)
            else
                if data.cur >= data.target then 
                    table.insert(canGetRewardDatas, data)
                else
                    table.insert(otherDatas, data)
                end
            end
        end
    end

    table.sort(canGetRewardDatas, function(a,b)
        return tonumber(a.taskId) < tonumber(b.taskId)
    end)

    table.sort(otherDatas, function(a,b)
        return tonumber(a.taskId) < tonumber(b.taskId)
    end)

    table.sort(getRewardDatas, function(a,b)
        return tonumber(a.taskId) < tonumber(b.taskId)
    end)
    
    local datas = {}
    table.append(datas, canGetRewardDatas)
    table.append(datas, otherDatas)
    table.append(datas, getRewardDatas)
    return datas
end

--获取所有天数的数据
function SevenDayTaskModel:getUIDateDataWithAll(selectedIndex)
    self:updateDaysState()
    for i=1,7 do
        local data = self:getUIDateDataWithDate(i)
        data.selected = false
        if selectedIndex == i then
            data.selected = true
        end
    end
    return self.days
end

--获取对应天数的数据
function SevenDayTaskModel:getUIDateDataWithDate(index)
    -- local data = { 
    --     index = index, 
    --     status = 2, --此数据来源于服务器
    --     selected=false
    -- }
    return self.days[index]
end

function SevenDayTaskModel:initTaskFromConfig(tasks)
    self.tasks = tasks 

    self.dateTasks = {}
    local rewardIds = {}
    for _,v in pairs(self.tasks) do
        local unlocktime = tonumber(v.unlocktime )
        table.insert(rewardIds, v.rewardid)
        if unlocktime == -1 then --该任务奖励为全部完成后给的英雄
            -- local rewards = arrayToLuaTable(GlobalData:call("getCachedRewardData", v.rewardid))
            -- if  table.isNilOrEmpty(rewards) then
            --     GlobalData:call("shared"):call("requestRewardData", v.rewardid)
            -- end
        else
            if v.visible == "1" then 
                if self.dateTasks[unlocktime] == nil then 
                    self.dateTasks[unlocktime] = {}
                end
                table.insert( self.dateTasks[unlocktime], { id=v.id, name=v.name, des=v.des, unlocktime=unlocktime, gotype=v.gotype, gotype_para=v.gotype_para,target=tonumber(v.task_num) ,rewardid=v.rewardid, cur=0} )
            end
        end
    end
    GlobalData:call("shared"):call("requestMultiRewardData", rewardIds)
end

-- {
-- 	regTime long 玩家的注册时间
--  finishState int 最后奖励领取标识 0、未完成 1、完成未领奖 2、已领奖
-- 	task_arr	jsonArray
-- 		id 		string 任务id
-- 		process	int    任务进度
-- 		state	int    任务状态 0、未完成 1、完成未领奖 2、已领奖
-- }
function SevenDayTaskModel:setTaskDatasFormNet(day, data)
    dump(data)
    -- self.regTime = data.regTime
    -- local regtime = data.regTime/1000
    local now = LuaController:call("getWorldTime")
    self.leftTimes = tonumber(data.activityEndTime)/1000 - now
    -- finishState int 最后奖励领取标识 0、未完成 1、完成未领奖 2、已领奖
    -- self.heroData.status = 1 --领取按钮状态 1 未领取 ， 2 已领取，3 未解锁
    self:updateHeroDataFormNet(data)

    --重新初始化任务
    local configTask = luaXmlController:getGroupByKey("luaxml_activity_sevenday_task") or {}
    local newTask = {}
    for _, taskData in pairs(data.task_arr) do
        table.find(configTask,function ( cur )
            if taskData.taskId == cur.id then 
                table.insert(newTask, cur)
            end
        end)
    end
    self:initTaskFromConfig(newTask)

    for _, taskData in pairs(data.task_arr) do
        local d, index = self:searchTaskDataWithId(taskData.taskId)
        -- local task = self.dateTasks[day][index]
        dump(d)
        dump(index)
        dump(taskData)
        if d~=nil and index~=nil and self.dateTasks[d][index] ~= nil then
            self.dateTasks[d][index].cur = tonumber(taskData.process)
            self.dateTasks[d][index].state = taskData.state
            if taskData.state == "2" then
                self.dateTasks[d][index].getReward = true
            else
                self.dateTasks[d][index].getReward = false
            end
        end
    end

    for index, v in pairs(self.days) do
        if index <= day then
            v.status = 2
        else
            v.status = 3
        end
    end
    self:updateDaysState()
end

-- 	1.taskData JsonObject 单个的任务信息状态
-- 	{
-- 		id 		string 任务id
-- 		process	int    任务进度
-- 		state	int    任务状态 0、未完成 1、完成未领奖 2、已领奖
-- 	}
-- 	2.rewards JsonArray	奖励返回信息
function SevenDayTaskModel:setTaskDataFormNet(data)
    local day, index = self:searchTaskDataWithId(data.taskData.taskId)
    -- local task = self.dateTasks[day][index]
    self.dateTasks[day][index].cur = tonumber(data.taskData.process)
    self.dateTasks[day][index].state = data.taskData.state 
    if data.taskData.state == "2" then
        self.dateTasks[day][index].getReward = true
    else
        self.dateTasks[day][index].getReward = false
    end
    self:updateDaysState()
    return self.dateTasks[day][index]
end

function SevenDayTaskModel:searchTaskDataWithId(id)
    for day, tasks in pairs(self.dateTasks) do
        for index, task in pairs(tasks) do
            if task.id == id then 
                return day, index
            end
        end
    end
    return nil,nil
end

function SevenDayTaskModel:updateDaysState()
    for index, tasks in pairs(self.dateTasks) do
        local complete = true
        for _, v in pairs(tasks) do
            if tonumber(v.cur) < v.target then 
                complete = false
            end
        end
        
        if complete and self.days[index].status ~= 3 then
            self.days[index].status = 1
        end

        self.days[index].hasReward = self:hasRewardWithDay(index)
    end

    self:updateAllTaskForHero()
end

function SevenDayTaskModel:updateAllTaskForHero()
    for _, day in pairs(self.days) do
        if day.status ~= 1 then
            return 
        end
    end
    if self.heroData.status == 3 then
        self.heroData.status = 1
    end
end

-- {
-- 	1.finishState int 最后奖励领取标识 0、未完成 1、完成未领奖 2、已领奖
-- 	2.rewards JsonArray	奖励返回信息
-- }
function SevenDayTaskModel:updateHeroDataFormNet(data)
    if data.finishState == "0" then 
        self.heroData.status = 3
    end
    if data.finishState == "1" then
        self.heroData.status = 1
    end
    if data.finishState == "2" then
        self.heroData.status = 2
    end
end

function SevenDayTaskModel:hasReward()
    for day, tasks in pairs(self.dateTasks) do
        for index, task in pairs(tasks) do
            if task.state == "1" then 
                return true
            end
        end
    end
    return false
end

function SevenDayTaskModel:hasRewardWithDay(day)
    for index, task in pairs(self.dateTasks[day]) do
        if task.state == "1" then 
            return true
        end
    end
    return false
end

function SevenDayTaskModel:updateTaskStatus(data)
    if self.dateTasks == nil then return end
    local change_arr = data.changeTaskArr or {}
    for key, value in pairs(change_arr) do
        local day, index = self:searchTaskDataWithId(value.taskId)
        if day ~=nil and index ~= nil then 
            self.dateTasks[day][index].cur = tonumber(value.process)
            self.dateTasks[day][index].state = value.state
            if self.dateTasks[day][index].state == "2" then
                self.dateTasks[day][index].getReward = true
            else
                self.dateTasks[day][index].getReward = false
            end
        end
    end
end

return SevenDayTaskModel