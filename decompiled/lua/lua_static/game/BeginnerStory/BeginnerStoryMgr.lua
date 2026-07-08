--[[********************************************************************************************
 ***                                      COK - 新手村                                        ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           管理器                                             *
 *                新手村的功能非常零碎，不太好有清晰的组织，将所有关联功能接口都放到此处                   *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
DragonStartHatchCmd = class("DragonStartHatchCmd", LuaCommandBase) -- 一键升级协议
function DragonStartHatchCmd.create()
    local ret = DragonStartHatchCmd.new()
    ret:initWithName("guideVillage.startincubate")
    return ret
end

function DragonStartHatchCmd:handleReceive(dict)
    local params = dict:objectForKey("params")
    DragonController:call("getInstance"):call("synchronizeDragonData", params)
    CCSafeNotificationCenter:call("postNotification", "msg_dragon_active_changed")
    return true
end


local BeginnerStoryMgr = class("BeginnerStoryMgr")

function BeginnerStoryMgr:init()
    registerScriptObserver(self, self.updateMapPointData, "Msg_NewGuide_Update_Map")
    registerScriptObserver(self, self.guideDragonStartHatch, "Msg_NewGuide_DragonStartHatch")
    registerScriptObserver(self, self.guideExit, "Msg_NewGuide_Exit")
    registerScriptObserver(self, self.runOldGuide, "Msg_OldGuide_Run")
end

--[[********************************************************************************************
 * isInBeginnerStory -- 判断当前是否是新手村状态                                                   *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:isInBeginnerStory()
    return GlobalData:call("shared"):getProperty("inBeginnerStory")
    -- and CCCommonUtilsForLua:isFunOpenByKey("guide_village")
end


--[[********************************************************************************************
 * openMap -- 打开一个假的大地图                                                                  *
 *            废弃                                                                              *
 *            实现方式改为制作一张真实地图，打开大地图时切换为新手村地图                                 *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:openMap()
    --修改了地图的实现方式，不在lua中单独实现地图功能
    -- local view = Drequire("game.BeginnerStory.map.BeginnerMapView"):create()
	-- PopupViewController:addPopupView(view)

end

--[[********************************************************************************************
 * openAlliance -- 打开一个假的联盟界面                                                           *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:openAlliance()

    local dataPoolMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr

    local config = self:getDataConfigByType("Alliance_Join_Step_Without_Guide")[1]
    local step = dataPoolMgr:getData(config.param)
    if tonumber(step) == tonumber(config.value) then 
        local view = Drequire("game.BeginnerStory.alliance.BeginnerJoinAllianceView"):create()
        PopupViewController:addPopupInView(view)
        LuaScriptGuideController:getInstance():push(config.postId)
        return
    end
    

    local config = self:getDataConfigByType("Alliance_Join_Step")[1]
    local step = dataPoolMgr:getData(config.param)
    if tonumber(step) <= tonumber(config.value) then 
        local view = Drequire("game.BeginnerStory.alliance.BeginnerJoinAllianceView"):create()
        PopupViewController:addPopupInView(view)
    else
        local data = BeginnerStoryMgr:getDataConfigByType("Alliance_Data")
        local view = Drequire("game.BeginnerStory.alliance.BeginnerAllianceInfoView"):create(data[1])
        PopupViewController:addPopupInView(view)
    end
end

--[[********************************************************************************************
 * open_BeginnerStoryChat -- 拦截聊天入口                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:open_BeginnerStoryChat()
    LuaController:flyHint("", "",getLang("52667504"))
end

--[[********************************************************************************************
 * open_BeginnerStoryMail -- 拦截邮件入口                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:open_BeginnerStoryMail()
    LuaController:flyHint("", "",getLang("52667501"))

    if CCCommonUtilsForLua:isFunOpenByKey("NewGuideScriptDebugOpen") then 
        local view = Drequire("game.VisualStorySystem.ScriptGuideGMView"):create()
        PopupViewController:addPopupView(view)
    end
    
end

--[[********************************************************************************************
 * open_BeginnerStoryDaily -- 拦截日常入口                                                       *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:open_BeginnerStoryDaily()
    LuaController:flyHint("", "",getLang("52667502"))
end

--[[********************************************************************************************
 * open_BuildingMenu -- 内城建筑菜单拦截                                                          *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:open_BuildingMenu(buildType)
    local dataPoolMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr

    local config = self:getDataConfigByType("build_unlock")
    for _, v in pairs(config) do 
        if v.Build_Id == buildType then
            --表中找到了对应的建筑
            local curStepNum = tonumber(dataPoolMgr:getData(v.Para1))
            if curStepNum < tonumber(v.Num1_Min) or curStepNum > tonumber(v.Num1_Max) then 
                LuaController:flyHint("", "",getLang(v.dialog))
                return false
            end
            return true
        end
    end
    return true
end

--[[********************************************************************************************
 * open_BeginnerStoryBag -- 拦截物品入口                                                         *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:open_BeginnerStoryBag()
    LuaController:flyHint("", "",getLang("52667503"))
end

--[[********************************************************************************************
 * open_BeginnerStoryTransport -- 资源矿运输入口                                                 *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:open_BeginnerStoryTransport(cityid,cityInfo)
    local view = Drequire("game.BeginnerStory.alliance.BeginnerAllianceTransportView"):create(cityid, cityInfo)
    PopupViewController:addPopupView(view)
end

--[[********************************************************************************************
 * checkGotoCity -- 检查是否可以跳转到内城                                                         *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:checkGotoCity(dict)
    local config = self:getDataConfigByType("GoToCity")[1]
    local v1 = tonumber(LuaScriptGuideController:getInstance().sys.dataPoolMgr:getData(config.Para1))
    dump(v1, "检查进城市")
    dump(config.value, "检查进城市2")
    if v1 == tonumber(config.value) then 
        dict:setObject(CCString:create("1"), "ret")
    else
        dict:setObject(CCString:create("0"), "ret")
        LuaController:flyHint("", "", getLang(config.dialog))
    end
end

--[[********************************************************************************************
 * checkGotoWorld -- 检查是否可以跳转到大地图                                                      *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:checkGotoWorld(dict)
    local config = self:getDataConfigByType("GoToWorld")[1]
    local v1 = tonumber(LuaScriptGuideController:getInstance().sys.dataPoolMgr:getData(config.Para1))

    if v1 == tonumber(config.value) then 
        dict:setObject(CCString:create("1"), "ret")
    else
        dict:setObject(CCString:create("0"), "ret")
        LuaController:flyHint("", "", getLang(config.dialog))
    end
end

--[[********************************************************************************************
 * checkBuildingCanShowMenu -- 当新手村状态下，大地图点击建筑后，判断是否展示菜单                       *
 *                             如果当前引导环节还未到当前建筑，则弹出tips，屏蔽菜单功能                 *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:checkBuildingCanShowMenu(dict)
    local buildingId = dict:objectForKey("buildingId")
    buildingId = tolua.cast(buildingId, "CCString")
	buildingId = buildingId:getCString()
    local config = luaXmlController:getGroupByKey("luaxml_new_guide_world_index")
    if config[buildingId] == nil then 
        --没找到配置，可以打开
        dict:setObject(CCString:create("1"), "ret")
    end

    local data = config[buildingId]
    if data == nil then 
        --可以打开
        dict:setObject(CCString:create("1"), "ret")
        return
    end
    local v1 = tonumber(LuaScriptGuideController:getInstance().sys.dataPoolMgr:getData(data.Para1))
    if v1 < tonumber(data.Num1_Min) then 
        --无法打开
        dict:setObject(CCString:create("0"), "ret")
        LuaController:flyHint("", "", getLang(data.dialog1))
        return
    end

    if v1 > tonumber(data.Num1_Max) then 
        --无法打开
        dict:setObject(CCString:create("0"), "ret")
        if data.dialog2 ~= nil then 
            LuaController:flyHint("", "", getLang(data.dialog2))
        end
        return
    end

    if data.cityIndex ~= nil then 
        local v3 = tonumber(data.cityIndex)
        local cityIndex = tolua.cast(dict:objectForKey("cityIndex"),"CCInteger"):getValue()
        if v3 ~= cityIndex then 
            dict:setObject(CCString:create("0"), "ret")
            if data.dialog3 ~= nil then 
                LuaController:flyHint("", "", getLang(data.dialog3))
            end
            return
        end
    end
    
    --可以打开
    dict:setObject(CCString:create("1"), "ret")
end

--[[********************************************************************************************
 * getDataConfigByType -- 根据数据类型获取对应配置数据，主要是为假联盟数据服务                          *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:getDataConfigByType(type)
    local config = luaXmlController:getGroupByKey("luaxml_new_guide_world_dataconfig")
    local rel = {}
    for _, v in pairs(config) do
        if v.type == type then 
            table.insert(rel, v)
        end
    end
    return rel
end

--[[********************************************************************************************
 * DoActionComplate -- 当action执行完成后调用此接口，用于刷新step标记                                *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:DoActionComplate(buildingId)
    --先刷新数据
    self:refreshTriggerStep()
    
    --如果buildingId不为空，则发送 guideVillage.finish 刷新地图
    self:updateBuildingStatusToServer(buildingId)
end

--[[********************************************************************************************
 * refreshTriggerStep -- 当一个引导行为完成后，刷新引导的step数据                                    *
 *                       从new_guide_triggerpara表中寻找匹配的数据并刷新最新值                      *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:refreshTriggerStep()
    local config = luaXmlController:getGroupByKey("luaxml_new_guide_triggerpara")
    local dataPoolMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
    for _, v in pairs(config) do 
        local curStepNum = dataPoolMgr:getData(v.condition_para)
        if v.condition_num == curStepNum then 
            --匹配到了
            dataPoolMgr:setServerData(v.evaluation_para1, tonumber(v.evaluation_num1))
            if v.evaluation_para2 ~= nil then 
                dataPoolMgr:setServerData(v.evaluation_para2, tonumber(v.evaluation_num2))
            end
        end
    end
end

--[[********************************************************************************************
 * updateBuildingStatusToServer -- 当一步引导完成后，如需要刷新地图建筑，调用此接口                    *
 *                                 从new_guide_world_change_group表中匹配当前操作的建筑            *
 *                                 将对应id发送给服务器                                           *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:updateBuildingStatusToServer(buildingId)
    if buildingId == nil then return end
    local config = luaXmlController:getGroupByKey("luaxml_new_guide_world_change_group")
    for _, v in pairs(config) do 
        if v.grid == buildingId then 
            utils.requestServer( 'guideVillage.finish', 
            {{"step",CCString:create(v.id)}}, nil, function ( tbl )
                --这个请求是为了让服务器刷新world.get，不回发回来任何消息
            end ,nil)
            return
        end
    end
end

--[[********************************************************************************************
 * updateMapPointData -- 在应到脚本中派发 Msg_NewGuide_Update_Map 消息，刷新地图点信息               *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:updateMapPointData()
    local confings = BeginnerStoryMgr:getDataConfigByType("updateMap")
    local dataPoolMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
    for _, v in pairs(confings) do 
        local curStepNum = dataPoolMgr:getData(v.param)
        if tonumber(v.value) == tonumber(curStepNum) then 
            --匹配到了
            utils.requestServer( 'guideVillage.finish', 
            {{"step",CCString:create(v.postId)}}, nil, function ( tbl )
                --这个请求是为了让服务器刷新world.get，不回发回来任何消息
            end ,nil)
            return
        end
    end
end

--[[********************************************************************************************
 * guideDragonStartHatch -- 孵化龙蛋的请求                                                       *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:guideDragonStartHatch()
    local cmd = DragonStartHatchCmd.create()
    cmd:send()

    -- utils.requestServer("guideVillage.startincubate",nil,nil,function ( tbl )
    --     if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
    --         LuaController:flyHint("", "", getLang(tbl.errorCode))
    --         return
    --     end
    --     if tbl ~= nil and tbl.params ~= nil then 
    --         -- DragonManager.refreshDragonInfo(tbl.params)
    --         DragonController:call("getInstance"):call("synchronizeDragonData", tbl.params)
    --         CCSafeNotificationCenter:call("postNotification", "msg_dragon_active_changed")
    --     end
    -- end)
end

function BeginnerStoryMgr:guideExit()
    GlobalData:call("shared"):setProperty("inBeginnerStory", false)
    utils.requestServer("guideVillage.exit",nil,nil,function ( tbl )
    end)
end

--[[********************************************************************************************
 * runOldGuide -- 运行旧的引导系统                                                                *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:runOldGuide()
    local config = self:getDataConfigByType("oldGuide")[1]
    local guideId = config.param
end

--[[********************************************************************************************
 * AddMarchQueue -- 添加一个行军队列任务栏                                                         *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerStoryMgr:AddMarchQueue(targetX, targetY, time)
    self.queue = {}
    self.queue.x = targetX
    self.queue.y = targetY
    self.queue.leftTime = time
    CCSafeNotificationCenter:postNotification("Msg_Refresh_NewGuide_Queue") 
end

--[[********************************************************************************************
 * doAction -- 执行新手村特定行为                                                                 *
 *             当新手村引导某个环节调用非原有系统功能是，将执行函数return，并切换到此函数执行新手行为        *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       type : 行为类型                                                                         *
 *       param: 行为参数                                                                         *
 *                                                                                             *
 *  type参数列表说明                                                                             *
 *    type = 1, 出征行为，param 为目标点index                                                     *
 *    type = 2，侦查                                                                            *
 *    type = 3，迁城 暂时不处理，用了一个新的协议做迁城                                               *
 *    type = 4，矿 占领                                                                         *
 *    type = 5，矿 修复                                                                         *
 *    type = 6，矿 运输                                                                         *
 *    type = 7，集结                                                                            *
 *                                                                                             *
 *=============================================================================================]]

local ActionMarch = Drequire("game.BeginnerStory.actions.ActionMarch")
local ActionScout = Drequire("game.BeginnerStory.actions.ActionScout")
local ActionRally = Drequire("game.BeginnerStory.actions.ActionRally")
local ActionTranp = Drequire("game.BeginnerStory.actions.ActionTranp")
local PrevActionParams = -1
function BeginnerStoryMgr:doAction(type, param)

    if (type==1 or type==2 or typ ==7) and PrevActionParams == param then
        LuaController:flyHint("", "",getLang("52667532")) --52667532=不可重复攻击同一目标
        return false
    end
    PrevActionParams = param

    if type == 1 then ActionMarch:Do(param) end
    if type == 2 then ActionScout:Do(param) end
    if type == 3 then return end
    if type == 4 then ActionMarch:Do(param) end
    if type == 5 then ActionMarch:Do(param) end
    if type == 6 then ActionTranp:Do(param) end
    if type == 7 then ActionRally:Do(param) end

    return true
end

return BeginnerStoryMgr
