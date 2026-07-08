

local KingdomMilepostModel = class("KingdomMilepostModel")

function KingdomMilepostModel:create()
    local model = KingdomMilepostModel.new()
    model:initData()
    return model
end

--此处从配置文件读取，然后生成逻辑数据
--[[
{
        option = { 里程碑状态

        },
        stages = { 阶段
            id = "dasfsd"
            stage = "1"
            rewardid="45035622"
            name="683952"
            desc="683972"
            subTask = { 包含的任务数组
                {},{
                    id="53132102"
                    task_type="1"
                    task_para="1000"
                    task_num="100"
                    count_type="1"
                    total_star="2"
                    rewardid="45035621"
                    gotype="2"
                    gotype_para="13"
                    des="683953"
                    fix_mum="0" 
                    type="1"
                    story_des="683954" 
                    order="3" 
                    show_type="1" 1表示小，2大
                    icon
                }
            }
        }
    }
]]
function KingdomMilepostModel:initData()
    local mainCfg = luaXmlController:getGroupByKey("luaxml_kingdom_milestone_main") or {}
    -- local mainCfg = CCCommonUtilsForLua:getGroupByKey("kingdom_milestone_main") or {}
    
    self.data = {}
    self.data.stages = {}

    self.effects = {}

    for _, v in pairs(mainCfg) do
        local ef = {}
        ef.index = tonumber(v.stage)
        ef.effect_desc = v.effect_desc
        ef.effect_value = v.effect_value
        ef.effectid = v.effectid
        ef.active = false
        table.insert(self.effects, ef)

        --[[
    kingdom_milestone_main
    <ItemSpec id="53135006" stage="6" sub_mission="53132601;53132602;53132603;53132604" reward="45035622" name="683956" desc="683976" effect_desc="684066" effect_value="10" stage_grade="100;0|150;1|200;2"/>
        ]]
        local stage = {}
        stage.id = v.id
        stage.stage = v.stage
        stage.rewardid = v.reward
        stage.name = v.name
        stage.desc = v.desc
        stage.pic = v.pic
        stage.subTask = {}

        if v.stage_grade ~= nil then 
            stage.stage_grade = {}
            local gs = string.split(v.stage_grade, "|")
            for _, g in pairs(gs) do
                local gpn = string.split(g, ";")
                local gd = {}
                gd.needProgress = tonumber(gpn[1])
                gd.starNum = tonumber(gpn[2])
                table.insert(stage.stage_grade, gd)
            end
        end

        stage.leftTime = 0 --倒计时时间，来自于服务器
        stage.starNum = 0 --阶段的星星数 来自于服务器
        stage.multiple = "0.0" --奖励倍率小数 1.0 来自于服务器

        local subTasks = {}
        local subIds = string.split(v.sub_mission, ";")
        for _, t in pairs(subIds) do
            local st = self:findSubTaskConfigWithId(t)
            --[[
                    kingdom_milestone_sub
    <ItemSpec id="53132201" task_type="1" task_para="1000" task_num="100" count_type="1" total_star="2" rewardid="45035622" visible="1" fix_mum="0" task_grade="0-99;0|100-149;1|150-200;2" type="1" des="683956" story_des="683956" para="100" icon="wangguorenwu_renwu_icon2" order="1" show_type="1"/>
            ]]
            if st ~= nil and st.show == "1"  then 
                local sub = {}
                sub.id = st.id
                sub.stage = v.stage --这里存一个stage，领奖时使用
                sub.task_type = st.task_type
                sub.task_para = st.task_para
                sub.task_num = st.task_num
                -- sub.count_type = st.count_type
                sub.total_star = tonumber(st.total_star)
                sub.rewardid = st.rewardid
                -- sub.visible = st.visible
                sub.gotype = st.gotype
                sub.gotype_para = st.gotype_para
                sub.des = st.des
                sub.show_type = st.show_type
                -- sub.fix_mum = st.fix_mum
                sub.type = st.type
                sub.story_des = st.story_des
                sub.order = tonumber(st.order)
                sub.icon = st.icon
                sub.para = st.para

                if st.task_grade ~= nil then 
                    sub.task_grade = {}
                    local tgs = string.split(st.task_grade, "|")
                    for _, tg in pairs(tgs) do
                        local tgds = string.split(tg, ";")
                        local minmaxpro = string.split(tgds[1],"-")
                        local tgd = {}
                        tgd.min = tonumber(minmaxpro[1])
                        tgd.max = tonumber(minmaxpro[2])
                        tgd.starNum = tonumber(tgds[2])
                        table.insert(sub.task_grade, tgd)
                    end
                end
                

                sub.process = 0 --任务进度，数据来自于服务器
                sub.starNum = 0 --阶任务的星星数 来自于服务器 
                sub.rankRewards = {} -- {{index="1-1", rewardId="45035622"}} --任务奖励【排行版】 来自于服务器
                table.insert(subTasks, sub)
            end
        end
        --先对subtask排序
        table.sort( subTasks, function (a, b)
            return a.order > b.order
        end)

        --根据showtype分组
        local subTaskGroupIndex = 1 --这个组是啥意思呢，就是说，showtype=1小卡片形态时，2个一组，showtyp=2大长条时，1个一组
        table.insert(stage.subTask, {})
        for _, v in pairs(subTasks) do
            if v.show_type == "1" then 
                if #stage.subTask[subTaskGroupIndex] >= 2 then 
                    table.insert(stage.subTask, {})
                    subTaskGroupIndex = subTaskGroupIndex + 1
                end
                table.insert(stage.subTask[subTaskGroupIndex], v)
            end
            if v.show_type == "2" then 
                if #stage.subTask[subTaskGroupIndex] ~= 0 then 
                    table.insert(stage.subTask, {})
                    subTaskGroupIndex = subTaskGroupIndex + 1
                end
                table.insert(stage.subTask[subTaskGroupIndex], v)
                table.insert(stage.subTask, {})
                subTaskGroupIndex = subTaskGroupIndex + 1
            end
        end

        table.insert(self.data.stages, stage)
    end

    table.sort( self.effects, function (a, b)
        return a.index < b.index
    end)

end

function KingdomMilepostModel:findSubTaskConfigWithId(id)
    local subCfg = luaXmlController:getGroupByKey("luaxml_kingdom_milestone_sub") or {}
    -- local subCfg = CCCommonUtilsForLua:getGroupByKey("kingdom_milestone_sub") or {}
    for _, v in pairs(subCfg) do
        if v.id == id then 
            return v
        end
    end
    return nil
end


--[[
    协议名：kingdomtask_new.data

入参 无

返参

名称	类型	约束	注释
stageArray	...		阶段列表数据
id	String		kingdom_milestone_main.xml|id
stage	int		阶段序号
status	int	可选	状态 0.未开启 1.进行中 2.已结束
startTime	long	可选	开始时间
endTime	long	可选	结束时间
degree	int		阶段完成度
star	int		阶段评星
rewardStatus	int		阶段奖励领奖状态 0 未领奖 1 能领奖 2 已领奖
isCurStage	bool		是否是正在进行的阶段
isMaxStage	bool		是否是最后一个阶段
rewardConfig	String		阶段奖励配置 450240012
multiple	String		奖励倍率小数 1.0
--------------------------------------------------
taskArray	...		任务列表数据
taskId	String		任务id
process	long	可选	任务进度
leftTimes	long	可选	任务结束时间
state	int	可选	任务状态 0未完成 1已完成未领奖 2已领奖
isReceived	bool		任务领奖状态 true已领奖
taskDegree	int		完成度
taskStar	int		达成的星
rankReward        String         排行奖励1-1;rewardId|2-3;rewardId
--------------------------------------------------
stageBuffArr	...		王国buff列表数据
stageId	int		阶段id
stageBuff	String		阶段buff 格式作用号;数值 66;20|22;30
stageBuffEndTime	long		阶段buff结束时间戳
stageBuffActive	bool		阶段buff是否激活
]]
function KingdomMilepostModel:updateDataFromNet(netData)
    if #self.data.stages==0 then 
        self:initData()
    end
    --此处服务器数据进行赋值
    dump(netData)

    local now = GlobalData:call("getWorldTime")
    local tempStage = {}
    --------------------- stage --------------------
    for _, netStage in pairs(netData.stageArray) do
        local stage = self:findMainStageWithId(netStage.id)
        if stage ~= nil then 
            stage.status = tonumber(netStage.status) --状态 0.未开启 1.进行中 2.已结束 |
            stage.startTime = tonumber(netStage.startTime)
            stage.endTime = tonumber(netStage.endTime)
            stage.degree = tonumber(netStage.degree)
            stage.starNum = tonumber(netStage.star) --阶段的星星数 来自于服务器
            stage.rewardStatus = tonumber(netStage.rewardStatus)
            stage.isCurStage = (netStage.isCurStage == "1")
            stage.isMaxStage = ( netStage.isMaxStage == "1")
            stage.rewardConfig = netStage.rewardConfig --这个服务器发送了，但是本地目前是从配置表读取奖励信息
            stage.multiple = tonumber(netStage.multiple) --奖励倍率小数 1.0 来自于服务器
            stage.leftTime = stage.endTime/1000 - now --倒计时时间，来自于服务器

            --------------------- subtask --------------------
            for _, netTask in pairs(netStage.taskArray) do
                local task = self:findSubTaskDataWithID(netTask.taskId)
                if task ~= nil then 
                    task.process = tonumber(netTask.process)
                    task.leftTimes = tonumber(netTask.leftTimes)
                    task.state = tonumber(netTask.state)
                    task.isReceived = (netTask.isReceived == "1" )
                    task.taskDegree = tonumber(netTask.taskDegree)
                    task.starNum = tonumber(netTask.taskStar)
                    task.leftTime = stage.leftTime -- task.leftTimes/1000 - now   - 每个阶段有多个任务，共享一个任务倒计时。
                
                    task.rankRewards = {} -- {{index="1-1", rewardId="45035622"}} --任务奖励【排行版】 来自于服务器
                    local rrs = string.split(netTask.rankReward,"|")
                    for _, rr in pairs(rrs) do
                        local r = {}
                        local index_rid = string.split(rr,";")
                        r.index = index_rid[1]
                        r.rewardId = index_rid[2]
                        table.insert(task.rankRewards, r)
                    end
                end
            end

            table.insert(tempStage, stage)
        end
    end

    self.data.stages = tempStage

    --------------------- buff --------------------
    for _, netEff in pairs(netData.stageBuffArr) do
        local ef = self:findEffectByStage(tonumber(netEff.stageId))
        if ef ~= nil then 
            ef.effectid = netEff.stageBuff
            ef.stageBuffEndTime = tonumber(netEff.stageBuffEndTime)/1000 - now
            ef.active = (netEff.stageBuffActive == "1")
        end
    end

    --进行排序
    table.sort( self.data.stages, function (a, b)
        return a.stage < b.stage
    end)
end

function KingdomMilepostModel:hasCanGetReward()
    dump("是否有奖励能领取")
    dump( self.data.stages )
    if self.data.stages == nil then return false end
    for _, v in pairs(self.data.stages) do
        if v.rewardStatus==1 and v.status ~= 0 then 
            return true
        end
    end
    return false
end

function KingdomMilepostModel:findEffectByStage(stage)
    for _, ef in pairs(self.effects) do
        if ef.index == stage then 
            return ef
        end
    end
    return nil
end

function KingdomMilepostModel:findMainStageWithId(id)
    for _, v in pairs(self.data.stages) do
        if v.id == id then 
            return v
        end
    end
    return nil
end
function KingdomMilepostModel:findSubTaskDataWithID(id) 
    for _, v in pairs(self.data.stages) do
        for _, sts in pairs(v.subTask) do
            for _, st in pairs(sts) do
                if st.id == id then 
                    return st 
                end
            end
        end
    end
    return nil
end

function KingdomMilepostModel:findMainStageWithStage(s)
    for _, v in pairs(self.data.stages) do
        if v.stage == s then 
            return v
        end
    end
    return nil
end

function KingdomMilepostModel:stageRewardGetted( netStage )
    local stage = self:findMainStageWithStage(tostring(netStage))
    if stage ~= nil then 
        stage.rewardStatus = 2
    end
end

function KingdomMilepostModel:subTaskRewardGetted(taskId)
    local task = self:findSubTaskDataWithID(taskId)
    if task ~= nil then 
        task.isReceived = true
    end
end

function KingdomMilepostModel:getUIData()
    return {stages = self.data.stages}
end

function KingdomMilepostModel:getGainUIData()
    return {des = "683917",effects = self.effects}
end

function KingdomMilepostModel:getTaskDetailsUIData(taskId)
    return self:findSubTaskDataWithID(taskId)
end

function KingdomMilepostModel:getStageUIDataWithStage(stage)
    for _, v in pairs(self.data.stages) do
        if v.stage == stage then 
            return v
        end
    end
    return nil
end

function KingdomMilepostModel:findPrevStage()
    local prev
    for _, v in pairs(self.data.stages) do
        if v.isCurStage and v.isMaxStage and v.status == 2 then 
            return v
        end
        if v.isCurStage then 
            return prev
        end
        prev = v
    end
end

function KingdomMilepostModel:hasRewardWithStageLeftOrRight(stage, lr)
    if stage == 1 and lr == -1 then 
        return false
    end
    if stage == #self.data.stages and lr == 1 then 
        return false
    end
    --左侧
    if lr == -1 then 
        for index = stage-1, 1,-1 do
            local v = self.data.stages[index]
            if v.rewardStatus == 1 then return true  end
            for _, sts in pairs(v.subTask) do
                if sts.state == 1 then return true end
            end
        end
        return false
    end
    --右侧
    if lr == 1 then 
        for index = stage+1,#self.data.stages do
            local v = self.data.stages[index]
            if v.rewardStatus == 1 then return true  end
            for _, sts in pairs(v.subTask) do
                if sts.state == 1 then return true end
            end
        end
        return false
    end
    return false
end

return KingdomMilepostModel