local SBFCController = class("SBFCController")


local _SBFCInstance = nil

local ccud = cc.UserDefault:getInstance()

function SBFCController.getInstance()
    if not _SBFCInstance then
        _SBFCInstance = SBFCController.new()
    end

    return _SBFCInstance
end
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
function SBFCController:ctor()
    registerScriptObserver(self, self.unlockMorale, "COMMERCIAL_MORALE")
    self.m_cmd = require("game.SkyBattlefield.SBFCamp.controler.SBFCCommands")

    self.m_matchPower = 0           -- 我的战力
    self.m_cId = -1                 -- 报名阵营id -1未报名 -2报名失败 
    self.m_campCoding = 0           -- 所选阵营编号 最小是1 0代表没选
    self.m_angelArray = {}          -- 当前阵营
    self.m_signRankData = 0         -- 阵营报名排行
    self.m_curHaveVote = 0          -- 当前拥有票数
    self.m_taskArr = {}             -- 任务数据
    self.m_leaderRank = {}          -- 领袖排行
    self.m_subFSM = 0
    self.m_curMainFSM = 0
    self.m_OfficialAppointment = {}  -- 官员任命数据
    self.m_appointCount = 0          -- 任命官员数量
    self.m_maxAppointCount = 0       -- 任命官员的最大数量
    self.m_myPositionToUid = {}      -- 我任命的官员
    self.m_maxUserNum = 0            -- 阵营可报名的最大值
    self.m_singInState = 0           -- 0 未报名 1报名成功 2报名未成功
    self.m_scienceInfo = {}          -- 科技信息
    self.m_currencyNum = 0
    self.m_campData = {}             -- 阵营数据
    self.m_startTime = 0             -- 当前阶段开始时间
    self.m_endTime = 0               -- 当前阶段结束时间
    self.m_campDetail = {}           -- 阵营详情数据
    self.m_electNum = 0              -- 领袖数量
    self.m_loop = 1                  -- 当前轮次
    self.m_maxLoop = 3               -- 最大轮次
    self.m_campTaskArray = {}         -- 阵营任务数据
    self.m_allCampData = {}          -- 阵营战队信息
    self.m_firstRank = {}            -- 结算期排名第一的阵营信息
    self.m_topNum = 3                -- 排行榜排名
    self.m_resetEnterTime = 0        -- 退出后再次进入该战场需要等待的时间
    --self.m_campTaskRed = "0"       -- 阵营任务红点
    self.m_signAngleType = -1        -- 报名天使类型
    self.m_enterSTime = 0            -- 日常阶段 进入战场倒计时
    -- xml 数据
    self.m_xmlStageDetail = {}
    self.m_xmlStageData = {}
    self.m_xmlScienceBase = {}
    self.m_xmlSkyFightAngle = {}     -- 天空战场 天使配置数据
    self.m_xmlSkyFightTask = {}      -- 天空战场 任务
    self.m_xmlSkyPerRankReward = {}      


    self.resetSignUpTime = 0       -- 轮次补签结束时间
    self.resetSignUpNum =  0         -- 轮次补签可补充数量
    self.resetChangeCampTime = 0    -- 轮次跟换阵营结束时间
    self.resetChangeCampNum = 0    -- 轮次跟换阵营可更换数量
    self.m_rrPeriodType = 0         -- 轮休阶段类型


    self.campChangeData = {}
    self.campChangeData.applyLimit =0
    self.campChangeData.userApplyList = {}
    self.campChangeData.changeCampNum = 0
    self.campChangeData.campApplyList = {}

    self.m_signCid = -1
end

--------地图场景--------
function SBFCController:initCamp(data)
    if data.caravan then
        for _, data in ipairs(data.caravan) do
            self:addEscortQueue(data)
        end
    end
    
    if data.curMainFSM then
        self.m_curMainFSM = tonumber(data.curMainFSM)
    end
    if data.subFSM then
        self.m_subFSM = tonumber(data.subFSM)
    end
    if data.loop then
        self.m_loop = data.loop
    end
    if data.cutTime then
        self.m_curTime = data.cutTime
    end
    if data.startTime then
        self.m_startTime = tonumber(data.startTime) 
    end
    if data.endTime then
        self.m_endTime = tonumber(data.endTime) 
    end
    if data.enterStartTime then
        self.m_enterSTime = tonumber(data.enterStartTime)
    end
    if data.angelArray then
        self.m_angelArray = data.angelArray
    end
    if data.angelType then
        self.m_angleType = data.angelType --天使类型 0-3
    end
    if data.allCampData then
        self.m_allCampData = data.allCampData
    end
    -- 结算期 排名第一的阵营信息
    if data.firstRank then
        self.m_firstRank = data.firstRank
    end
    -- 所选阵营
    if data.cId then
        self.m_cId = tonumber(data.cId)
    end
    -- 所选阵营编号
    if data.campCoding then
        self.m_campCoding = tonumber(data.campCoding)
    end
    -- 最大轮次
    if data.maxLoop then
        self.m_maxLoop = data.maxLoop
    end
    -- 战力
    if data.matchPower then
        self.m_matchPower = data.matchPower
    end
   
    -- 所有选举玩家
    if data.electArr then
        self.m_leaderRank = data.electArr
    end
    -- 模糊查询玩家
    if data.searchArray then
        self.m_searchArray = data.searchArray
    end
    -- 当前拥有票数
    if data.electVote then
        self.m_curHaveVote = data.electVote
    end
    -- 任务数据
    if data.taskArray then
        self.m_taskArr = data.taskArray
    end
    -- 已经投票了的玩家
    if data.electToUser then
        self.m_electToUser = data.electToUser
    end
    -- 领袖数量
    if data.electNum then
        self.m_electNum = data.electNum
    end
    -- 官员任命数据
    if data.campData then
        self.m_OfficialAppointment = data.campData
    end
    -- 任命官员最大数量
    if data.maxAppointCount then
        self.m_maxAppointCount = data.maxAppointCount
    end
    -- 当前任命官员数量
    if data.appointCount then
        self.m_appointCount = data.appointCount
    end
    -- 当前被任命的官员
    if data.myAppointUsers then
        self.m_myPositionToUid = data.myAppointUsers
    end
    -- 阵营可报名的最大值
    if data.maxUserNum then
        self.m_maxUserNum = data.maxUserNum
    end
    -- 科技的信息
    if data.scienceData then
        self.m_scienceInfo = data.scienceData
    end
    -- 科技当前轮次拥有资源
    if data.currencyNum then
        self.m_currencyNum = data.currencyNum
    end
    -- 阵营数据
    if data.angelType then
        self.m_campData = data
    end
    -- 报名天使类型
    if data.signAngleType then
        self.m_signAngleType = data.signAngleType
    end

    if data.topNum then
        self.m_topNum = data.topNum
    end

    if data.resetEnterTime then
        self.m_resetEnterTime = data.resetEnterTime
    end
    
if  CCCommonUtilsForLua:isFunOpenByKey("sky_fight_s5") then
        self:initRotatingRestPeriod(data)
    end
end

function SBFCController:isRRPeriod_SingUp()
    
    local isSub = (self.m_subFSM == SkyStageType.SKY_RESET) or (self.m_subFSM == SkyStageType.SKY_RESET_2)
    if  isSub and self:getRRPeriodType() ==  RRPeriodType.SING_UP and tonumber(self.m_loop) >1 then
        return true
    end

    return false  
end 


function SBFCController:isRRPeriod_ChangeCamp()
    
    local isSub = (self.m_subFSM == SkyStageType.SKY_RESET) or (self.m_subFSM == SkyStageType.SKY_RESET_2)
    if  isSub and self:getRRPeriodType() ==  RRPeriodType.CHANGE_CAMP and tonumber(self.m_loop) >1  then
        return true
    end

    return false 
end 


function SBFCController:getRRPeriodType()
     self.m_rrPeriodType =  RRPeriodType.REST
     local now  = getTimeStamp()
     if self.resetSignUpTime > 0  and  now <  self.resetSignUpTime/1000   then 
          self.m_rrPeriodType =  RRPeriodType.SING_UP
     elseif self.resetChangeCampTime > 0  and  now <  self.resetChangeCampTime/1000 and  now >   self.resetSignUpTime/1000   then
          self.m_rrPeriodType =  RRPeriodType.CHANGE_CAMP
     end 

    return self.m_rrPeriodType
end
--轮休阶段信息设置
function SBFCController:initRotatingRestPeriod(data)
     if data.resetSignUpTime and data.resetSignUpTime~= "" then
        self.resetSignUpTime = tonumber(data.resetSignUpTime) 
     end

      if data.resetSignUpNum and data.resetSignUpNum~= "" then
        self.resetSignUpNum = tonumber(data.resetSignUpNum) 
     end

      if data.resetChangeCampTime and data.resetChangeCampTime~= "" then
        self.resetChangeCampTime = tonumber(data.resetChangeCampTime) 
     end

      if data.resetChangeCampNum and data.resetChangeCampNum~= "" then
        self.resetChangeCampNum = tonumber(data.resetChangeCampNum) 
     end
     
      if data.signCid then --盘算是否为领袖
        self.m_signCid = tonumber(data.signCid) or -1
    end

    if data.position then --盘算是否为领袖
        self.position = tonumber(data.position) or 0
    end
end

function SBFCController:getCampId() 

   
    return  self:isRRPeriod_SingUp() and self.m_signCid  or self.m_cId
end 
function SBFCController:isbattlefieldLeader()
    
    return  self.position == SkyCampPosType.SKY_POS_LEADER
end 

-- 报名阵营排行
function SBFCController:initSignRankData(tbl)
    self.m_signRankData = tbl
end
-- 阵营详情数据
function SBFCController:initCampDetail(tbl)
    self.m_campDetail = tbl
end
function SBFCController:changeCampName(tbl)
    self.m_campDetail.campName = tbl.infoDic.name
end
-- 阵营任务数据
function SBFCController:initCampTaskData(tbl)
    self.m_campTaskArray = tbl.taskArray
end
-- 刷新战场阶段状态
function SBFCController:refreshSkyCurSub(tbl)
    if tbl.mainFSM then
        self.m_curMainFSM = tonumber(tbl.mainFSM)
    end
    if tbl.subFSM then
        self.m_subFSM = tonumber(tbl.subFSM)
    end
    postNotification("sky_refresh_state")
end
-- 刷新官职
function SBFCController:refreshAppointOfficer(tbl)

end
-- 刷新任务红点
function SBFCController:refreshTaskRed(tbl)
    if tbl.showRedPoint then
        self.m_campTaskRed = tbl.showRedPoint
    end
    postNotification("sky_refresh_red")
end

function SBFCController:checkCampTaskRed()
    return self.m_campTaskRed
end

function SBFCController:checkShowBattleRank()
    return self.m_curMainFSM == SkyMainStageType.SKY_SETTLEMENT or self.m_subFSM ~= SkyStageType.SKY_WAR 
end

function SBFCController:showTroopInfo(uuid)
    local marchInfo = self.marchInfos[uuid]
    if marchInfo then
        local view = Drequire("game.commercialDarts.TroopInfoView"):create(uuid)
        PopupViewController:addPopupView(view)
    end
end

function SBFCController:getCampDataById(campId)
    for key, v in pairs(self.m_allCampData) do
        if campId == v.campId then
            return v
        end
    end
    return nil
end

function SBFCController:checkSignUp(tbl)
    if self.m_subFSM == SkyStageType.SKY_PUBLICITY or self.m_subFSM == SkyStageType.SKY_COMPENSATE then
        if tbl.cId == "-1" then
            return false
        end
    end
    return true
end

function SBFCController:purge()
    self.marchInfos = {}
    unregisterScriptObserver(self, "BASEQUEUE_UI")
    unregisterScriptObserver(self, "COMMERCIAL_RECEIVE")
    self.m_signAngleType = -1
    _CommercialInstance = nil
end
-- 刷新报名阵营id
function SBFCController:refreshSginCampId(id)
    self.m_cId = id
    self.m_signAngleType = -1
    self.m_signCid = -1
end
-- 科技表
function SBFCController:getXmlScienceBase()
    if table.isNilOrEmpty(self.m_xmlScienceBase) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_science_base')
        for _,v in pairs(xmlData) do
            --table.insert(self.m_xmlScienceBase, v)
            self.m_xmlScienceBase[v.id] = v
        end
    end
    return self.m_xmlScienceBase
end
-- 根据id 获取科技信息
function SBFCController:getScienceById(id)
    self:getXmlScienceBase()
    local data = {}
    for _,v in pairs(self.m_xmlScienceBase) do
        if v.id == id then
            data = v
            break
        end
    end
    return data
end
-- 阶段表
function SBFCController:getStageData()
    if table.isNilOrEmpty(self.m_xmlStageData) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_camp_stage')
        for _,v in pairs(xmlData) do
            --table.insert(self.m_xmlStageData, v)
            self.m_xmlStageData[v.id] = v
        end
    end
    return self.m_xmlStageData
end
-- 根据类型获取阶段列表
function SBFCController:getStageByType(type,turn)
    self:getStageData()
    local data = {}
    for _,v in pairs(self.m_xmlStageData) do
        if type == 2 then
            if tonumber(v.type) == type and tonumber(v.turn) == turn then
                table.insert(data,v)
            end
        else
            if tonumber(v.type) == type then
                table.insert(data,v)
            end
        end
    end
    return data
end
-- 获取阶段详情数据
function SBFCController:getDetailById(stage)
    if table.isNilOrEmpty(self.m_xmlStageDetail) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_camp_stage_detail')
        for _,v in pairs(xmlData) do
            table.insert(self.m_xmlStageDetail, v)
        end
    end
    for _,v in pairs(self.m_xmlStageDetail) do
        if tonumber(v.stage) == stage then
            return v
        end
    end
    return nil
end
-- 天使相关数据
function SBFCController:getSkyAngleByType(type)
    if table.isNilOrEmpty(self.m_xmlSkyFightAngle) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_fight_angle')
        for _,v in pairs(xmlData) do
            self.m_xmlSkyFightAngle[v.type] = v
        end  
    end
    local info = nil
    if not table.isNilOrEmpty(self.m_xmlSkyFightAngle) then
        info = self.m_xmlSkyFightAngle[type]
    end
    return info
end

-- 任务相关数据
function SBFCController:getSkyFightTask(id)
    if table.isNilOrEmpty(self.m_xmlSkyFightTask) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_fight_task')
        for _,v in pairs(xmlData) do
            self.m_xmlSkyFightTask[v.id] = v
        end  
    end
    local info = nil
    if not table.isNilOrEmpty(self.m_xmlSkyFightTask) then
        info = self.m_xmlSkyFightTask[id]
    end
    return info
end

-- 奖励相关数据
function SBFCController:getSkyPersonalRankReward()
    if table.isNilOrEmpty(self.m_xmlSkyPerRankReward) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_personal_rank_reward')
        for _,v in pairs(xmlData) do
            self.m_xmlSkyPerRankReward[v.id] = v
        end  
    end
   
    return self.m_xmlSkyPerRankReward
end

function SBFCController:getStageById(id)
    if table.isNilOrEmpty(self.m_xmlStageData) then
        self:getStageData()
    end
    return self.m_xmlStageData[id]
end

function SBFCController:getCampName(data,type)
    local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(type)+1))
    if not angleInfo  then
        return ""
    end
    local name = data.campName and data.campName or data.name
    local campName = name == "" and data.campCoding or name
    local cId = 1
    if data.campId then
        cId = data.campId
    elseif data.cId then
        cId = data.cId
    end
    if name == "" then
        campName = getLang(angleInfo.name).."-"..campName.."#"..tostring(tonumber(cId) + 1)
    else
        campName = name.."#"..tostring(tonumber(cId) + 1)
    end
    return campName
end

-- 选举投票成功
function SBFCController:onVoteSuccess(tbl)
    for key, v in pairs(self.m_leaderRank) do
        if tonumber(v.uid) == tonumber(tbl.infoDic.uid) then
            v.vote = tostring( tonumber(v.vote) + 1)
        end
    end
    table.insert(self.m_electToUser,tbl.infoDic.uid)
    self.m_curHaveVote = self.m_curHaveVote - 1
end
-- 获取阶段结束时间
function SBFCController:getStageEndTime(stage)
    -- if table.isNilOrEmpty(self.m_xmlStageData) then
    --     self:getStageData()
    -- end
    -- local stageData = nil
    -- for _, v in pairs(self.m_xmlStageData) do
    --     if v.stage == stage then
    --         stageData = v
    --         break
    --     end
    -- end
    -- if table.isNilOrEmpty(stageData) then
    --     return 0
    -- end
    -- --获得格林尼治时间秒
    -- local function getTime(strDate)
    --     --时间格式 2022.01.17
    --     -- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
    --     local date = string.split(strDate,".")
    --     local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
    --     hour = 0, min = 0, sec = 0 })
    --     local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
    --     return time + zone
    -- end
    -- local date = string.split(stageData.day,"-")
    -- local startTime = getTime(date[1]) 
    -- local endTime = #date < 2 and getTime(date[1]) or getTime(date[2])
    -- --开始 结束时间
    -- local now = getWorldTime()
    -- local startTime = os.date("!%m.%d",startTime)
    --local endTime =  os.date("!%m.%d",endTime ) --策划要求显示
    --local isStart = now >= startTime and now < endTime
    local time = self.m_endTime/1000 -- endTime
    return time
end
-- 创建入口图标
function SBFCController:createUIIcon() 
    local normalServer = not isCrossServerNow()
    local funOpen = CCCommonUtilsForLua:isFunOpenByKey("sky_fight")
    local obj = ActivityController.getInstance():isActivityOpen("57720")
    if funOpen and (SkyBattlefieldController:isSkyBattlefield() or normalServer) and obj then
        CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face")
        CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face2")
        CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face3")
        CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face4")
        CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face5")
        CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")	
        CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build1_face")	
        CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_inner_face")
       

        local _params = {}                                           
        local cmd = SkyBattlefieldController:isSkyBattlefield() and "skyGameHandler.info" or "skyGameHandler.stateInfo"
        utils.requestServer(cmd,_params, nil, function ( tbl )
            self:initCamp(tbl) 
            if tbl.subFSM and tbl.subFSM ~= "" and  tonumber(tbl.subFSM) > SkyStageType.SKY_COMPENSATE then
                if  tbl.cId and tonumber(tbl.cId) >= 0 then
                    self:tryCreateIcon()
                elseif self:isRRPeriod_SingUp() and  (tbl.cId and tonumber(tbl.cId) < 0) then
                        self:tryCreateIcon()
                end
            else
                self:tryCreateIcon()
            end
        end )
      
    end
end


function SBFCController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function SBFCController:getIconConfig()
	return {iconName = "game.SkyBattlefield.SBFCamp.ui.SBFEnterIcon", iconType = 5,order = 6}
end

function SBFCController:getStateViewEnterSprName()
    return "sky_enter_icon"
end
function SBFCController:openMainView()
	-- local funOpen = CCCommonUtilsForLua:isFunOpenByKey("hero_challenge_monster_siege")
	-- if not funOpen then
	-- 	LuaController:flyHint("","",getLang("146313"))
	-- 	return 
	-- end
	--local normalServer = not isCrossServerNow()
	--if normalServer then
        local data = {
            curMainFSM = 1,
            subFSM = 1,
            loop = 1,
            cutTime = getWorldTime()
        }
        SBFCampCtrl.getInstance():reqCampStageInfo(data)
		
	--else
	--	LuaController:flyHint("","",getLang("683589"))
	--end
   
end
-- 更新任务状态
function SBFCController:refreshTask(taskId,state)
    for i = 1, #self.m_taskArr, 1 do
        if self.m_taskArr[i].taskId == taskId then
            self.m_taskArr[i].isReward = state
        end
    end
    CCSafeNotificationCenter:postNotification("UPDATE_TASK_RED")
end

function SBFCController:getCurrentCampType()
    if self.m_cId <= -1 then
        return self.m_angleType
    end
    for key, v in pairs(self.m_angelArray) do   
        if tonumber(v.campId) == self.m_cId then
            return key 
        end
    end
end
----------------------------------------  协议请求  -------------------------------------

-- 主界面协议
function SBFCController:reqCampStageInfo(data)
   
    self.m_cmd:reqCampStageInfo(data)
end
-- 天使阵营信息 协议
function SBFCController:reqAngelCamp(type)
    self.m_cmd:reqAngelCamp(type)
end
-- 阵营排行详情协议
function SBFCController:reqAngelCampSigUpRank(id)
    self.m_cmd:reqAngelCampSigUpRank(id)
end
-- 阵营排行详情协议
function SBFCController:reqSignIn(campId)
    self.m_cmd:reqSignIn(campId)
end
-- 阵营排行详情协议
function SBFCController:reqCancelSignIn(campId)
    self.m_cmd:reqCancelSignIn(campId)
end
-- 领袖选举数据
function SBFCController:reqLeaderElection()
    self.m_cmd:reqLeaderElection()
end
-- 请求任务数据
function SBFCController:reqTask()
    self.m_cmd:reqTask()
end
-- 选举
function SBFCController:reqVote(uid)
    self.m_cmd:reqVote(uid)
end
-- 模糊搜索
function SBFCController:reqPresentSearch(name)
    self.m_cmd:reqPresentSearch(name)
end
function SBFCController:reqScienceInfo()
    self.m_cmd:reqScienceInfo()
end
-- 科技升级
function SBFCController:reqScienceUpLevel(id)
    self.m_cmd:reqScienceUpLevel(id)
end
-- 申请官员任命面板数据
function SBFCController:reqAppointOfficerData()
    self.m_cmd:reqAppointOfficerData()
end
-- 任命官员
function SBFCController:reqAppointOfficer(cancle,id)
    self.m_cmd:reqAppointOfficer(cancle,id)
end
-- 阵营详情
function SBFCController:reqCampDetail(type)
    self.m_cmd:reqCampDetail(type)
end
-- 天空战场阵营任务
function SBFCController:reqCampTask(type)
    self.m_cmd:reqCampTask(type)
end
-- 天空战场阵营任务 领取奖励
function SBFCController:reqTaskRewardCmd(type,taskId,index)
    self.m_cmd:reqTaskRewardCmd(type,taskId,index)
end
-- 阵营改名
function SBFCController:reqCampChangeNameCmd(type,name)
    self.m_cmd:reqCampChangeNameCmd(type,name)
end

--
function SBFCController:reqCampName()
    local _params = {}
    utils.requestServer('skyGameHandler.campChangeNameQuery',_params, nil, function ( tbl )
        gNotifierCenter:trigger("camp_custom_name",tbl)
	end )
end
-- 战场阵营排行
function SBFCController:reqRankData(groupId)
    self.m_cmd:reqRankData(groupId)
end
-- 战场个人排行
function SBFCController:reqPersonData(round)
    self.m_cmd:reqPersonData(round)
end
-- 战场记录
function SBFCController:reqSkyBattleRecord() 
    local params = {}
    utils.requestServer('skyFightHandler.fightRecord', params, nil, function ( tbl )
        self.m_battleRecord = tbl --缓存一下 
        gNotifierCenter:trigger("update_battle_record",tbl)
	end )
end

-- 豪华商店
function SBFCController:reqShopData(id)
    self.m_cmd:reqShopData(id)
end

function SBFCController:reqGoddessRank(callback) 
   utils.requestServer("skyGameHandler.goddessRank", 
    nil, nil, function ( tbl )
		self.goddessRankData = tbl.angleArray
		
		if callback then
			callback(self.goddessRankData)
		end
    end ,nil) 
end 

function SBFCController:reqCampChangeData(callback) 

   if not self:isRRPeriod_ChangeCamp() then --如果不再换阵营的阶段 不同步?
        return
   end
   utils.requestServer("skyGameHandler.campChangeData", 
    nil, nil, function ( tbl )
		self.campChangeData = {}
		self.campChangeData.applyLimit = tonumber(tbl.applyLimit or 0)
        self.campChangeData.userApplyList = {}
        self.campChangeData.changeCampNum = 0
        for key, v in pairs(tbl.userApplyList or {}) do
             self.campChangeData.userApplyList[v.campId] = v
             self.campChangeData.changeCampNum = self.campChangeData.changeCampNum +1
        end
        self.campChangeData.campApplyList = tbl.campApplyList or {}
        self.campChangeData.changeCost = tbl.changeCost
      
        
		if callback then
			callback()
        else 
           gNotifierCenter:trigger("switchCampView_refreshView")
		end
    end ,nil) 
end 

function SBFCController:reqCampChangeApply(campId,callback) 
   
    local params = {
        {"campId",CCInteger:create(tonumber(campId))}
    }

	local function refreshOnFail()
		self:reqCampChangeData()
	end

  utils.requestServer("skyGameHandler.campChangeApply", 
    params, nil, function ( tbl )
		if callback then
			callback()
		else
			self:reqCampChangeData()
		end
    end ,nil, refreshOnFail) 
end 

function SBFCController:reqCampChangeReply(uuid,state,callback) 
   
     local params = {
        {"applyUid",CCString:create(uuid)},
        {"state",CCInteger:create(tonumber(state))}
    }

  utils.requestServer("skyGameHandler.campChangeReply", 
    params, nil, function ( tbl ) -- 这里成功之后要刷新一下按钮
		
		if callback then
			callback()
		end
    end ,nil) 
end

function SBFCController:reqCampChangeJoin(campId,callback) 
 
     local params = {
        {"campId",CCInteger:create(tonumber(campId))}
    }

	local function afterJoinFail()
		self:reqCampChangeData()
	end

  utils.requestServer("skyGameHandler.campChangeJoin", 
    params, nil, function ( tbl )
		CCCommonUtilsForLua:call("flyText", getLang("360462"))
		self:reqCampChangeData()
        self:requsetStageInfo()
		if callback then
			callback()
		end
    end ,nil, afterJoinFail) 
end


function SBFCController:requsetStageInfo() 
    
     local _params = {}
     local cmd = "skyGameHandler.info"
        utils.requestServer(cmd,_params, nil, function ( tbl )
            self:initCamp(tbl) 
            CCSafeNotificationCenter:postNotification("ON_CAMP_STAGE_INFO_BACK")
        end )
end 
function SBFCController:reqCampChangeLog(callback) 

  utils.requestServer("skyGameHandler.campChangeLog", 
    nil, nil, function ( tbl ) -- 这里成功之后要刷新一下按钮
        self.logArr = tbl.logArr or {}
	    gNotifierCenter:trigger("switchCampView_campChangeLog",tbl.logArr)
    end ,nil) 
end


-----------------------------
-- 官员任命成功
function SBFCController:appointOfficerSuccess(tbl)
    -- 取消任命
    if tbl.infoDic.cancel == true then
        for k ,v in pairs(self.m_myPositionToUid) do
            if tbl.infoDic.toUid == v then
                table.remove(self.m_myPositionToUid,k)
            end
        end
        self.m_appointCount = self.m_appointCount - 1
        for key, v in pairs(self.m_OfficialAppointment) do
            if v.uid == tbl.infoDic.toUid then
                v.position = tostring(SkyCampPosType.SKY_POS_NORMAL) 
                break
            end
        end
    else
        table.insert(self.m_myPositionToUid,tbl.infoDic.toUid)
        self.m_appointCount = self.m_appointCount + 1
    end

end
-- 更新官员状态
function SBFCController:updateOfficer(data)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local uid = playerInfo:getProperty("uid")
    if data.uid ~= uid then
        return
    end
    --local state = data.newPosition == "0" and SkyCampPosType.SKY_POS_OFFICIAL or SkyCampPosType.SKY_POS_NORMAL
    playerInfo:setProperty("battlefieldOfficial", tonumber( data.newPosition))
end

function SBFCController:checkCanShowView()
	
	if (self.m_subFSM <= SkyStageType.SKY_SEASON and self.m_subFSM > 0) or self.m_curMainFSM == SkyMainStageType.SKY_SETTLEMENT   then
		return true
	else
		return false
	end
end


function SBFCController:requestCampChangeLog()
    local callBack = function()
		self:reqCampChangeLog()
	end
	self:reqCampChangeData(callBack)
end 


function SBFCController:updateChangeRedPoint()

    local isRedPoint = 0
     local rootKey = "skyChangeCamp_"..PlayerInfoController:getUid()
    if self:isbattlefieldLeader() then 
        for _,v in pairs(self.campChangeData.campApplyList) do
			
		   if tonumber(v.state) == 0 then --如果还中的就展示下红点
			   isRedPoint = isRedPoint + 1
		   end 
          
        end
	else   
		 
         for _,v in pairs(self.campChangeData.userApplyList or {}) do
			if tonumber(v.state) ~= 3 then --这里只检测还没确定加入的
                local key = rootKey.."_"..v.uuid.."_"..v.state.."_"..v.uid
                local vRedPoint = ccud:getBoolForKey(key, true) --这里要判断下是否存在
                if vRedPoint then
                    isRedPoint = isRedPoint + 1
                end
			end
        end
       
	end 
    
	for _,v in pairs(self.logArr or {}) do --这里是消息
		local key = rootKey.."_"..v.uid.."_"..v.createTime
        local vRedPoint = ccud:getBoolForKey(key, true) --这里要判断下是否存在
        if vRedPoint then
            isRedPoint = isRedPoint + 1
        end
	end 
    
   return isRedPoint
    
end 

return SBFCController
