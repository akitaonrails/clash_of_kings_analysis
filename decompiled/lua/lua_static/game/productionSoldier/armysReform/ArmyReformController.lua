local ArmyReformController = class("ArmyReformController")
local _ArmyReformController = nil
local ArmamentCommands = Drequire("game.productionSoldier.armory.ArmamentCommands")

function ArmyReformController.getInstance()
    if not _ArmyReformController then
        _ArmyReformController = ArmyReformController.new()
    end
    return _ArmyReformController
end

function ArmyReformController:ctor()
    self.ArmyXMLData = {}
    self:initXMLData()
    self.armyLockCache = {} --判断士兵是否已经解锁缓存,每次关闭主界面后更新一次(这种解锁没必要每次打开界面重新计算)
end

function ArmyReformController:initXMLData()
    --士兵改造
    local armamentXML = CCCommonUtilsForLua:getGroupByKey("make_armament_arms")
    for k,v in pairs(armamentXML) do
        local needGoods = {}
        local temp = string.split(v.goods_id,"|")
        for _,cell in pairs(temp) do
            local goods = string.split(cell,";")
            needGoods[#needGoods+1] = {goodsId=tonumber(goods[1]),needNum = tonumber(goods[2])}
        end
        v.needGoods = needGoods
        v.base_count = tonumber(v.base_count)
        v.arms_cost = tonumber(v.arms_cost)
        v.time = tonumber(v.time)      
        if not self.ArmyXMLData[v.arms_id] then
            self.ArmyXMLData[v.arms_id] = {}
        end
        table.insert(self.ArmyXMLData[v.arms_id],v)
    end
    for _,armyData in pairs(self.ArmyXMLData) do
        table.sort( armyData, function(a,b)
            return tonumber(a.type) < tonumber(b.type)
        end)
    end
end
 
function ArmyReformController:getArmysData()
    local res = {}
    --只显示已经解锁的
    local armyList = GlobalData:call("shared"):getProperty("armyList")	
    for k,v in pairs(self.ArmyXMLData) do
        local originArmyId = v[1].arms_id
        if nil == self.armyLockCache[originArmyId] then
            local armyInfo = armyList[originArmyId]
            if armyInfo then
                local buildType = CCCommonUtilsForLua:getPropByIdGroup("arms",originArmyId,"buildId")
                local buildId = FunBuildController:call("getMaxLvBuildByType", tonumber(buildType))
                local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
                local lv = buildInfo:getProperty("level") + buildInfo:getProperty("starNum")                
                local unlockLevel = armyInfo:getProperty("unlockLevel")
                --防止unlockLevel未经初始化
                if unlockLevel == 0 then
                    local open_arms = buildInfo:getProperty("open_arms")
                    ArmyController:call("getInstance"):call("getCreateSoldierIds",open_arms,false)
                end
                local isLocked = armyInfo:call("isLocked",lv)
                if armyInfo:call("isNewArms") then
                    local scienceId, scienceLv = require("game.Glory6.Glory6Manager").getTrainScienceInfo(originArmyId)
                    local highTechData = HighTechController.getInstance():getScienceDataById(scienceId)
                    local highTechLv = highTechData:getCurLevel()
                    if (highTechLv < scienceLv) then
                        isLocked = true
                    end
                end
                self.armyLockCache[originArmyId] = isLocked
            else
                self.armyLockCache[originArmyId] = true
            end        
        end      
        if not self.armyLockCache[originArmyId] then
            res[#res+1] = v
        end
    end
    table.sort( res, function(a,b) 
        return tonumber(a[1].id) < tonumber((b[1].id))
    end)
    return res
end

--提供C++接口
function ArmyReformController:fireEventRefByKey(key,dict)
    if not key or (not dict) then
        return
    end
    --TODO
end

--请求锻造军械不加速
function ArmyReformController:reqArmyImprove(armyId,num)
    if CCCommonUtilsForLua:isFunOpenByKey("delete_armament_queue") then
        return
    end
    if armyId and num then
        ArmamentCommands:reqArmyImprove(armyId,num)
    end
end
--一键建造 items为空表示使用金币进行一键建造(初次建造)
function ArmyReformController:reqArmyQuickImprove(armyId,num,items)
    if items and CCCommonUtilsForLua:isFunOpenByKey("delete_armament_queue") then
        return
    end
    if armyId and num then
        ArmamentCommands:reqArmyQuickImprove(armyId,num,items)
    end
end

--新版士兵改造 不走队列
function ArmyReformController:reqArmyApparel(armyId, num)
    if armyId and num then
        ArmamentCommands:reqArmyApparel(armyId,num)
    end
end

function ArmyReformController:responseArmyImprove(tbl,params)
    -- dump(tbl,"hxq responseArmyImprove tbl is ")
    if tbl.queue then
        local queue = params:objectForKey("queue")
        QueueController:call("addQueueInfo", queue)
    end
    if tbl.gold then
        local gold = tonumber(tbl.gold)
        local playerInfo = GlobalData:call("getPlayerInfo")
        if playerInfo ~= nil then
            playerInfo:setProperty("gold", gold)
            CCSafeNotificationCenter:postNotification("city_resources_update")
        end
    end
    local _armylist = GlobalData:call("shared"):getProperty("armyList")
    if tbl.armyArray then
        local armyInfo = tbl.armyArray
        if #armyInfo > 0 then             
            for k,v in pairs(armyInfo) do
                local _armyInfo = _armylist[v.id]
                if _armyInfo then
                    _armyInfo:setProperty("free", tonumber(v.num))
                end
            end
        end
    end

    local armyId = tbl.infoDic.armyId or "" 
    if armyId and armyId ~= "" then
        local tempArmyInfo = _armylist[armyId]
        local icon = tempArmyInfo:call("getBodyIcon")
        local name = getLang(CCCommonUtilsForLua:getPropByIdGroup("arms",armyId,"name"))
        CCCommonUtilsForLua:call("flyHint", icon, getLang("103673"), getLang("103674", name))
    end

    CCSafeNotificationCenter:postNotification("msg.ArmysReformView.updateData")
end

--获取当前正在改造士兵的id,queueInfo
function ArmyReformController:getMakingingArmyId()
    local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ARMY_REFORM)
    if qid == QID_MAX then
        return "",nil
    end
    local queueInfo = QueueController:call("getQueueInfoByQid", qid)
    local newArmyId = tostring(queueInfo:getProperty("itemId"))
    return newArmyId,queueInfo
end

--重新计算兵种解锁信息
function ArmyReformController:resetLockCacheData()
    local armyList = GlobalData:call("shared"):getProperty("armyList")
    for k,v in pairs(self.ArmyXMLData) do
        local originArmyId = v[1].arms_id
        local armyInfo = armyList[originArmyId]
        if armyInfo then
            local buildType = CCCommonUtilsForLua:getPropByIdGroup("arms",originArmyId,"buildId")
            local buildId = FunBuildController:call("getMaxLvBuildByType", tonumber(buildType))
            local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
            local unlockLevel = armyInfo:getProperty("unlockLevel")
            --防止unlockLevel未经初始化
            if unlockLevel == 0 then
                local open_arms = buildInfo:getProperty("open_arms")
                ArmyController:call("getInstance"):call("getCreateSoldierIds",open_arms,false)
            end
            local lv = buildInfo:getProperty("level") + buildInfo:getProperty("starNum")
            --1到12级兵种判断是否解锁
            local isLocked = armyInfo:call("isLocked",lv)            
            if armyInfo:call("isNewArms") then
                local scienceId, scienceLv = require("game.Glory6.Glory6Manager").getTrainScienceInfo(originArmyId)
                local highTechData = HighTechController.getInstance():getScienceDataById(scienceId)
                local highTechLv = highTechData:getCurLevel()
                if (highTechLv < scienceLv) then
                    isLocked = true
                end
            end
            self.armyLockCache[originArmyId] = isLocked
        else
            self.armyLockCache[originArmyId] = true
        end
    end
end

function ArmyReformController:getSpineAni(animation, completeCb)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_armament_promotion.atlas" 
    local skin_json = rootPath .. "armament_promotion.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then 
        local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if animationObj then
            animationObj:setAnimation(0, animation, false)
            if completeCb then
                animationObj:registerSpineEventHandler(completeCb, spEventType.SP_ANIMATION_COMPLETE)
            end
            return animationObj
        end
    end
end
    
return ArmyReformController
