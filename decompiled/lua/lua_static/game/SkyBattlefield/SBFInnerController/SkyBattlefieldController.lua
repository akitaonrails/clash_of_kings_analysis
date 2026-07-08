
--天空战场内管理类
local SkyBattlefieldController = class("SkyBattlefieldController")

SkyBattlefieldController.BuildState = {
    normal           = 0,       -- 正常
	destroying         = 1,       -- 摧毁中
	destroy       = 2,       -- 完全摧毁
    goddsOcc   = 3, --女神站位
    Occupying  =4, -- 占领中
    Occupied = 5,--已经占领
    Ruins = 6,--废墟
}

local colorArr = 
{
    ["1"] = cc.c3b(63,123,88),
    ["2"] = cc.c3b(189,147,23),
    ["3"] = cc.c3b(149,75,37),
    ["4"] = cc.c3b(62,55,166),
}


-------------------------------------------- 离开国战服协议 --------------------------------------------
local SKYBATTLEFIELD_LEAVE_COMMAND = "skyGameHandler.leave"
local SkyBattlefieldLeaveCommand = class("SkyBattlefieldLeaveCommand", LuaCommandBase)

function SkyBattlefieldLeaveCommand.create()
    local ret = SkyBattlefieldLeaveCommand.new()
    ret:initWithName(SKYBATTLEFIELD_LEAVE_COMMAND)
    ret:putParam("test", CCBool:create(true))
    return ret
end

function SkyBattlefieldLeaveCommand:handleReceive(dict)
    MyPrint("SkyBattlefieldLeaveCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= SKYBATTLEFIELD_LEAVE_COMMAND then
        MyPrint("SkyBattlefieldLeaveCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("SkyBattlefieldLeaveCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)   
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end

    SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
    GameController:call("crossServerHandler", params, true)
    
    return true
end
-------------------------------------------- 离开国战服协议 --------------------------------------------
-------------------------------------------- 进入国战服协议 --------------------------------------------
local SKYBATTLEFIELD_ENTER_COMMAND = "skyGameHandler.enter"
local SkyBattlefieldEnterCommand = class("SkyBattlefieldEnterCommand", LuaCommandBase)

function SkyBattlefieldEnterCommand.create()
    local ret = SkyBattlefieldEnterCommand.new()
    ret:initWithName(SKYBATTLEFIELD_ENTER_COMMAND)
    ret:putParam("test", CCBool:create(true))
    return ret
end

function SkyBattlefieldEnterCommand:handleReceive(dict)
	
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= SKYBATTLEFIELD_ENTER_COMMAND then
    	
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
     
        return true
    end
    params = tolua.cast(params, "CCDictionary")
  
    local tbl = dictToLuaTable(params)   

    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        if tbl.errorCode == "E100293" then -- 伤兵治疗跳转到急救帐篷
            PopupViewController:call("forceClearAll", true)
            CCCommonUtilsForLua.jumpToTarget(1, "411000")
        end
        return true
    end
    
    SceneController:call("setChangeSceneType", BattleChangeType.SkyBattlefield)
    GameController:call("crossServerHandler", params, true)
    return true
end



---------------------------个人任务数据---------------------------
local NationalWarPersonalTaskInfoMsg = "newtask.info"
local NationalWarPersonalTaskInfoCmd = class("NationalWarPersonalTaskInfoCmd", LuaCommandBase)
function NationalWarPersonalTaskInfoCmd.create(callBack)
    dump("NationalWarPersonalTaskInfoCmd.create+++")
    local ret = NationalWarPersonalTaskInfoCmd.new()
    ret._callBack = callBack
    ret:initWithName(NationalWarPersonalTaskInfoMsg)
    ret:putParam("type", CCString:create("123")) -- 临时用
    return ret
end

function NationalWarPersonalTaskInfoCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("NationalWarPersonalTaskInfoCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("NationalWarRemoveWait")
        return tbl
    end

    CCSafeNotificationCenter:postNotification("NationalWarPersonalTaskInfoMsg", params)
    return true
end

---------------------------集结次数---------------------------
local AssembleTimesCmdMsg = "skyFightHandler.campGatherNum"
local AssembleTimesCmd = class("AssembleTimesCmd", LuaCommandBase)
function AssembleTimesCmd.create()
    dump("AssembleTimesCmd.create+++")
    local ret = AssembleTimesCmd.new()
    ret:initWithName(AssembleTimesCmdMsg)
    return ret
end

function AssembleTimesCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("AssembleTimesCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("AssembleTimesMsg", params)
    return true
end

function SkyBattlefieldController:reqAssembleTimes()
    local cmd = AssembleTimesCmd.create()
    cmd:send()
   
end

function SkyBattlefieldController:reqPersonalTaskInfo()
    local function callBackFunc( tbl )
    end
    
    local cmd = NationalWarPersonalTaskInfoCmd.create(callBackFunc)
    cmd:send()
end
---------------------------------------------------------

---------------------------个人任务领奖---------------------------
local NationalWarGetPersonalTaskRewardMsg = "newtask.reward"
local NationalWarGetPersonalTaskRewardCmd = class("NationalWarGetPersonalTaskRewardCmd", LuaCommandBase)
function NationalWarGetPersonalTaskRewardCmd.create(id)
    dump("NationalWarGetPersonalTaskRewardCmd.create+++")
    local ret = NationalWarGetPersonalTaskRewardCmd.new()
    ret:initWithName(NationalWarGetPersonalTaskRewardMsg)
    ret:putParam("type", CCString:create("123")) -- 临时用
    ret:putParam("taskId", CCInteger:create(id))
    return ret
end

function NationalWarGetPersonalTaskRewardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("NationalWarGetPersonalTaskRewardCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("NationalWarRemoveWait")
        return tbl
    end

    CCSafeNotificationCenter:postNotification("NationalWarGetPersonalTaskRewardMsg", params)
    if tbl.reward then
		createTableFlyReward(tbl.reward)
	end
    return true
end

function SkyBattlefieldController:getPersonalTaskReward(taskId)
    local cmd = NationalWarGetPersonalTaskRewardCmd.create(taskId)
    cmd:send()
end
---------------------------------------------------------

-----------------------------------------------------------------

---------------------------------------------------------


local _SkyBattlefieldController_ = _SkyBattlefieldController_ or nil
function SkyBattlefieldController.getInstance()
    if not _SkyBattlefieldController_ then
        _SkyBattlefieldController_ = SkyBattlefieldController.new()
    end
    return _SkyBattlefieldController_
end

function SkyBattlefieldController:ctor()
   self.sky_build_data  = {}
   self.unMoveAreas = {}
   self.publicAreas = {}
   self.myCampId =   -1
   self.currentStage =  -1
   self.myDirection = -1
   self.atkBossNum  = -1

   self.freeMoveNum  = -1
   
   self.killEffectInfo = {}
end





function SkyBattlefieldController:purge()
    self.sky_build_data = nil 
    self.myCampId =   -1
    self.currentStage =  -1
    self.myDirection = -1
    self.atkBossNum  = -1
    self.freeMoveNum  = -1
    self.publicAreas = {}
    self.unMoveAreas = {}
end


function SkyBattlefieldController:setSkyBuildData(sky_build_data)
    self.sky_build_data = {}
    for _,build in pairs(sky_build_data) do 
        self.sky_build_data[build.index] = build 
    end 
    self:chcekUnMoveAreas()
    self:chcekPublicMoveAreas()
   -- self:getPNCConfig()
end

function SkyBattlefieldController:initFinish()
    SBFMController.getInstance().isInit = true 
    SBFEController.getInstance().isInit = true 
end 

function SkyBattlefieldController:updateSkyBuildData(sky_build_data)
    
    if  not sky_build_data then 
        return 
    end 
    if  not self.sky_build_data then 
        self.sky_build_data = {}
    end 
    
    self.sky_build_data[sky_build_data.index] = sky_build_data

     if tonumber(sky_build_data.pointType)  == WorldCityType.SKYBATTLEFIELD_INNER_GATE 
        or tonumber(sky_build_data.pointType)  == WorldCityType.SKYBATTLEFIELD_OUTER_GATE then
            self:chcekUnMoveAreas()
            self:chcekPublicMoveAreas()
     end 
     
     self:updateMarchInfo(sky_build_data)
end


function SkyBattlefieldController:updateMarchInfo(tbl)
    
  
    if tbl.uuid and tbl.uuid ~= "" then 

       if  tonumber(tbl.pointType)  == WorldCityType.SKYBATTLEFIELD_STRONGPOINT 
            or  tonumber(tbl.pointType)  == WorldCityType.SKY_STRONGPOINT2 
            or  tonumber(tbl.pointType)  == WorldCityType.SKY_MECHANICAL_CAMP 
            or  tonumber(tbl.pointType)  == WorldCityType.SKY_ASSEMBLY_HALL 
            or  tonumber(tbl.pointType)  == WorldCityType.SKY_BUILDING_LOCATION 
            then  
            local info = WorldController:call("getWorldMarchInfoByUuid",  tbl.uuid)
            if (info  and info:getProperty("ownerType") == PlayerType.PlayerSelf ) then
                
                -- enum SkyBuildState{
                --     SkyBuild_None = -1,
                --     SkyBuild_Garrison 0,//已驻防
                --     SkyBuild_Occupy, 1//占领中
                --     SkyBuild_Occupation 2,//已占领
                --     SkyBuild_Destroy, 3 //摧毁中
                -- };

                -- SkyBattlefieldController.BuildState = {
                --     normal           = 0,       -- 正常
                --     destroying         = 1,       -- 摧毁中
                --     destroy       = 2,       -- 完全摧毁
                --     goddsOcc   = 3, --女神站位
                --     Occupying  =4, -- 占领中
                --     Occupied = 5,--已经占领
                -- }


                local state  = 0 

                if tonumber(tbl.sky_build_state) ==  SkyBattlefieldController.BuildState.destroying then 
                    state = 3
                -- elseif tonumber(tbl.sky_build_state) ==  BuildState.destroying then 
                -- elseif tonumber(tbl.sky_build_state) ==  BuildState.destroying then 
                    info:setProperty("territoryStat",state)
                    info:setProperty("territoryFinishTime",tonumber(tbl.skydet) * 1000)
                    info:setProperty("territoryStartTime",tonumber(tbl.skydst)*1000)
                    local uuid = info:getProperty("uuid")
                    QueueController:call("getInstance"):call("addMarchQueueInfo",uuid)

                    CCSafeNotificationCenter:postNotification(MSG_QUEUE_REMOVE)
                    
                elseif tonumber(tbl.sky_build_state) ==   SkyBattlefieldController.BuildState.Occupying 
                     or tonumber(tbl.sky_build_state) ==   SkyBattlefieldController.BuildState.Occupied then 
                    state = 1
                    info:setProperty("territoryStat",state)
                    -- info:setProperty("territoryFinishTime",tonumber(tbl.updateTime))
                    -- info:setProperty("territoryStartTime",tonumber(tbl.startTime))
                    local uuid = info:getProperty("uuid")
                    QueueController:call("getInstance"):call("addMarchQueueInfo",uuid)
                end 
               
            end
        elseif  tonumber(tbl.pointType)  == WorldCityType.SKYBATTLEFIELD_GATE_WAY 
              or tonumber(tbl.pointType)  == WorldCityType.SKYBATTLEFIELD_TAX_STATION 
              or tonumber(tbl.pointType)  == WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE then 
            local info = WorldController:call("getWorldMarchInfoByUuid",  tbl.uuid)
            if (info  and info:getProperty("ownerType") == PlayerType.PlayerSelf ) then
                if tonumber(tbl.sky_build_state) ==   SkyBattlefieldController.BuildState.Occupying 
                     or tonumber(tbl.sky_build_state) ==   SkyBattlefieldController.BuildState.Occupied then 
                    info:setProperty("territoryStat",1)
                    local uuid = info:getProperty("uuid")
                    QueueController:call("getInstance"):call("addMarchQueueInfo",uuid)
                end 
            end
        end 
    end 


end 

function SkyBattlefieldController:getServerCityIcon(targetServerId)
    local cityIconIndex = 1
    local m_serverListMap = WorldController:call("getInstance"):getProperty("m_serverListMap")
    for k, v in pairs(m_serverListMap) do
        local serverId = v:getProperty("serverId")
        if targetServerId == serverId then
            cityIconIndex = v:getProperty("cityIconIndex")
            break
        end
    end
    return cityIconIndex
end



function SkyBattlefieldController:outSkyBattlefieldServerMap()
    if self:isSkyBattlefield() == true then
        self:leaveNationalWarServer()
    else
        if SceneController:call("getCurrentSceneId") ~= 11 then
            SceneController:call("gotoScene", 11)
        end
        PopupViewController:call("forceClearAll", true)
        if pos ~= nil then
            WorldMapView:call("gotoTilePoint", pos)
        end
    end
end


-- 离开国战服
function SkyBattlefieldController:leaveNationalWarServer()
    -- 提示时间
    local function confirmFunc()
        local SkyBattlefieldLeaveCommand = SkyBattlefieldLeaveCommand.create()
        SkyBattlefieldLeaveCommand:send()
        GameController:call("showWaitInterface")
    end

    confirmFunc()
end

-- 进入国战服
function SkyBattlefieldController:enterSkyBattlefieldServer()

    local SkyBattlefieldEnterCommand = SkyBattlefieldEnterCommand.create()
    SkyBattlefieldEnterCommand:send()
    GameController:call("showWaitInterface")
    -- 先检查资源下载(暂时屏蔽)
    -- if DynamicResourceController2:call("checkDynamicResource", "NationalWar_face") == false then
	-- 	CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
	-- 	return 
    -- end
    
    -- 跨服不能进国战
    -- if PlayerInfoController:getCrossFightSrcServerId() ~= -1 then
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("115869"))
    --     return
    -- else
    --     -- 判断时间限制
    --     local function confirmFunc()
    --         local SkyBattlefieldEnterCommand = SkyBattlefieldEnterCommand.create()
    --         SkyBattlefieldEnterCommand:send()
    --         GameController:call("showWaitInterface")
    --     end
        
    --     local now = WorldController:call("getInstance"):call("getTime") / 1000
    --     local endTime = ActivityController:call("getInstance"):getProperty("ek_enter_cd") /1000
    --     if now < endTime and CCCommonUtilsForLua:isFunOpenByKey("ek_enter_cd") then
    --         local str = format_time(endTime - now)
    --         local dialog = YesNoDialog:call("show", getLang("9200852", str), nil)
    --     else
    --         local dialog = YesNoDialog:call("show", getLang("140013"), cc.CallFunc:create(confirmFunc))
    --     end
    -- end
end


function SkyBattlefieldController:getWallPic(id)
    if not self.wallDatas then 
        self.wallDatas = {}
        local _xmlData = CCCommonUtilsForLua:getGroupByKey("skyBattlefield_Wall")
        for k,v in pairs(_xmlData or {}) do
            self.wallDatas[v.id] = v
        end
    end 
    
    if not self.wallDatas[id] then 
        return "skyBattlefield_Wall_top_1"
    end 
    return self.wallDatas[id].pic 
end 

function SkyBattlefieldController:flyNumAtBuild(num ,pos,color)


     local function getResTextNode(num,color, pos)
        -- body
        local fontNode =  cc.Node:create()
        fontNode:setPosition(ccp(pos.x,pos.y))
        local lbl = CCLabel:create()
        lbl:setSystemFontSize(80)
        lbl:setAnchorPoint(cc.p(0, 0.5))
        lbl:setColor(color)
        lbl:setString("-"..num)

       -- local spr = CCLoadSprite:call("createSprite","cityDef_icon.png")
       
       -- lbl:setPositionX(spr:getContentSize().width/2)

        fontNode:addChild(lbl)
      --  fontNode:addChild(spr)
        

        local function callBack()
            fontNode:removeFromParent()
          
        end
    
        local moveto = cc.MoveTo:create(0.7, cc.p(pos.x, pos.y + 100))
        local func = cc.CallFunc:create(callBack)
        local fade_out = cc.FadeOut:create(0.3)
        local sequence = cc.Sequence:create(moveto,fade_out,func)
        fontNode:runAction(sequence)
        return fontNode
    end 

    local world = WorldMapView:call("instance")
    if world then
        local node = getResTextNode(num,color,ccp(pos.x,pos.y + 200))
        world:call("getCityBatchNode"):addChild(node,999999999)
    end
       
   

end 


function SkyBattlefieldController:getBuildEffectIcon(data)
      
    

     if tonumber( data.sky_build_state )  == SkyBattlefieldController.BuildState.Ruins   then
         
        return ""
     end 

     if tonumber(data.sky_camp_id) ~= tonumber(self.myCampId) and data.sky_can_fight == "0" then  --不是自己的阵营且不能被攻击
         return "sbf_buff_suiji"
    end 

    local  config = self:getSkySelecttableBuildData(data.sky_option_build_id)

        
    return config.effect_pic
end 


function SkyBattlefieldController:getNewBuildName(data)
    if tonumber( data.sky_build_state )  == SkyBattlefieldController.BuildState.Ruins then 
        return  getLang("360426")  
    else 
          local  config = self:getSkySelecttableBuildData(data.sky_option_build_id)

          if config then 
             return getLang(config.name) 
          end 
          
    end  
    return "未知"
end 


function SkyBattlefieldController:isCampView(data)

    if data.sky_can_fight ~= "0" then  --可以被攻击,全可见
        return true
    end 

    if tonumber(data.sky_camp_id) == tonumber(self.myCampId) then  --自己的阵营全
         return true
    end 

    return false 
end 

function SkyBattlefieldController:getNewBuildPic(data)
    
  
    if tonumber( data.sky_build_state )  == SkyBattlefieldController.BuildState.Ruins   then  --废墟和不可见时 都是废墟
          
        return   "new_build_ruins.png" 
    end 
    --是不是自己的阵营都可见
    --if  not self:isCampView(data) then  --不可见时 都是废墟
    local  config = self:getSkySelecttableBuildData(data.sky_option_build_id)
    if config then 
        return  config.pic..".png"
    end 
        
    --end  
     return   "new_build_ruins.png" 
end 
function SkyBattlefieldController:flyNumEvent(dict)
    
    -- _data.cityIndex =  tonumber(data.pointId) 
	-- _data.num = tonumber(data.num) 
    if dict.pointType == WorldCityType.SKY_BIG_CARAVAN then
        local pos1 = WorldController:call("getPointByIndex", tonumber(dict.cityIndex))
        local pos = WorldController:call("getViewPointByTilePoint", pos1)
        self:flyNumAtBuild(dict.num,pos,cc.c3b(255,0,0))
    else
        gNotifierCenter:trigger("sky_hurt_fly",dict)
    end
end 

function SkyBattlefieldController:chcekPublicMoveAreas()
    self.publicAreas = {}
    self.publicAreas["out"] = {}
    self.publicAreas["inner"] = {}
    for _,v in pairs(self.sky_build_data) do 

        if  tonumber(v.pointType)  == WorldCityType.SKYBATTLEFIELD_OUTER_GATE and v.sky_build_state == "2" then -- 被摧毁的外城门
            self.publicAreas["out"][tostring(v.sky_type)] = tostring(v.sky_type) 
        elseif   tonumber(v.pointType)  == WorldCityType.SKYBATTLEFIELD_INNER_GATE and v.sky_build_state == "2" then 

            self.publicAreas["inner"][tostring(v.sky_type)] = tostring(v.sky_type) 
        end 

     end 

    
end 

function SkyBattlefieldController:chcekUnMoveAreas()
   local areas =  self:getUrbanAreas()
    
   self.unMoveAreas = {}
    
    local  function isClean(type,sky_type)
      
         if  next(self.sky_build_data) == nil then 
            return false 
         end 

         for _,v in pairs(self.sky_build_data) do 

            if v.sky_type == tostring(sky_type) and v.pointType == tostring(type) and v.sky_build_state == "2" then
               
              return true 
            end 

         end 
         return false 
    end 
   for  _,value in pairs(areas.outAreas) do  --内城
       
       
       if (not isClean("424",_))  and tostring(self.myDirection)  ~= _ then 
       
        self.unMoveAreas[#self.unMoveAreas + 1] = value
       end 
   end 
   
   for  _,value in pairs(areas.innerAres) do  --外城
     if   tostring(self.myDirection)  ~= _ then 
       
        self.unMoveAreas[#self.unMoveAreas + 1] = value
       end 
   end 

   return self.unMoveAreas

end 



function SkyBattlefieldController:getUrbanAreas()
    
    local  function getRange(str)
        local reArr  = {}
        local arr = string.split(str,"|")
        for index = 1,#arr do 
            local data = string.split(arr[index],";")
            reArr[tostring(index)] = {}
            
            for  k = 1,#data do 
                local d1 = string.split(data[k],",")
                local d = {}
                d.min = tonumber(d1[1])
                d.max = tonumber(d1[2])
                local key = (k ==1) and "x" or "y"
                reArr[tostring(index)][key] =  d
            end 
        end 

        return reArr
    end 

    if not self.urbanAreas then  
        self.urbanAreas = {}

        local outAreas = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_city_area","k2")
        local innerAres =   CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_city_area","k1")
        self.urbanAreas.outAreas = getRange(outAreas)
        self.urbanAreas.innerAres = getRange(innerAres)
    end 
    
    return self.urbanAreas

end



function SkyBattlefieldController:createCountdownNode(color)
    -- 创建进度条的形式
    local timeNode = cc.Node:create()
    local timeBg = CCLoadSprite:createSprite("frame_02png.png")
    timeBg:setScaleX(1.2)
    timeBg:setScaleY(0.4)

    local timeBm = cc.Label:createWithSystemFont("", "Helvetica", 54, cc.size(0.0,0))

    timeBm:setTag(666)
    timeBm:setPositionY(- 40)
    timeBg:setScale(2)
    timeBg:setPosition(-3, -38)
    timeNode:addChild(timeBg)
    timeNode:addChild(timeBm)
    timeNode:setScale(0.55)
    --timeNode:setVisible(false)

    return timeNode,timeBm
end
function SkyBattlefieldController:fireEventRef( key, dict )
	if key == "warState" then
	
    elseif key == "canTp" then
        local pt = dictToLuaTable(dict)
        local arr = self.unMoveAreas
        -- k19 = "590,590|610,610"
        if pt.x and pt.y and arr then
            local canTp = true
    
            for  k,v in pairs(arr) do  
                
                -- 假如再某个区域内，不能迁城

                local  _canTp =  atoi(pt.x) > v.x.min 
                                 and  atoi(pt.x) < v.x.max
                                 and atoi(pt.y) > v.y.min
                                 and  atoi(pt.y) < v.y.max

                canTp = canTp and (not _canTp )
            end 
            
            dict:setObject(CCString:create(tostring(canTp)), "canTp")
        end
    elseif key == "isShowType" then
        local value = self:checkCampAssemble()
        dict:setObject(CCString:create(tostring(value)), "isShowType")
	end
end

function SkyBattlefieldController:getBuildData(id)
    local config = self:getBuildConfig()

    return config[tostring(id)]
end 

function SkyBattlefieldController:getBuildConfig()

    if not self.buildConfig then 
        self.buildConfig = {}
        local _xmlData = CCCommonUtilsForLua:getGroupByKey("sky_building")

        for _,value in pairs(_xmlData)  do
            self.buildConfig[value.id] = value
        end 
    end 

    return self.buildConfig
end
-- 是否可集结
function SkyBattlefieldController:checkCampAssemble()
    -- 天空战场 全体 集结开启 sky_open_all_camp_team
    if self:isbattlefieldOfficialAndLeader() or CCCommonUtilsForLua:isFunOpenByKey('sky_open_all_camp_team') then
        return true
    end
    return false
end


function SkyBattlefieldController:getNewBuildPos(type)

    return self:getNewBuildPosMap()[tostring(type)]
end 

function SkyBattlefieldController:getNewBuildPosMap()
     
    if self.newBuildPosArr then 
        return self.newBuildPosArr
    end 

    self.newBuildPosArr = {}
    local builds = self:getBuildConfig() 
    for key, value in pairs(builds) do
       if tonumber( value.pointType) ==  WorldCityType.SKY_MECHANICAL_CAMP 
       or tonumber( value.pointType) ==  WorldCityType.SKY_ASSEMBLY_HALL 
       or tonumber( value.pointType) ==  WorldCityType.SKY_BUILDING_LOCATION 
       then
           if  not self.newBuildPosArr[tostring(value.type)] then 
                self.newBuildPosArr[tostring(value.type)]   = {}
           end 

           table.insert(self.newBuildPosArr[tostring(value.type)],{id = value.id,pointType = value.pointType,x = value.x,y = value.y})
       end
    end

    return self.newBuildPosArr
end 
function SkyBattlefieldController:checkBuidId(id)
    -- 建筑不能补兵的开关
   if CCCommonUtilsForLua:isFunOpenByKey('sky_s2_set') == false then
        return false
   end
   local k1 =  CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_cannot_replenish_troop","k1")
   local k1Arr = string.split(k1,",")
   for key, v in pairs(k1Arr) do
        if id == v then
            return true
        end
   end
   local k2 =  CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_cannot_replenish_troop","k2")
   local k2Arr = string.split(k2,",")
   for key, v in pairs(k2Arr) do
        if id == v then
            return true
        end
   end
   return false
end

function SkyBattlefieldController:isSkyBattlefield()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    return  (serverType ==  ServerType.SERVER_SKY_BATTLEFIELD
    or serverType ==  ServerType.SERVER_SKY_BATTLEFIELD_TEST) 
end 

function SkyBattlefieldController:isSkyBattlefieldAssemble(marchType)
    return  (marchType == MarchMethodType.CAMP_TEAM_BATTLE or marchType == MarchMethodType.CAMP_MEMBER_ASSEMBLY) 
end 

function SkyBattlefieldController:getbuildName(m_targetType,sky_option_build_id)
    local  bildName = ""

    if m_targetType == WorldCityType.SKYBATTLEFIELD_GODDESS then 
        bildName =  "52661109"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_INNER_GATE then 
        bildName =  "52661129"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_OUTER_GATE then 
        bildName = "52661125" 
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_GATE_WAY then 
        bildName = "52661128"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_STRONGPOINT then 
        bildName = "52661126"
    elseif m_targetType == WorldCityType.SKY_STRONGPOINT2 then 
        bildName = "52661127"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_TAX_STATION then 
        bildName = "52661124"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE then 
        bildName = "52661122"
    elseif m_targetType == WorldCityType.SKY_RESOURCE then 
        bildName = "52661121"
     elseif m_targetType == WorldCityType.SKY_MECHANICAL_CAMP then 
          bildName = "360472"
          local  config = self:getSkySelecttableBuildData(sky_option_build_id)

          if config then 
             bildName =   config.name
          else 
          end 
         
     elseif m_targetType == WorldCityType.SKY_ASSEMBLY_HALL then 
         bildName = "360473"
          local  config = self:getSkySelecttableBuildData(sky_option_build_id)

          if config then 
             bildName =   config.name
          else 
          end 
     elseif m_targetType == WorldCityType.SKY_BUILDING_LOCATION then 
          bildName = "360426"
          local  config = self:getSkySelecttableBuildData(sky_option_build_id)

          if config then 
             bildName =   config.name
          end 
    end 
    
    return getLang(bildName)

end 

function SkyBattlefieldController:getNameAndPic(m_targetType,sky_option_build_id)

    local name =  self:getbuildName(m_targetType,sky_option_build_id)
    local pic =  self:getbuildPicName(m_targetType,sky_option_build_id)
    local scale = 1
    local offsetX = 0
    local offsetY = 0
    if m_targetType == WorldCityType.SKYBATTLEFIELD_GODDESS then 
        scale = 0.2
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_INNER_GATE then 
        scale = 0.2
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_OUTER_GATE then 
        scale = 0.2
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_GATE_WAY then 
        scale = 0.2
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_STRONGPOINT then 
        scale = 0.2
    elseif m_targetType == WorldCityType.SKY_STRONGPOINT2 then 
        scale = 0.2
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_TAX_STATION then 
        scale = 0.2
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE then 
        scale = 0.2
    elseif m_targetType == WorldCityType.SKY_RESOURCE then 
        scale = 0.2
    elseif m_targetType == WorldCityType.SKY_MECHANICAL_CAMP then 
          scale = 0.2
    elseif m_targetType == WorldCityType.SKY_ASSEMBLY_HALL then 
          scale = 0.2
    elseif m_targetType == WorldCityType.SKY_BUILDING_LOCATION then
          scale = 0.2
  
    end 

    return name,pic,scale,offsetX,offsetY
end 
function SkyBattlefieldController:getbuildPicName(m_targetType,sky_option_build_id)

    local  picName = ""

    if m_targetType == WorldCityType.SKYBATTLEFIELD_GODDESS then 

    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_INNER_GATE then 
        picName = "skyBattlefield_Gate_top" 
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_OUTER_GATE then 
        picName = "skyBattlefield_Gate_left" 
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_GATE_WAY then 
        picName = "sky_transferStation"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_STRONGPOINT then 
        picName = "sky_tower"
    elseif m_targetType == WorldCityType.SKY_STRONGPOINT2 then 
        picName = "sky_tower"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_TAX_STATION then 
        picName = "sky_taxStation"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE then 
        picName = "sky_bigLode"
    elseif m_targetType == WorldCityType.SKY_RESOURCE then 
        picName = "sky_smallLode"
    elseif m_targetType == WorldCityType.SKY_MECHANICAL_CAMP then 
        picName = "new_build_ruins"
         local  config = self:getSkySelecttableBuildData(sky_option_build_id)
        if config then 
            picName =   config.pic
        end 
    elseif m_targetType == WorldCityType.SKY_ASSEMBLY_HALL then 
        picName = "new_build_ruins"
         local  config = self:getSkySelecttableBuildData(sky_option_build_id)
        if config then 
            picName =   config.pic
        end 
    elseif m_targetType == WorldCityType.SKY_BUILDING_LOCATION then 
        picName = ""
        local  config = self:getSkySelecttableBuildData(sky_option_build_id)
        if config then 
            picName =   config.pic
        end 
    end 

    return picName
end 


function SkyBattlefieldController:addProtect(pos,index) --添加保护罩
     
    local   spr = CCLoadSprite:call("createSprite", "protect.png")

    spr:setScale(0.5)
    spr:setOpacity(155)
    spr:setPosition(cc.p(pos.x, pos.y + 50))
    local sequence = cc.Sequence:create(cc.DelayTime:create(1.2), cc.FadeTo:create(0.6, 255), cc.DelayTime:create(0.6), cc.FadeTo:create(1.2, 155))
    spr:runAction(cc.RepeatForever:create(sequence))
    spr:setLocalZOrder(index)
   
    return  spr
end 

function SkyBattlefieldController:getTmpCarCampId(marchInfo)

    local skyoet =  tonumber(marchInfo.obtainEndTime or 0) /1000--占领倒计时 
    local sky_camp_id =  self:getCampId(marchInfo.campId) --初始阵营
    local sky_occupy_camp_id =  self:getCampId(marchInfo.obtainCampId) --占领占领阵营
    local sky_temporary_camp_id =   self:getCampId(marchInfo.sky_temporary_camp_id) -- 临时阵营 

    if self:isTimeOver(skyoet) and  sky_temporary_camp_id >= 0  then  --阵营从0开始
        temporary_camp_id  = sky_temporary_camp_id
    end 
    occupy_camp_id = sky_occupy_camp_id
    if  sky_occupy_camp_id  == -1 then 
        occupy_camp_id = sky_camp_id
    end 
    
    local campConfig1 =  self.campData[tostring(temporary_camp_id)]
    local campConfig2 =  self.campData[tostring(occupy_camp_id)]
    return tostring(campConfig1 and  campConfig1.type  or -1) ,tostring(campConfig2 and  campConfig2.type  or -1) 

end 

function SkyBattlefieldController:getTmpBuildCampId(config) --得到闪烁的两个阵营图标
    
    local temporary_camp_id = -1
    local occupy_camp_id = -1

   
    
    local skyoet =  tonumber(config.skyoet) --占领倒计时 
    local sky_camp_id =  tonumber(config.sky_camp_id) --初始阵营
    local sky_occupy_camp_id =  tonumber(config.sky_occupy_camp_id) --占领占领阵营
    local sky_temporary_camp_id =  tonumber(config.sky_temporary_camp_id) -- 临时阵营 

    if self:isTimeOver(skyoet) and  sky_temporary_camp_id >= 0  then  --阵营从0开始
        temporary_camp_id  = sky_temporary_camp_id
    end 
    occupy_camp_id = sky_occupy_camp_id
    if  sky_occupy_camp_id  == -1 then 
        occupy_camp_id = sky_camp_id
    end 
    
    local campConfig1 =  self.campData[tostring(temporary_camp_id)]
    local campConfig2 =  self.campData[tostring(occupy_camp_id)]
    return tostring (campConfig1 and  campConfig1.type  or -1) ,tostring(campConfig2 and  campConfig2.type  or -1) 
end  

function SkyBattlefieldController:getFaceId(camp_id) 
    local campConfig1 =  self.campData[tostring(camp_id)]
    return (campConfig1 and  campConfig1.type  or -1)
end  


function SkyBattlefieldController:getCampName(campId)  
     

    local faceId =  tonumber( self:getFaceId(campId) ) 

    if faceId ==  -1 then return end 

    local campData = SBFCampCtrl.getInstance().m_allCampData

    local name = ""
    local goddsName = ""
    for k, v in pairs(campData) do
        local side = tonumber(v.side)
        
        if faceId == side then 
            local campName = SBFCampCtrl.getInstance():getCampName(v,v.angelType)
            name = campName 

            local angelType = tonumber(v.angelType) + 1

    
            local SBFCController = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()

            goddsName =   SBFCController:getSkyAngleByType(tostring(angelType)).name
            break
        end 
       
    end 
    
    return name,getLang(goddsName) 
end 

function SkyBattlefieldController:getBuildCampId(config) --获得建筑初始阵营
     
    local skyoet =  tonumber(config.skyoet) --占领倒计时 
    local sky_camp_id =  tonumber(config.sky_camp_id) --初始阵营
    local sky_occupy_camp_id =  tonumber(config.sky_occupy_camp_id) --占领占领阵营
    local sky_temporary_camp_id =  tonumber(config.sky_temporary_camp_id) -- 临时阵营 

    if self:isTimeOver(skyoet) and  sky_temporary_camp_id >= 0  then  --阵营从0开始
        return sky_temporary_camp_id
    end 
     
    if   sky_occupy_camp_id >= 0  then  --阵营从0开始
        return sky_occupy_camp_id
    end 
   
    if   sky_camp_id >= 0  then  --阵营从0开始
        return sky_camp_id
    end 
    return  -1
end 

function SkyBattlefieldController:getCampId(campId) --获得建筑初始阵营

    if not campId then 
        return -1
    end 

    if campId == "" then 
        return -1
    end 

    return tonumber(campId)
end 

function SkyBattlefieldController:getMarchCampId(marchInfo) --获得建筑初始阵营
     
    local skyoet =  tonumber(marchInfo.obtainEndTime or 0) /1000--占领倒计时 
    local sky_camp_id =  self:getCampId(marchInfo.campId) --初始阵营
    local sky_occupy_camp_id =  self:getCampId(marchInfo.obtainCampId) --占领占领阵营
    local sky_temporary_camp_id =   self:getCampId(marchInfo.sky_temporary_camp_id) -- 临时阵营 

    if self:isTimeOver(skyoet) and  sky_temporary_camp_id >= 0  then  --阵营从0开始
        return sky_temporary_camp_id
    end 
     
    if   sky_occupy_camp_id >= 0  then  --阵营从0开始
        return sky_occupy_camp_id
    end 
   
    if   sky_camp_id >= 0  then  --阵营从0开始
        return sky_camp_id
    end 
    return  -1
end 

function SkyBattlefieldController:getGoodsSpineAndName(type) --时间是否过期 时间戳 秒

    local SBFCController = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()
    local godds =   SBFCController:getSkyAngleByType(tostring(type + 1)) 
    local goddsSpine = "zh_goddess"
    local name = "52661123"
    if godds then 
        goddsSpine = godds.spine
        name = godds.name
    end 

    return goddsSpine,getLang(name)
end 
function SkyBattlefieldController:isTimeOver(time) --时间是否过期 时间戳 秒

    if not time  then 
        return false 
    end 

    if time <= 0  then 
        return false 
    end 

    local nowTime  = getTimeStamp()
    return time  >= nowTime
end 

function SkyBattlefieldController:setCampData(data)
    self.campData = {}
    
    for _,v in pairs(data) do 
        self.campData[v.campId] = v
    end 
end 

function SkyBattlefieldController:getCampById(campId)
     
    local data =  self.campData[tostring(campId)]

    if data then 
        return data 
    end 
    
    return nil
end 

function SkyBattlefieldController:getCampColor(campId)
     
    local data =  self.campData[tostring(campId)]

    if data then 
        return colorArr[data.type] or cc.c3b(127,127,127) 
    end 
    
    return cc.c3b(127,127,127) 
end 

function SkyBattlefieldController:requestBuildInfo(index)
    local params = {
        {"pointId",CCInteger:create(index)},
    }
    utils.requestServer('skyFightHandler.buildDetail', params, nil, function ( tbl )
         gNotifierCenter:trigger("sky_war_info_update", tbl)
	end )
end


function SkyBattlefieldController:requestOptionBuildData()
    local params = {
     
    }
    utils.requestServer('skyFightHandler.optionBuildData', params, nil, function ( tbl )
          SBFCampCtrl.getInstance().m_currencyNum = tonumber(tbl.campCurrency)  or 0
         gNotifierCenter:trigger("sky_war_optionBuildData", tbl)
	end )
end


function SkyBattlefieldController:requestOptionBuildActive(optionId,buildId,index)
    local params = {
        {"optionId",CCString:create(optionId)},
        {"buildId",CCString:create(buildId)},
    }
    utils.requestServer('skyFightHandler.optionBuildActive', params, nil, function ( tbl )
       --  gNotifierCenter:trigger("sky_war_info_update", tbl)
            local pos1 = WorldController:call("getPointByIndex", tonumber(index))
            local pos = WorldController:call("getViewPointByTilePoint", pos1)
            if tbl.campCurrency  and tbl.campCurrency ~= "" then 
                SBFCampCtrl.getInstance().m_currencyNum = tonumber(tbl.campCurrency)
            end 
           
	end )
end

function SkyBattlefieldController:optionBuildChangeActive(optionId,buildId,index)
    local params = {
        {"optionId",CCString:create(optionId)},
        {"buildId",CCString:create(buildId)},
    }
    utils.requestServer('skyFightHandler.optionBuildChangeActive', params, nil, function ( tbl )
       --  gNotifierCenter:trigger("sky_war_info_update", tbl)
            local pos1 = WorldController:call("getPointByIndex", tonumber(index))
            local pos = WorldController:call("getViewPointByTilePoint", pos1)
            if tbl.campCurrency  and tbl.campCurrency ~= "" then 
                SBFCampCtrl.getInstance().m_currencyNum = tonumber(tbl.campCurrency)
            end 
           
	end )
end

function SkyBattlefieldController:setKillEffectInfo(tbl)
     self.killEffectInfo = tbl
     gNotifierCenter:trigger("SkyBattleKillEffectView_update", tbl)
end 
function SkyBattlefieldController:requestkillBuffData()
    local params = {
     
    }
    utils.requestServer('skyFightHandler.killBuffData', params, nil, function ( tbl )
         self:setKillEffectInfo(tbl.buffData)
	end )
end
--阵营玩家信息
function SkyBattlefieldController:requestCampMember() 

    local _fogId = fogId
    utils.requestServer( 'skyFightHandler.miniMap', 
    {}, nil, function ( tbl )
        gNotifierCenter:trigger("sky_mini_map_member",tbl)
    end ,nil)
end 
function SkyBattlefieldController:playerMusicBg(type) 
    SoundController:call("sharedSound"):call("stopAllMusic")
   
    if type == 1 then 
        SoundController:call("sharedSound"):call("playBGMusic", "m_sky_bg")
    else 
        SoundController:call("sharedSound"):call("playBGMusic", "m_field_new")
    end 
end 

function SkyBattlefieldController:getbattlefieldOfficial()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local battlefieldOfficial = playerInfo:getProperty("battlefieldOfficial")
    return tonumber(battlefieldOfficial or 0) 
end 

function SkyBattlefieldController:isbattlefieldLeader()
    
    return self:getbattlefieldOfficial() == SkyCampPosType.SKY_POS_LEADER
end 

function SkyBattlefieldController:isbattlefieldOfficial()
    

    return self:getbattlefieldOfficial() == SkyCampPosType.SKY_POS_OFFICIAL
end 

function SkyBattlefieldController:isbattlefieldOfficialAndLeader()
  
    return (self:getbattlefieldOfficial() == SkyCampPosType.SKY_POS_OFFICIAL or self:getbattlefieldOfficial() == SkyCampPosType.SKY_POS_LEADER)
end 


function SkyBattlefieldController:createUIIcon() 
  
    local funOpen = CCCommonUtilsForLua:isFunOpenByKey("sky_fight")
  

    if funOpen  and self:isSkyBattlefield() then
     
        self:tryCreateIcon()
    end
end


function SkyBattlefieldController:createNpcIcon() 
  
    local funOpen = CCCommonUtilsForLua:isFunOpenByKey("sky_fight")
  

    if funOpen  and self:isSkyBattlefield() then
     
        self:tryNPCCreateIcon()
    end
end

function SkyBattlefieldController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function SkyBattlefieldController:getIconConfig()
	return {iconName = "game.SkyBattlefield.SBFCamp.ui.SBFNPCIcon", iconType = 5}
end


function SkyBattlefieldController:tryNPCCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getPNCIconConfig(), eventType = "create"})
end

function SkyBattlefieldController:getPNCIconConfig()
	return {iconName = "game.SkyBattlefield.SBFCamp.ui.SBFSoundIcon", iconType = 5}
end


function SkyBattlefieldController:jumpCampGodds()
    
    for point,build in pairs(self.sky_build_data or {}) do 
        --   myDirection
          if tonumber(build.pointType)  == WorldCityType.SKYBATTLEFIELD_GODDESS 
            and tonumber(build.sky_camp_id) == tonumber(self.myCampId)  then 
             
                if  build.sky_build_state ~= "2" then 
                    local point1 =  WorldController:call("getPointByIndex", tonumber(build.index))  
                    local pos = WorldController:call("getPointByIndex", tonumber(point1))
                    WorldMapView:call("gotoTilePoint", pos)
                    return   
                end 
                
                break
          end 

          
        --   if tonumber(build.pointType)  == WorldCityType.SKY_GODDESS_OCCUPT 
        --   and tonumber(build.sky_camp_id) == tonumber(self.myCampId)  then 
           
        --       if  build.sky_build_state == "1" then 
        --           local point1 =  WorldController:call("getPointByIndex", tonumber(build.index))  
        --           local pos = WorldController:call("getPointByIndex", tonumber(point1))
        --           WorldMapView:call("gotoTilePoint", pos)
        --           return   
        --       end 
              
        --       break
        -- end 
    end 
    
    local marchs =   SBFMController.getInstance().marchInfos

    for _,car in pairs(marchs or {}) do 
        if car:isDarts() and car.type == 3 and tonumber(car.campId)  ==  tonumber(self.myCampId)  then 
            local x , y  = car:getLocation()

            if x and y then 
             local point  = WorldController:call("getTilePointByViewPoint", ccp(x, y))
             --local pos = WorldController:call("getPointByIndex", tonumber(point))
             WorldMapView:call("gotoTilePoint", point)
              return 
            end 
        end 
    end 
end 
function SkyBattlefieldController:getPNCConfig()

	 if not self.npcConfig then 
        self.npcConfig = {}

        for point,build in pairs(self.sky_build_data or {}) do 
         --   myDirection
           if tonumber(build.pointType)  == WorldCityType.SKY_NPC and tonumber(build.sky_camp_id) == tonumber(self.myCampId)  then 
             self.npcConfig[build.sky_npc] = build 
           end 
        end 
     end 

     return self.npcConfig
end


function SkyBattlefieldController:getNewCampBubble(campId, pos,callBack)
    
    
   
    local tn = cc.Node:create()

    tn:setPosition(pos)
    local px,py = tn:getPosition()
	tn:runAction(utils.getUpDownAction(px,py + 25,py,1))

    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
	btn:setPreferredSize(cc.size(100, 100))

    btn:addHandleOfControlEvent(function ( pSender )
        -- if SceneController:call("isHFViewPortModel") then
        --     return
        -- end
        pSender:setTouchEnabled(false)
        pSender:runAction(utils.getDelayAction(0.5,function (  )
            pSender:setTouchEnabled(true)
        end))
        
       if callBack then callBack() end 

    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    tn:addChild(btn)
    btn:setSwallowsTouches(false)
			-- bg
    local bg = CCLoadSprite:createSprite("Common666_butten_dibu.png")
    tn:addChild(bg)
			-- icon

    local iconArr = {}
    for  index  = 1,4 do 

        local icon = CCLoadSprite:createSprite("sky_face_"..index..".png")
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 64, true)
        icon:setVisible(false)
        tn:addChild(icon)
        iconArr[tostring(index)] = icon
    end 
    local campConfig =  self.campData[tostring(campId)]

    if  campConfig then 
        iconArr[tostring(campConfig.type)]:setVisible(true)
    end

    return tn,iconArr
end 
--获得阵营气泡，可点击的 目前根据阵营的边来搞 
-- 朝向，偏移量，点击回掉
function SkyBattlefieldController:getCampBubble(campId, pos,callBack)
    
    
   
    local tn = cc.Node:create()

    tn:setPosition(pos)
    local px,py = tn:getPosition()
	tn:runAction(utils.getUpDownAction(px,py + 25,py,1))

    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
	btn:setPreferredSize(cc.size(100, 100))

    btn:addHandleOfControlEvent(function ( pSender )
        -- if SceneController:call("isHFViewPortModel") then
        --     return
        -- end
        pSender:setTouchEnabled(false)
        pSender:runAction(utils.getDelayAction(0.5,function (  )
            pSender:setTouchEnabled(true)
        end))
        
       if callBack then callBack() end 

    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    tn:addChild(btn)
    btn:setSwallowsTouches(false)
			-- bg
    local bg = CCLoadSprite:createSprite("but_03.png")
    tn:addChild(bg)
			-- icon

    local iconArr = {}
    for  index  = 1,4 do 

        local icon = CCLoadSprite:createSprite("sky_face_"..index..".png")
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 64, true)
        icon:setVisible(false)
        tn:addChild(icon)
        iconArr[tostring(index)] = icon
    end 
    local campConfig =  self.campData[tostring(campId)]

    if  campConfig then 
        iconArr[tostring(campConfig.type)]:setVisible(true)
    end

    return tn,iconArr
end 


function SkyBattlefieldController:getPopMaiInfo(data)
    local nameText = ""
    if data.battleType == 3 then 
        if  data.reportState == 0 then 

            local cityName = self:getbuildName(data.pointType,data.option_build_id)
            nameText =  (data.isAtt == 1 or data.isatkHelp == 1 ) and getLang("52661256",cityName) or   getLang("52661258",cityName)
            
        else
            local cityName = self:getbuildName(data.pointType,data.option_build_id)
            nameText =   (data.isAtt == 1 or data.isatkHelp == 1 ) and getLang("52661257",cityName) or   getLang("52661259",cityName)
        end 

        -- if (data.isBigLoss == 1) then 
        --     contentText = getLang("105535")
        -- end 
    elseif data.battleType == 36 then --矿车
         
        local name = getLang("52661123")
        if  data.reportState == 0 then 
            nameText =  (data.isAtt == 1 or data.isatkHelp == 1) and getLang("52661256",name) or   getLang("52661258",name)
        else
            nameText =  (data.isAtt == 1 or data.isatkHelp == 1) and getLang("52661257",name) or   getLang("52661259",name)
        end 
      
        
    elseif data.battleType == 37 then --女神
        local name = getLang("52661109")
        if  data.reportState == 0 then 
            nameText =  (data.isAtt == 1 or data.isatkHelp == 1) and getLang("52661256",name) or   getLang("52661258",name)
            
        else
            nameText =  (data.isAtt == 1 or data.isatkHelp == 1 ) and getLang("52661257",name) or   getLang("52661259",name)
        end 
    end 
    return nameText
end 


function SkyBattlefieldController:getMaiTips(data)
    local nameText = ""
    local contentText = ""
    
    if data.battleType == 3
    or data.battleType == 4 then 
        if  data.reportState == 0 then 

            local cityName = self:getbuildName(data.pointType,data.option_build_id)
            nameText =  (data.isAtt == 1) and getLang("52661256",cityName) or   getLang("52661258",cityName)
            
        else
            local cityName = self:getbuildName(data.pointType,data.option_build_id)
            nameText =  (data.isAtt == 1) and getLang("52661257",cityName) or   getLang("52661259",cityName)
        end 

        if (data.isBigLoss == 1) then 
            contentText = getLang("105535")
        end 
    elseif data.battleType == 36 then --矿车
         
        local name = getLang("52661123")
        if  data.reportState == 0 then 
            nameText =  (data.isAtt == 1) and getLang("52661256",name) or   getLang("52661258",name)
        else
            nameText =  (data.isAtt == 1) and getLang("52661257",name) or   getLang("52661259",name)
        end 
        local  battleName =  (data.isAtt == 1) and data.defName or data.attName
        contentText = getLang("52661260",battleName,name)
    elseif data.battleType == 37 then --女神
        local name = getLang("52661109")
        if  data.reportState == 0 then 
            nameText =  (data.isAtt == 1) and getLang("52661256",name) or   getLang("52661258",name)
            
        else
            nameText =  (data.isAtt == 1) and getLang("52661257",name) or   getLang("52661259",name)
        end 
        local  battleName =  (data.isAtt == 1) and data.defName or data.attName
        contentText = getLang("52661260",battleName,name)
    end 

    
    return nameText,contentText
end 

function SkyBattlefieldController:getMailInfo(data)
    local nameText = ""
    local contentText = ""
    
    if data.battleType == 3 then 
        if  data.reportState == 0 then 

            local cityName = self:getbuildName(data.pointType,data.option_build_id)
            nameText =  (data.isAtt == 1) and getLang("52661256",cityName) or   getLang("52661258",cityName)
            
        else
            local cityName = self:getbuildName(data.pointType,data.option_build_id)
            nameText =  (data.isAtt == 1) and getLang("52661257",cityName) or   getLang("52661259",cityName)
        end 

        if (data.isBigLoss == 1) then 
            contentText = getLang("105535")
        end 
    elseif data.battleType == 36 then --矿车
         
        local name = getLang("52661123")
        if  data.reportState == 0 then 
            nameText =  (data.isAtt == 1) and getLang("52661256",name) or   getLang("52661258",name)
        else
            nameText =  (data.isAtt == 1) and getLang("52661257",name) or   getLang("52661259",name)
        end 
        local  battleName =  (data.isAtt == 1) and data.defName or data.attName
        contentText = getLang("52661260",battleName,name)
    elseif data.battleType == 37 then --女神
        local name = getLang("52661109")
        if  data.reportState == 0 then 
            nameText =  (data.isAtt == 1) and getLang("52661256",name) or   getLang("52661258",name)
            
        else
            nameText =  (data.isAtt == 1) and getLang("52661257",name) or   getLang("52661259",name)
        end 
        local  battleName =  (data.isAtt == 1) and data.defName or data.attName
        contentText = getLang("52661260",battleName,name)
    end 

    
    return nameText,contentText
end 

--获得任务气泡，可点击的 
-- 偏移量，点击回掉
function SkyBattlefieldController:getTaskBubble(pos,callBack)
    
    local tn = cc.Node:create()

    tn:setPosition(pos)
    local px,py = tn:getPosition()
	tn:runAction(utils.getUpDownAction(px,py + 25,py,1))

    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
	btn:setPreferredSize(cc.size(100, 100))

    btn:addHandleOfControlEvent(function ( pSender )
        -- if SceneController:call("isHFViewPortModel") then
        --     return
        -- end
        SBFCampCtrl.getInstance():reqCampTask(0)
        pSender:setTouchEnabled(false)
        pSender:runAction(utils.getDelayAction(0.5,function (  )
            pSender:setTouchEnabled(true)
        end))
        
       if callBack then callBack() end 

    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    btn:setPositionY(-50)
    tn:addChild(btn)
    btn:setSwallowsTouches(false)
			-- bg
    local bg = CCLoadSprite:createSprite("but_03.png")
    tn:addChild(bg)
			-- icon

 
    local icon = CCLoadSprite:createSprite("tile_pop_icon3007.png")
    CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 64, true)
    tn:addChild(icon)

    return tn
end 

function SkyBattlefieldController:getBattleChatTypeAndChannel() --获得战场聊天

    local channelType = 1002 --战场
    local channelId = ""


     local serverType = GlobalData:call("shared"):getProperty("serverType")
    -- return  (serverType ==  ServerType.SERVER_SKY_BATTLEFIELD
    -- or serverType ==  ServerType.SERVER_SKY_BATTLEFIELD_TEST) 
    local playerInfo = GlobalData:call("getPlayerInfo")
    local battlefieldIdentificationId = playerInfo:getProperty("battlefieldIdentificationId")

    channelId = serverType.."_"..battlefieldIdentificationId
    -- if  serverType ==  ServerType.SERVER_SKY_BATTLEFIELD then 
    --     channelId = "battle_"..serverType.."_"..battlefieldIdentificationId
    -- elseif serverType ==  ServerType.SERVER_SKY_BATTLEFIELD_TEST then 
    --     channelId = "test_battle_"..serverType.."_"..battlefieldIdentificationId
    -- end 

    return channelType,channelId
end  


function SkyBattlefieldController:getBattleCampChatTypeAndChannel() --获得战场阵营聊天

    local channelType = 1003 --战场
    local channelId = ""


     local serverType = GlobalData:call("shared"):getProperty("serverType")
    local playerInfo = GlobalData:call("getPlayerInfo")
    local battlefieldIdentificationId = playerInfo:getProperty("battlefieldIdentificationId")

    channelId = serverType.."_"..battlefieldIdentificationId.."_"..self.myCampId

    -- if  serverType ==  ServerType.SERVER_SKY_BATTLEFIELD then 
    --     channelId = "battle_"..serverType.."_"..battlefieldIdentificationId.."_"..self.myCampId
    -- elseif serverType ==  ServerType.SERVER_SKY_BATTLEFIELD_TEST then 
    --     channelId = "test_battle_"..serverType.."_"..battlefieldIdentificationId.."_"..self.myCampId
    -- end 

    return channelType,channelId
end  

function SkyBattlefieldController:openSkyWarInfoView(type,data) --获得战场阵营聊天
   local view =  Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyWarInfoView"):create(type,data)
   PopupViewController:addPopupView(view)
end 


function SkyBattlefieldController:getBuildState( luaMap )
     

    if  self.currentStage ~=  SkyStageType.SKY_WAR then 
        return ""
    end 

    local curTime =  getTimeStamp()
    local endTime = tonumber(luaMap.skyoet) - curTime

    if endTime > 0 and tonumber(luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.Occupying  then 
        return "(".. getLang("140125")..")"
    end 
    
    if tonumber(luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.destroying then 
        return "(".. getLang("115347")..")"
    end 
    
    if tonumber(luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.destroy then 
        return "(".. getLang("115309")..")"
    end 
     
     if tonumber(luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.Ruins then 
        return "(".. getLang("137781")..")"
    end 

     local myCampId = tonumber(self.myCampId) 
    --如果还没有被占领 那默认为自己阵营
     local buildCampId = self:getBuildCampId(luaMap)

     if buildCampId == -1 then  --阵营没有归属 
        return ""
     end  

    if myCampId == buildCampId then  --阵营相同 
      if luaMap.ownerMarchUuid and luaMap.ownerMarchUuid ~= "" then 
        return "(".. getLang("115307")..")"
      else 
        return "(".. getLang("115308")..")"
      end
    else 
        return "("..getLang("52661321")..")"
    end 
end 

--固定建筑找id
function SkyBattlefieldController:getSkySelecttableBuildId(buildType)

    if  self.sky_newBuild_map == nil then
        self.sky_newBuild_map = {}
        local arr = self:getSkySelecttableBuilding()
        for key, value in pairs(arr) do
            if value.select == "2" then 
                 self.sky_newBuild_map[value.pointType] = value.id
            end 
           
        end 
    end 

     return self.sky_newBuild_map[tostring(buildType)] 
end 

function SkyBattlefieldController:getSkySelecttableBuilding()
    if self.sky_selectable_buildings == nil then 
        self.sky_selectable_buildings = luaXmlController:getGroupByKey("luaxml_sky_selectable_buildings")
    end
    return self.sky_selectable_buildings
end


function SkyBattlefieldController:getSkyKillEnemyEffectConfig()
    if self.skyKillEnemyEffectConfig == nil then 
        self.skyKillEnemyEffectConfig = luaXmlController:getGroupByKey("luaxml_kill_enemy_effect")
    end
    return self.skyKillEnemyEffectConfig
end


function SkyBattlefieldController:getSkyKillEnemyEffectData(num)
    local effectMap = self:getSkyKillEnemyEffectConfig()

    for key, value in pairs(effectMap) do
        if tonumber(value.level) == tonumber(num)  then 

            return value  
        end 
    end

    return nil 
end

function SkyBattlefieldController:getSkySelecttableBuildData(id)

    return self:getSkySelecttableBuilding()[id]
end

function SkyBattlefieldController:getAtkBossNum()
    return self.atkBossNum
end

return SkyBattlefieldController