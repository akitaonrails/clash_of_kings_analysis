local OverviewTypeDefine = require("game.CommonPopup.OverviewNew.OverviewTypeDefine")
local OverviewGotoHandler = {}
local allQueuesInfos = GlobalData:call("shared"):getProperty("allQueuesInfo") or {}

local function condiction(info)
    local classType = info:getProperty("classType")
    local isBuildType =  classType == 0 or classType == 8
    local gotype = info:getProperty("gotype")
    local isBuildGoType = gotype == 1 or gotype == 2
    local order = info:getProperty("order")
    local state = info:getProperty("state")
    if (isBuildType == false) or  (order <= 0) or (state ~= 0) or (isBuildGoType == false) then
        return false
    else
        return true
    end
end

local function gotoTarget(type, targetId)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if type == 1 then
        CCCommonUtilsForLua.jumpToTarget(1, targetId)
    elseif type == 2 then
        PopupViewController:call("forceClearAll", true)
        if SceneController:call("getCurrentSceneId") ~= 11 then
            SceneController:call("gotoScene", 11)
        end
    end
end

local function getArcQuest()
    local currentAchList = QuestController:call("getInstance"):getProperty("currentAchList")
    local min_info
    for k, v in pairs(currentAchList) do
        if condiction(v) then
            if min_info == nil then
                min_info = v
            elseif min_info:getProperty("order") > v:getProperty("order") then
                min_info = v
            end
        end
    end
    --如果找到了
    if min_info then
        local itemId = min_info:getProperty("go")
        local gotype = min_info:getProperty("gotype")               
        if gotype == 2 then
            --已有建筑，直接跳转升级
            gotoTarget(1,itemId)
        elseif gotype == 1 then
            --去建造
            local scene
            local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
            if layer then
                scene = ImperialScene:call("getInstance")
                itemId = scene:call("findCanBuildTile",itemId)
            end                    
            if scene and itemId ~= -1 then
                --找到空闲坑
                scene:call("onMoveToBuildAndPlay",itemId)
            else
                --理应不出现的一种情况
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("102295"))
            end
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("102295"))
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102295"))
    end
end

local function gotoCreateBuild(buildType)
    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_MAIN then
        SceneController:call("gotoScene", SCENE_ID_MAIN)
    else
        local scene = ImperialScene:call("getInstance")
        scene:call("onMoveToPosAndOpenCreate", tonumber(buildType), true); 
    end
end

local function handleCommonGoto(data, stateInfo)
    gotoTarget(1, data.buildType)
end

local function handleCommonGoto2(data, stateInfo)
    gotoTarget(2)
end

local function handleBuildGoto(data, stateInfo)
    local qId = data.subType
    local state = stateInfo.state
    if qId == OverviewTypeDefine.BuildQueue.BUILD_QUEUE_1ST then
        if state == OverviewTypeDefine.State.Doing then
            local qInfo = allQueuesInfos[OverviewTypeDefine.BuildQueue.BUILD_QUEUE_1ST]
            local key = qInfo:getProperty("key")
            if key ~= "" then
                local targetId = math.floor(tonumber(key) / 1000)
                gotoTarget(1,targetId)
            end
        elseif state == OverviewTypeDefine.State.Idle then
            getArcQuest()
        end
    elseif qId == OverviewTypeDefine.BuildQueue.BUILD_QUEUE_2ND then
        --购买第二队列回调
        local function onYesOpen()
            local baseTime = FunBuildController:call("getInstance"):getProperty("building_base_k8")
            QueueController:call("getInstance"):call("rentQueue",OverviewTypeDefine.BuildQueue.BUILD_QUEUE_2ND,baseTime ,true)
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local level = playerInfo:getProperty("level")
            local cityLv = FunBuildController:call("getMainCityLv")
            FBUtiliesInLua:call("appEventHireWorker",cityLv,level)
            AppLibHelper:call("triggerEventPromotionForAdwords", eTriggerEventPromotion_HireWorker)
            local param = {cityLevel = cityLv, playerLevel = level}
            -- sendAdjustStatistic("RentQueue", param)
        end
        if state == OverviewTypeDefine.State.Lock then
            local gold = FunBuildController:call("getInstance"):getProperty("building_base_k9")
            YesNoDialog:call("showButtonAndGold", getLang("102296"), cc.CallFunc:create(onYesOpen), getLang("102174"), gold)
        elseif state == OverviewTypeDefine.State.Idle then
            getArcQuest()
        elseif state == OverviewTypeDefine.State.Doing then
            local qInfo = allQueuesInfos[OverviewTypeDefine.BuildQueue.BUILD_QUEUE_2ND]
            if qInfo then
                local key = qInfo:getProperty("key")
                if key ~= "" then
                    local targetId = math.floor(tonumber(key) / 1000)
                    gotoTarget(1, targetId)
                end
            end
        end
    end
end

local function handleScienceGoto(data, stateInfo)
    local state = stateInfo.state
    if data.subType == OverviewTypeDefine.ScienceQueue.SCIENCE_QUEUE_1ST or data.subType == OverviewTypeDefine.ScienceQueue.SCIENCE_QUEUE_2ND then
        if state == OverviewTypeDefine.State.Doing or state == OverviewTypeDefine.State.Idle then
            local dict = CCDictionary:create() 
            dict:setObject(CCString:create("ScienceListView"), "name")
            LuaController:call("openPopViewInLua", dict)
        elseif state == OverviewTypeDefine.State.Lock then
            if data.subType == OverviewTypeDefine.ScienceQueue.SCIENCE_QUEUE_1ST then
                gotoCreateBuild(data.buildType)
            elseif data.subType == OverviewTypeDefine.ScienceQueue.SCIENCE_QUEUE_2ND then
                if GlobalDataCtr.checkIsGreenServer() then -- 怀旧服跳建筑
                    gotoCreateBuild(data.buildType)
                else
                    -- 正式服跳转周卡
                    local param = {index = 2,subIndex = 2}
                    require("game.kpiCenter.kpiCenterController").showMainView(param)
                end
            else
                handleCommonGoto(data, stateInfo)
            end
        end
    elseif data.subType == OverviewTypeDefine.ScienceQueue.HighTech then
        if state == OverviewTypeDefine.State.Doing or state == OverviewTypeDefine.State.Idle then
            local HighTechBookView = Drequire("game.HighTech.HighTechView")
            local view = HighTechBookView.create()
            PopupViewController:call("addPopupInView", view)
        elseif state == OverviewTypeDefine.State.Lock then
            gotoTarget(1, data.buildType)
        end
    elseif data.subType == OverviewTypeDefine.ScienceQueue.RaceTech then
        if state == OverviewTypeDefine.State.Doing or state == OverviewTypeDefine.State.Idle then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("ScienceRaceView"), "name")
            LuaController:call("openPopViewInLua", dict)
        elseif state == OverviewTypeDefine.State.Lock then
            gotoTarget(1, data.buildType)
        end
    elseif data.subType == OverviewTypeDefine.ScienceQueue.ForeignTech then
        if state == OverviewTypeDefine.State.Doing or state == OverviewTypeDefine.State.Idle then
            ForeignCiviTechController:showView()
        elseif state == OverviewTypeDefine.State.Lock then
            gotoTarget(1, data.buildType)
        end
    end
end

local function handleSoldiersGoto(data, stateInfo)
    local state = stateInfo.state
    if state == OverviewTypeDefine.State.Lock  then
        gotoCreateBuild(data.buildType)
    else
        handleCommonGoto(data, stateInfo)
    end
end

local function handlePierGoto(data, stateInfo)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TimeRwdShowView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

local function handleMonsterGoto(data, stateInfo)
    local state = stateInfo.state
    if stateInfo.state ~= OverviewTypeDefine.State.Lock then
        gotoTarget(2)
    else 
        LuaController:call("openJoinAllianceView")
    end
end

local function handleHospitalGoto(data, stateInfo)
    local state = stateInfo.state
    if state == OverviewTypeDefine.State.Doing then
        local qid = QueueController:call("getMinTimeQidByType", data.buildType)        
        local qInfo = allQueuesInfos[qid]
        if qInfo then
            local key = qInfo:getProperty("key")
            if key ~= "" then
                local targetId = math.floor(tonumber(key) / 1000)
                gotoTarget(1, targetId)
            end
        end
    elseif state == OverviewTypeDefine.State.Idle or state == OverviewTypeDefine.State.Lock then            
        gotoTarget(1, data.buildType)            
    end
end

local function handleAllianceGoto(data, stateInfo)
    local state = stateInfo.state
    if state ~= OverviewTypeDefine.State.Lock then
        if data.subType == OverviewTypeDefine.AllianceType.AllianceTreasure then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("AllianceDailyPublishView"), "name")
            LuaController:call("openPopViewInLua", dict)
        elseif data.subType == OverviewTypeDefine.AllianceType.AllianceDonate then
            if CCCommonUtilsForLua:call("isTestPlatformAndServer", "alliance_science_ui") then
                local view = Drequire("game.alliance.AllianceScienceView"):create()
                PopupViewController:addPopupInView(view)
            else
                local dic = CCDictionary:create()
                dic:setObject(CCString:create("AllianceScienceView"), "name")
                LuaController:call("openPopViewInLua", dic)
            end
        end
    else 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local isInAlliance = playerInfo:call("isInAlliance") 
        if not isInAlliance then
            LuaController:call("openJoinAllianceView")
            return
        else
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("AllianceInfoView"), "name")
            dict:setObject(playerInfo:getProperty("allianceInfo"), "info")
            dict:setObject(CCString:create("false"), "bRef")
            LuaController:call("openPopViewInLua", dict) 
        end
        
        -- if data.subType == OverviewTypeDefine.AllianceType.AllianceTreasure then
        --     local OverviewController = require("game.CommonPopup.OverviewNew.OverviewController").getInstance()
        --     local data = OverviewController:getServerData(data.type, data.subType)
        --     if data then
        --         local timeInterval = data.params.timeInterval
        --         local leftAllianceTime = data.params.leftAllianceTime
        --         if timeInterval and leftAllianceTime then
        --             timeInterval = tonumber(timeInterval)
        --             leftAllianceTime = tonumber(leftAllianceTime)
        --             if leftAllianceTime / 1000 + timeInterval > WorldController:call("getInstance"):call("getTime") / 1000 then
        --                 CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100321"))
        --             end
        --         end
        --     end
        -- end
    end
end

local function handleNewNavigationGoto(data, stateInfo)
    local state = stateInfo.state
    local ctl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
    if state == OverviewTypeDefine.State.Lock then
        ctl:showPopView(1)
    elseif stateInfo == OverviewTypeDefine.State.Complete then
        if data.subType == 0 then
            handlePierGoto(data, stateInfo)
        else 
            ctl:showPopView(1)
        end
    else
        ctl:showPopView(1)
    end
end

local function handleTheHeavens(data, stateInfo)
    local state = stateInfo.state
    if state == OverviewTypeDefine.State.Lock then
        gotoTarget(1, data.buildType) 
    else 
        local view = Drequire("game.TheHeavens.TheHeavensMainView"):create()
        PopupViewController:addPopupInView(view)
    end
end

local function handleArkhamFactoryGoto(data, stateInfo)
    local state = stateInfo.state
    if state == OverviewTypeDefine.State.Lock then
        gotoTarget(1, data.buildType)
    else
        if ArkhamFactoryController:isOpen() then
            ArkhamFactoryController:open()
        end
    end
end

local function handleTournamentGoto(data, stateInfo)
    local state = stateInfo.state
    if state == OverviewTypeDefine.State.Lock then
        gotoTarget(1, data.buildType)
    else 
        local TournamentController = require("game.tournament.TournamentController").getInstance()
        TournamentController:openLadder()
    end
end

local function handleAlchemyWorkShopGoto(data, stateInfo)
    local state = stateInfo.state
    if state == OverviewTypeDefine.State.Lock then
        gotoTarget(1, data.buildType)
    else 
        if CCCommonUtilsForLua:isFunOpenByKey("alchemy_workshop_formula_open") then
            local view = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopView"):create()
            PopupViewController:addPopupInView(view)
        else
            local view = Drequire("game.workShop.AlchemyHouseView"):create()
            PopupViewController:addPopupInView(view)
        end
    end
end

local function handleNCPetConTractGoto(data, stateInfo)
    local state = stateInfo.state
    if state == OverviewTypeDefine.State.Lock then
        NightCityController:getInstance():gotoScene("8880001") -- 魔物森林
    else 
        require("game.NightCity.nightPet.NCPetConTract.NCPetConTractCtl").getInstance():showPopView()
    end
end

local function handleTroopGoto(data, stateInfo)
    local state = stateInfo.state
    if state == OverviewTypeDefine.State.Lock then
        if data.param1 ~= nil and string.find(data.param1, "vip") ~= nil then
            local vipView = Drequire("game.Vip.VipDetailView"):create()
            PopupViewController:addPopupInView(vipView)
        elseif data.param2 ~= nil then -- 跳转
            local arr = data.param2 and string.split(data.param2, ";") or {}
            CCCommonUtilsForLua.jumpToTarget(arr[1], arr[2])
        else
            gotoTarget(1, data.buildType)
        end
    else 
        local marchInfoMap = WorldController:call("getInstance"):getProperty("m_marchInfo")  
        if stateInfo.marchUuid ~= nil then
            local marchInfo = marchInfoMap[stateInfo.marchUuid] 
            if marchInfo then
                local marchTag = marchInfo:getProperty("marchTag")
                local endPointIndex = marchInfo:getProperty("endPointIndex")
                local marchType = marchInfo:getProperty("marchType")
                if SceneController:call("getCurrentSceneId") ~= SCENE_ID_WORLD then
                    SceneController:call("gotoScene", SCENE_ID_WORLD, false, true)
                end
                WorldMapView:call("gotoTroop", stateInfo.qid, 0.5)
            end
        end
    end
end

local function handleFortGoto(data, stateInfo)
    local state = stateInfo.state
    if state == OverviewTypeDefine.State.Lock then
        gotoCreateBuild(data.buildType)
    else
        handleCommonGoto(data, stateInfo)
    end    
end


OverviewGotoHandler._gotoHandler = {
    [OverviewTypeDefine.Type.Building] = handleBuildGoto,
    [OverviewTypeDefine.Type.SoldierTrain] = handleSoldiersGoto,
    [OverviewTypeDefine.Type.Science] = handleScienceGoto,
    [OverviewTypeDefine.Type.ArkhamFactory] = handleArkhamFactoryGoto,
    [OverviewTypeDefine.Type.AlchemyWorkShop] = handleAlchemyWorkShopGoto,
    [OverviewTypeDefine.Type.NewNavigation] = handleNewNavigationGoto,
    [OverviewTypeDefine.Type.TheHeavens] = handleTheHeavens,
    [OverviewTypeDefine.Type.Tournament] = handleTournamentGoto,
    [OverviewTypeDefine.Type.NCPetConTract] = handleNCPetConTractGoto,
    [OverviewTypeDefine.Type.Alliance] = handleAllianceGoto,
    [OverviewTypeDefine.Type.Troop] = handleTroopGoto,
    [OverviewTypeDefine.Type.Pier] = handlePierGoto,
    [OverviewTypeDefine.Type.Fort] = handleFortGoto,
    [OverviewTypeDefine.Type.Monster] = handleMonsterGoto,
    [OverviewTypeDefine.Type.Hospital] = handleHospitalGoto,
}



return OverviewGotoHandler
