--@Description: 骑士活动框架数据控制类
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-26 11:28:39

local KnightActivityController = class("KnightActivityController")
local __instance

local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function KnightActivityController:getInstance( )
    if __instance == nil then
        __instance = KnightActivityController.new()
    end
    return __instance
end

function KnightActivityController:purge( )
    for k,v in pairs(self._subActivityCtlTbl or {}) do
        v:purge()
    end
    __instance = nil
end

function KnightActivityController:ctor( )
    CC_SYNTHESIZE(self,"_configId","ConfigId","") --配置id
    CC_SYNTHESIZE(self,"_phase","Phase",0)      --第几期
    CC_SYNTHESIZE(self,"_stage","Stage",0)      --流程阶段
    CC_SYNTHESIZE(self,"_state","State",KnightActConstData.ActState.NotOpen)--状态 0 未开启 1 进行中
    CC_SYNTHESIZE(self,"_startTime","StartTime",0) --开始时间
    CC_SYNTHESIZE(self,"_stageStartTime","StageStartTime",0) --下一阶段开始时间
    CC_SYNTHESIZE(self,"_endTime","EndTime",0) --结束时间
    CC_SYNTHESIZE(self,"_hasDailyRwd","HasDailyRwd",true) --今天的每日宝箱是否已领取
    CC_SYNTHESIZE(self,"_dailyRwdId","DailyRwdId","") --今天的每日宝箱是否已领取
    CC_SYNTHESIZE(self,"_progressData","ProgressData",nil) --进度条奖励
    CC_SYNTHESIZE(self,"_knightScoreValue","KnightScoreValue",0) --骑士荣誉积分
    CC_SYNTHESIZE(self,"_knightStageData","KnightStageData",{}) --骑士活动往期历史数据
    self._subActivityCtlTbl = {} --子活动数据控制类
    self._redDotState = false --总积分进度条是否有可领奖标志
end

function KnightActivityController:initData( )
    if not self.hasInit and self:checkIsOpen() then
        --请求流程基础数据        
        self:reqBaseData()
        --请求骑士等级数据
        local _ctl = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
        _ctl:reqBaseData()
        self.hasInit = true
    end
end

--@desc:处理c++调用
function KnightActivityController:fireEventRefByKey(key,dict)
    if nil == key or nil == dict then
        return
    end
    --获取icon
    if key == "addRankIcon" then        
        local node = dict:objectForKey("node")
        if not self:checkIsOpen() then
            node:setVisible(false)
            return
        end
        local _ctl = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
        local icon,name = _ctl:getRankIconAndName()
        local size = node:getContentSize()
        CCLoadSprite:call("loadDynamicResourceByName", KnightActConstData.dynamicRes.main)
        local iconSpr = utils.getSafeSprite(icon..".png","ativity_icon_beiyong.png")
        if iconSpr then
            CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, size.width, true)
            iconSpr:setPosition(ccp(size.width/2, size.height/2))
            node:addChild(iconSpr)
        end
        return
    elseif key == "openInfoPanel" then
        local view = Drequire("game.knightActivity.mainView.KnightActInfoPanel").new()
        if view then
            PopupViewController:addPopupView(view)            
        end
        return
    end
end

function KnightActivityController:checkIsOpen( )    
    if isCrossServerNow() then
		return false
	end
    if nil ~= self._mainFunOn then
        return self._mainFunOn
    else
        self._mainFunOn = CCCommonUtilsForLua:isFunOpenByKey(KnightActConstData.mainFunKey)
    end
    return self._mainFunOn
end

--@description: 请求骑士活动当前基础数据，阶段，时间，包含哪些子活动
--@param : nil
--@return: nil
function KnightActivityController:reqBaseData( )
    if isCrossServerNow() then
		return
	end
    utils.requestServer(KnightActConstData.COMMAND.reqKnightBase, {}, nil, function(data)
        self:parseBaseData(data)      
    end)
end

--@description: 解析骑士活动框架数据
--@param : table
--@return: nil
function KnightActivityController:parseBaseData(tbl)
    -- dump(tbl,"hxq KnightActivityController:parseBaseData tbl is ")
    --往期积分数据
    if tbl.stages then
        self:setKnightStageData(tbl.stages)
    end
    local info = tbl.activityStateInfo
    --主活动第几个阶段
    if info.stageInfo and info.stageInfo.stage then
        self:setStage(tonumber(info.stageInfo.stage))
    end

    --状态(整个骑士系统的，0-未开始 1-进行中)
    if info.state then
        self:setState(tonumber(info.state))
    end
    --准备中(stageInfo.state 0-进行中 1-准备中 2-已结束)
    if info.stageInfo and info.stageInfo.state then
        if tonumber(info.stageInfo.state) ~= 0 and self:getState() == KnightActConstData.ActState.Running then
            self:setState(KnightActConstData.ActState.Prepare)
        end
    end
    --下一阶段开始时间 endTime
    if info.stageInfo and info.stageInfo.stageStartTime then
        self:setStageStartTime(tonumber(info.stageInfo.stageStartTime)/1000)
    end 
    -- --下一阶段开始时间 endTime
    if info.stageInfo and info.stageInfo.endTime then
        if atoi(info.stageInfo.state) == 0 then
            self:setStageStartTime(tonumber(info.stageInfo.endTime)/1000)
        end
    end       
    --开始时间
    if info.startTime then
        self:setStartTime(tonumber(info.startTime)/1000)
    end
    --结束时间
    if info.endTime then
        self:setEndTime(tonumber(info.endTime)/1000)
    end
    --流程id
    if info.configId then
        self:setConfigId(info.configId)
    end
    --子活动信息
    if tbl.activityInfo and tbl.activityInfo.subInfos then
        self:parseSubActData(tbl.activityInfo.subInfos)
    end
    --每日宝箱
    local t = tbl.stageRewardInfo
    if t and t.dailyInfo then
        self:setHasDailyRwd(t.dailyInfo.isReward == "1")
        self:setDailyRwdId(t.dailyInfo.reward)
    end
    --hasReward
    if tbl.hasReward then
        self._redDotState = tbl.hasReward == "1"
    else
        self._redDotState = false
    end
    --积分进度条
    self:parseScoreData(t)

    --是否需要通知主界面创建node
    if self.m_openInfoFlag then
        self.m_openInfoFlag = false
        CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.openKnightActInfoView)
    end
    
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateKnightBase)
end

--解析子活动状态数据
function KnightActivityController:parseSubActData(data)    
    self._subActivityCtlTbl = {}
    local subXMLTbl = CCCommonUtilsForLua:getGroupByKey(KnightActConstData.XMLConfig.subActivity)
    self._currentIndex = -1
    for k,v in pairs(data) do
        local _type = tonumber(v.type)
        local _id = v.configId
        local path = KnightActConstData.ActType2File[_type]
        if not string.isNilOrEmpty(path) then
            local ctl = require(path):getInstance()
            ctl:parseXMLData(subXMLTbl[_id])
            ctl:parseServerData(v)
            self._subActivityCtlTbl[_id] = ctl
            if ctl:getObjIndex() > self._currentIndex and ctl:checkOpen() then
                self._currentIndex = ctl:getObjIndex()
            end
        end
    end
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateRedDotNum)
end

--@desc:获取每日宝箱奖励
function KnightActivityController:getDailtRwd( )
    if isCrossServerNow() then
		return
	end
    if self:getHasDailyRwd() then
        return
    end
    utils.requestServer(KnightActConstData.COMMAND.getdailyReward, {}, nil, 
        function(data)
            local rewardArr = data.rewards
            if rewardArr then
                GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(rewardArr), true)
            end
            self:setHasDailyRwd(true)
            self._redDotState = false
            CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateKnightBase) 
            CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateRedDotNum)         
        end
    )
end

--解析积分面板数据
function KnightActivityController:parseScoreData(tbl)
    self:setProgressData({})
    if not tbl then
        return 
    end
    --积分数据
    if not tbl.processInfo or not tbl.processInfo.process then
        return
    end
    local data = tbl.processInfo.process
    --积分进度条奖励，数据处理
    local progressData = {}
    local _process = nil

    local maxScore = atoi(data[#data].need)
    for k,v in ipairs(data) do              
        local _targetNum = tonumber(v.need)
        _process = tonumber(v.now)
        local _state = 0        
        if atoi(v.state) == 1 then
            _state = "1"
        else
            _state = _process >= _targetNum and "2" or "0"
        end
        local _rewardId = v.rewardId
        local _rewardIndex = k - 1  
        table.insert(progressData,{
            reward = _rewardId, 
            state = _state, 
            target = _targetNum, 
            rewardIndex = _rewardIndex, 
            curPro = _process, 
            maxPro = maxScore+1
        })
    end
    self:setKnightScoreValue(atoi(_process))
    local function sortfunc(a,b)
        return tonumber(a.target) < tonumber(b.target) 
    end

    if progressData and #(progressData) > 0 then
        table.sort(progressData, sortfunc)
        local len = #(progressData)
        for i = 1, len do --插入bottom数据
            progressData[i].getRewardFunc = function()
                self:getProcessRwd(progressData[i].rewardIndex)
            end
            if i == 1 then
                progressData[1].bottom = "0"
            else
                progressData[i].bottom = progressData[i - 1].target
            end
        end
    end
    self:setProgressData(progressData)
end

--@desc:获取主界面上的进度条奖励
function KnightActivityController:getProcessRwd(processIndex)
    local stage = self:getStage()
    local index = -1
    utils.requestServer(KnightActConstData.COMMAND.getProgressRwd, {{"stage",CCInteger:create(stage)},{"index",CCInteger:create(index)},{"processIndex",CCInteger:create(processIndex)}}, nil, 
        function(data)
            local rewardArr = data.reward
            if rewardArr then
                GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(rewardArr), true)
            end
            local t = self:getProgressData()
            t[processIndex+1].state = "1"
            local count = 0
            for k,v in pairs(t) do
                if v.state == "2" then
                    count  = count + 1
                end
            end
            self._redDotState = count > 0
            CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateRedDotNum)          
        end
    )
end

--@description:打开骑士活动框架主界面 
--@param : nil
--@return: nil
function KnightActivityController:openMainView(index)
    if FunOpenController:isUnlock("fun_knightHall", true) then
        if isCrossServerNow() then
            LuaController:flyHint("","",getLang("137705"))
            return
        end
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local _file = rootPath .. "KnightActivity.plist"    
        if not cc.FileUtils:getInstance():isFileExist(_file) then
            LuaController:flyHint("","",getLang("E100091"))
            return
        end
        CCLoadSprite:call("loadDynamicResourceByName", KnightActConstData.dynamicRes.main)
        local view = Drequire("game.knightActivity.KnightActivityView"):create(index)
        if view then
            PopupViewController:addPopupInView(view)   
        end
    end
end

function KnightActivityController:openActDailyView()
    self:reqBaseData()
    self.m_openInfoFlag = true
end

--@description: 判断某个子活动当前是否可以打开
function KnightActivityController:checkIsSubActOpening(id)
    if not self._subActivityCtlTbl[id] then
        return false
    end
    return self._subActivityCtlTbl[id]:checkOpen()
end

--@description: 打开积分面板界面
function KnightActivityController:openScoreViewById(id)
    if not self._subActivityCtlTbl[id] then
        return
    end
    local view = Drequire("game.knightActivity.KnightActivityScoreView"):create(self._subActivityCtlTbl[id])
    if view then
        PopupViewController:addPopupInView(view)   
    end
end
--@desc: 积分面板界面上主题内容节点
function KnightActivityController:getScoreViewNode(id, viewSize)
    if not self._subActivityCtlTbl[id] then
        return
    end
    local node = self._subActivityCtlTbl[id]:getScoreViewNode(viewSize)
    return node
end

function KnightActivityController:getSubActControllerById(id)
    if self._subActivityCtlTbl[id] then
        return self._subActivityCtlTbl[id]
    end
end

function KnightActivityController:reqPanelDataById(id)
    local ctl = self._subActivityCtlTbl[id]
    ctl:reqPanelBaseData()
end

--打开商城
function KnightActivityController:openStoreView( )
    if CCCommonUtilsForLua:isFunOpenByKey("knight_arena_mall") then
        local view = Drequire("game.knightActivity.mall.KnightActDelegateView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164560"))        
    end
end

--@description: 打开某个子活动界面（全屏界面）
--@param : 子活动id，类型
--@return: nil
function KnightActivityController:openSubViewById(id)
    if self._subActivityCtlTbl[id] then
        local ctl = self._subActivityCtlTbl[id]
        ctl:openMainView()
    end
end

--@description: 获取当前阶段各个子活动数据
function KnightActivityController:getSubActivityData()
    return self._subActivityCtlTbl
end

--获取骑士主界面内容上的小红点状态
function KnightActivityController:getRedDotNum()
    if not self:checkIsOpen() or self:getStage() < 1 then
        return 0
    end
    --总积分和各个子活动
    if self._redDotState then
        return 1
    end
    --每日宝箱
    if not self:getHasDailyRwd() then
        return 1
    end
    --各个子活动
    for k,v in pairs(self._subActivityCtlTbl) do
        if v:getRedDotNum() > 0 then
            return 1
        end
    end
    return 0
end

--@desc: 处理推送
--@key:关键字
--@data: 推送数据
function KnightActivityController:parsePushBaseEvent(key,data)
    -- dump(data,"hxq KnightActivityController:parsePushBaseEvent key is " .. key.. " and data is ")
    local subCtl = nil
    if data.configId then
        subCtl = self:getSubActControllerById(data.configId)
    end
    if key == "team.info" and subCtl then
        subCtl:parseTeamData(data)
    elseif key == "team.kicked" and subCtl then
        subCtl:parseTeamKicked(data)
    elseif key == "team.cancelMatch" and subCtl then
        subCtl:parseCancelMatch(data)
    elseif key == "team.fight" and subCtl then
        subCtl:parseMatchFight(data)
    elseif key == "team.reqExchangePos" and subCtl then
        subCtl:getReqExchangePos(data)
    elseif key == "team.rejectExchangePos" and subCtl then
        subCtl:rejectExchangePos(data)
    elseif key == "team.syncPos" and subCtl then
        subCtl:syncPlayerPos(data)     
    elseif key == "player.ready" and subCtl then
        subCtl:syncPlayerReadyState(data)
    elseif key == "team.ready" and subCtl then
        subCtl:reqFightResult()
    end
end

return KnightActivityController