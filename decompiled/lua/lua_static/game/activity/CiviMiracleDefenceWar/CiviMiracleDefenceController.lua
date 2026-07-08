--@Description: 文明奇迹保卫战控制类
--@Author: HanXiaoQiang
--@Date: 2019-12-17 11:54:56
--@LastEditTime: 2019-12-17 11:55:45
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceController = class("CiviMiracleDefenceController")
local _CiviMiracleDefenceController = nil
local CiviMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")

--协议类型处理
local MessageHandler = {}

function CiviMiracleDefenceController.getInstance()
    if nil == _CiviMiracleDefenceController then
        _CiviMiracleDefenceController = CiviMiracleDefenceController.new()
    end
    return _CiviMiracleDefenceController
end

function CiviMiracleDefenceController:ctor()
    CC_SYNTHESIZE(self, "stage", "Stage", CiviMiracleConstData.StageType.Invalid)       --当前阶段
    CC_SYNTHESIZE(self, "signed", "Signed", false)                                      --本联盟是否已报名
    CC_SYNTHESIZE(self, "activityId", "ActivityId", CiviMiracleConstData.activityId)    --守卫活动id                        
    CC_SYNTHESIZE(self, "hasMarched", "HasMarched", false)                              --玩家是否已派兵驻守         
    CC_SYNTHESIZE(self, "personalScore", "PersonalScore", 0)                            --个人积分
    CC_SYNTHESIZE(self, "allianceScore", "AllianceScore", 0)                            --联盟积分              
    CC_SYNTHESIZE(self, "hasGuided", "HasGuided", false)                                --是否已完成引导            
    CC_SYNTHESIZE(self, "maxArmsNum", "MaxArmsNum", 0)                                  --玩家最大驻守士兵出征上限
    CC_SYNTHESIZE(self, "maxTroopsNum", "MaxTroopsNum", 0)                              --本轮最多容纳队伍数量
    CC_SYNTHESIZE(self, "endTime", "EndTime", 0)                                        --活动结束倒计时
    CC_SYNTHESIZE(self, "missionProcess", "MissionProcess", 0)                          --当前关卡已解锁的最大难度
    CC_SYNTHESIZE(self, "buildMaxHP", "BuildMaxHP", 1)                                  --联盟建筑最大血槽值
    CC_SYNTHESIZE(self, "buildCurHP", "BuildCurHP", 0)                                  --联盟建筑当前血槽值
    CC_SYNTHESIZE(self, "maxRound", "MaxRound", 0)                                      --当前关卡最大防御场次
    CC_SYNTHESIZE(self, "curRound", "CurRound", 0)                                      --当前防御场次
    CC_SYNTHESIZE(self, "requestMail", "RequestMail", false)                            --当前是否在请求邮件
    CC_SYNTHESIZE(self,"curDef","CurDef",0)                                             --当前建筑值
    CC_SYNTHESIZE(self,"maxDef","MaxDef",0)                                             --最大建筑值
    --TODO
end


--@description:活动是否可以参加,判断逻辑:开关,活动对象,奇迹建筑已建完
--@param : nil
--@return: bool
function CiviMiracleDefenceController:isOpen()
    --活动数据
    if not self:getActEventObj() then
        return false
    end
    --开关    
    if not CCCommonUtilsForLua:isFunOpenByKey(CiviMiracleConstData.functionOnKey) then
        return false
    end
    --联盟奇迹未建完
    if not CiviMiracleManager.isMiracleBuildComplete() then       
        return false
    end   
    return true
end


--@description: 检查当前是否可以派兵驻守
--@param : nil
--@return: nil
function CiviMiracleDefenceController:checkCanMarch(state)
    --本联盟是否可以参与活动
    if not self:isOpen() then
        return false
    end
    --当前奇迹状态是否满足
    if not (state == AAreaState.Astate_Garrison or state == AAreaState.Astate_UnGarrison) then
        return false
    end
    --当前活动阶段,是否在已报名进入防守阶段
    if self:getStage() ~= CiviMiracleConstData.StageType.Defence then
        return false
    end
    --已经出征过不能再派部队        
    if self:getHasMarched() then
        return false
    end

    return true
end


--@description: 处理c++调用
--@param : string Dictionary
--@return: nil
function CiviMiracleDefenceController:fireEventRefByKey(key,dict)
    if nil == key or nil == dict then
        return
    end
    if key == "getStage" then
        if self:isOpen() then 
            local stage = self:getStage()
            dict:addObject(CCString:create(tostring(stage)),"stage")
        end
        return
    end
    if key == "addBuildInfoNode" then
        self:attachBuildInfoNode(dict)
        return
    end
end

--@description: 打开活动界面
--@param : nil
--@return: nil
function CiviMiracleDefenceController:openActMainView( ... )
    local view = Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceMainView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end


--@description:打开奇迹建筑部队防守详情
--@param : nil
--@return: nil
function CiviMiracleDefenceController:openDefenceDetailView()
    local view = Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceMarchDetailView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end


--@description: 打开出征界面
--@param : 世界坐标index
--@return: nil
function CiviMiracleDefenceController:openBattleView(index)
    if self:isOpen() then
        WorldController:call("openMarchDeploy", index, 1, 0, 0)
    end
end

--@description: 打开防守记录界面
--@param : nil
--@return: nil
function CiviMiracleDefenceController:openReportView( ... )
    local view = Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceReportView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end


--@description: 获取活动数据
--@param : 
--@return: activityEventObj
function CiviMiracleDefenceController:getActEventObj( )
    local actObj = ActivityController:call("getInstance"):call("getActObj", self.activityId)
    return actObj    	
end


--@description: 请求邮件
--@param : string mailUid
--@return: nil
function CiviMiracleDefenceController:requestMail(uid)
    if self.m_requestMap['MailReadCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['MailReadCmd'] = true
    MailReadCmd.create(uid):send()
end

--@description: 协议请求处理,用MessageHandler来处理协议的初始化和回调,写一个Command类就够了
--@param : MessageType请求协议类型（参考CiviMiracleConstData.MESSAGE_TYPE）
--@return: 
function CiviMiracleDefenceController:sendReqServerCmd(MessageType,params)
    if not CCCommonUtilsForLua:isFunOpenByKey(CiviMiracleConstData.functionOnKey) then
        -- LuaController:flyHint("", "", getLang("10200044"))
        return
    end
    
    if MessageHandler[MessageType] then
        local cmd = Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceCommand"):create(MessageType,MessageHandler[MessageType].callback)
        MessageHandler[MessageType].init(cmd,params)
        cmd:send()
    end
end

--@description: 解析基础数据
--@param : table,Dictionary
--@return: nil
function CiviMiracleDefenceController:parseBase(tbl,params)
    if nil ~= tbl.state then
        if tbl.state == "2" then --(服务器上阶段，0准备，1报名，2结算)
            self:setStage(CiviMiracleConstData.StageType.Result)
        else
            self:setStage(tonumber(tbl.state))
        end        
    end
    if nil ~= tbl.signed then
        self:setSigned(tbl.signed == "1")
        if self:getSigned() and self:getStage() == CiviMiracleConstData.StageType.Sign then
            self:setStage(CiviMiracleConstData.StageType.Defence)
        end
    end
    if nil ~= tbl.hasMarched then
        self:setHasMarched(tbl.hasMarched == "1")
    end
    if nil ~= tbl.personalScore then
        self:setPersonalScore(tonumber(tbl.personalScore))
    end
    if nil ~= tbl.allianceScore then
        self:setAllianceScore(tonumber(tbl.allianceScore))
    end
    if nil ~= tbl.maxArmsNum then
        self:setMaxArmsNum(tonumber(tbl.maxArmsNum))
    end
    if nil ~= tbl.endTime then
        self:setEndTime(math.floor( tonumber(tbl.endTime)/1000 ))
    end
    if nil ~= tbl.missionProcess then
        self:setMissionProcess(tonumber(tbl.missionProcess))
    end
    if nil ~= tbl.maxRound then
        self:setMaxRound(tonumber(tbl.maxRound))
    end
    if nil ~= tbl.maxHp then
        self:setBuildMaxHP(tonumber(tbl.maxHp))
    end
    if nil ~= tbl.curHp then
        self:setBuildCurHP(tonumber(tbl.curHp))
    end
    if nil ~= tbl.curRound then
        self:setCurRound(tonumber(tbl.curRound))
    end
    if nil ~= tbl.maxTroopsNum then
        self:setMaxTroopsNum(tonumber(tbl.maxTroopsNum))
    end
end

--@description: 保卫战时期在奇迹建筑上添加当前防御信息
--@param : CCDictionary
--@return: nil
function CiviMiracleDefenceController:attachBuildInfoNode(dict)
    if dict:objectForKey("parentNode") then
        batchNode = dict:objectForKey("parentNode")
    end
    if batchNode then
        local node = Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceBuildInfoNode"):create()
        if node then
            batchNode:addChild(node)
        end                
    end    
end


--@description: 检查是否已经完成过引导
--@param : nil
--@return: nil
function CiviMiracleDefenceController:checkGuideKey( )    
    if not self:getHasGuided() and FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", CiviMiracleConstData.guideKey) then
        self:setHasGuided(true)
    end
end


--@description: 
--@param : table(奇迹建筑)
--@return: nil
function CiviMiracleDefenceController:updateCiviMiracleBuildInfo(territory)
    if nil == territory or not self:isOpen() then
        return
    end
    if territory.curDef then
        self:setCurDef(atoi(territory.curDef))
    end
    if territory.maxDef then
        self:setMaxDef(atoi(territory.maxDef))
    end
end


--@description: 同步服务器推送
--@param : table
--@return: nil
function CiviMiracleDefenceController:syncServerPushData(tbl)
    local notificationBuild = false --通知世界上建筑节点信息更新
    if nil ~= tbl.curHp then
        self:setBuildCurHP(tonumber(tbl.curHp))
        notificationBuild = true
    end
    if nil ~= tbl.curRound then
        self:setCurRound(tonumber(tbl.curRound))
        notificationBuild = true
    end

    if notificationBuild then
        CCSafeNotificationCenter:postNotification(CiviMiracleConstData.refreshMiracleBuildInfo)
    end
end

-------------------------------消息处理 begin------------------------------------

--请求基础数据信息消息
MessageHandler[CiviMiracleConstData.MESSAGE_TYPE[1]] = {
    init = function (cmd,params)
        --body
    end,
    callback = function (tbl,params)
        -- dump(tbl,"hxq CiviMiracleConstData.MESSAGE_TYPE[1] tbl is ")
        CiviMiracleDefenceController.getInstance():parseBase(tbl,params)
        CCSafeNotificationCenter:postNotification(CiviMiracleConstData.refreshMainView)
        CCSafeNotificationCenter:postNotification(CiviMiracleConstData.refreshDetailNode) 
    end
}

--开启挑战
MessageHandler[CiviMiracleConstData.MESSAGE_TYPE[2]] = {
    init = function (cmd,params)        
        cmd:putParam("missionId",CCString:create(params.missionId))
    end,
    callback = function (tbl,params)
        CiviMiracleDefenceController.getInstance():parseBase(tbl,params)        
        CCSafeNotificationCenter:postNotification(CiviMiracleConstData.signSuccess)        
    end
}

--引导记录
MessageHandler[CiviMiracleConstData.MESSAGE_TYPE[3]] = {
    init = function (cmd,params)
        cmd:putParam("set",CCString:create(CiviMiracleConstData.guideKey))
    end,
    callback = function (tbl,params)        
        CiviMiracleDefenceController.getInstance():setHasGuided(true)
    end
}

--战争记录
MessageHandler[CiviMiracleConstData.MESSAGE_TYPE[4]] = {
    init = function (cmd,params) 
    end,
    callback = function (tbl,params)
        CCSafeNotificationCenter:postNotification( CiviMiracleConstData.refreshReportView,params)       
    end
}

--驻守信息
MessageHandler[CiviMiracleConstData.MESSAGE_TYPE[5]] = {
    init = function ( cmd, params )
        if params.pointId then
            cmd:putParam("pointId",CCInteger:create(params.pointId))
        else
            dump("MessageHandler[CiviMiracleConstData.MESSAGE_TYPE[5]] params.pointId is nil")
        end
    end,
    callback = function ( tbl,params )
        CCSafeNotificationCenter:postNotification(CiviMiracleConstData.refreshMarchDetailView,params)        
    end
}

--拉邮件
MessageHandler[CiviMiracleConstData.MESSAGE_TYPE[6]] = {
    init = function ( cmd, params )
        if params.uid then
            CiviMiracleDefenceController.getInstance():setRequestMail(true)
            cmd:putParam("uid",CCString:create(params.uid))
        else
            dump("MessageHandler[CiviMiracleConstData.MESSAGE_TYPE[6]] params.uid is nil")
        end
    end,
    callback = function ( tbl,params )
        CCSafeNotificationCenter:postNotification(CiviMiracleConstData.openMail,params)
        CiviMiracleDefenceController.getInstance():setRequestMail(false)      
    end
}

---------------------------------消息处理 end------------------------------------

function CiviMiracleDefenceController:purge()
    self:setStage(CiviMiracleConstData.StageType.Invalid)
    self:setSigned(false)
    self:setActivityId("")
    self:setHasMarched(false)            
    self:setPersonalScore(0)    
    self:setAllianceScore(0)
    self:setHasGuided(false)
    self:setMaxArmsNum(0)
    self:setEndTime(0)  
    self:setMissionProcess(0)
    self:setBuildMaxHP(1)
    self:setBuildCurHP(0)
    self:setMaxRound(0)
    self:setCurRound(0)   
    self:setMaxTroopsNum(0)
    self:setRequestMail(false)
    self:setCurDef(0)
    self:setMaxDef(0)   
end

return CiviMiracleDefenceController