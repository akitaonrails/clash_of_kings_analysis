

local JumpPageController = class("JumpPageController")

JumpPageController.MainPageId_1 = 1
JumpPageController.SubPageId_1 = 1
JumpPageController.ActView57189_SubPage_FuLiShop = 1    --节日狂欢-福利商店
JumpPageController.ActView57189_SubPage_HaoHuaShop = 2  --节日狂欢-豪华商店


local function onOpenFuMoView( tblParams )
    dump(tblParams, "JumpPageController:onOpenFuMoView+++")
    local view = Drequire("game.FuMo.FuMoView").create(tblParams)
    PopupViewController:call("addPopupInView", view)
    return
end

local function onOpenDragonBagView( tblParams )
    PopupViewController:call("removeAllPopupView")
    DragonManager.openDragonBag()
    return
end

local FourthAnniversaryView_SubView_Auto = "-1"
local FourthAnniversaryView_SubView_Cake = "2"
local function onOpenFourthAnniversaryView( tblParams )
    dump(tblParams, "JumpPageController:onOpenFourthAnniversaryView+++")
    local openActIndex = nil
    if tblParams then
        openActIndex = tonumber(tblParams.subViewId)
        if tblParams.subViewId == FourthAnniversaryView_SubView_Auto then 
            local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
            openActIndex = FourthAnniversaryData:getOpenActIndex()
            if openActIndex < 1 then 
                dump(openActIndex, "error, fail to open any 4th year view+++")
                return false
            end
        elseif tblParams.subViewId == FourthAnniversaryView_SubView_Cake then 
            local isActOpen = require("game.activity.FourthAnniversary.Cake.CakeController").getInstance():isActivityOpen()
            if not isActOpen then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
                return false
            end
        end
    end
    if not openActIndex then 
        return false
    end
    -- dump(openActIndex,"openActIndex+++")
    local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryView"):create(openActIndex)
    if view then
        PopupViewController:addPopupView(view)
        return true
    end
    return false
end

local JumpPageController_Fun_Map={
    ["FuMoView"] = onOpenFuMoView,
    ["FourthAnniversaryView"] = onOpenFourthAnniversaryView,
    ["DragonBagView"] = onOpenDragonBagView,
}

--根据cmd跳转
-- paramsTbl = {
--     cmd = paramsTbl[1], --"j2p"
--     actId = paramsTbl[2],
--     mainViewId = paramsTbl[3],
--     subViewId = paramsTbl[4],
--     allPara = itemPara
--     }
function JumpPageController:jump2PageByCmd( paramsTbl )
    dump(paramsTbl,"JumpPageController.jump2PageByCmd+++")
    if not paramsTbl then 
        dump("empty paramsTbl+++")
        return false
    end    	

    if paramsTbl.cmd ~= "j2p" then 
        dump("not j2p cmd+++")
        return false
    end

    if paramsTbl.actId ~= nil and  paramsTbl.actId ~= "" then 
        self:jump2ActivityPage(
                            {
                                actId = paramsTbl.actId,
                                mainViewId = paramsTbl.mainViewId,
                                subViewId = paramsTbl.subViewId,
                                allPara = paramsTbl.allPara 
                            })
    else
        self:jump2CommonPage(
                            {
                                mainViewId = paramsTbl.mainViewId,
                                subViewId = paramsTbl.subViewId,
                                allPara = paramsTbl.allPara
                            })
    end
    return true
end

--根据活动id跳转
-- local paramsTbl = {
--         actId = ""
--         mainViewId = ""
--         subViewId = "" 
--         allPara = ""
--     }
function JumpPageController:jump2ActivityPage(paramsTbl)
    dump("JumpPageController:jump2ActivityPage+++")
    if not paramsTbl or not paramsTbl.actId then 
        return 
    end
    local actId = paramsTbl.actId
    local mainViewId = paramsTbl.mainViewId
    local subViewId = paramsTbl.subViewId
    local allPara = paramsTbl.allPara
    ActivityController.getInstance():openActUI(tostring(actId),paramsTbl)
end

--根据页面id跳转
-- local paramsTbl = {
--         mainViewId = ""
--         subViewId =  ""
--         allPara = ""
--     }
function JumpPageController:jump2CommonPage(paramsTbl)
    local ret = nil
    dump(paramsTbl, "JumpPageController:jump2CommonPage+++")
    if not paramsTbl then 
        return ret
    end

    if JumpPageController_Fun_Map[paramsTbl.mainViewId] then 
        ret = JumpPageController_Fun_Map[paramsTbl.mainViewId](paramsTbl)
    end
    return ret
end

--根据itemId,itemType跳转
-- local paramsTbl = {
--          itemId = itemId
--          itemType = itemType
-- }   
function JumpPageController:jump2PageByItemInfo( paramsTbl )
    dump(paramsTbl,"JumpPageController.jump2PageByItemInfo+++")
    if not paramsTbl then 
        return 
    end
    local itemId = paramsTbl.itemId
    local itemType = paramsTbl.itemType
    if nil == itemId then
        return 
    end

    if itemId == 211429 or itemId == 211430 then
        require("game.activity.Sacrifice.ActivitySacrificeView")
        if nil ~= ActivitySacrificeView then
            PopupViewController:call("addPopupInView", ActivitySacrificeView.create())
        end
        return
    end

    if itemId == 212054 or itemId == 212055 then --坐标侦查道具 
        local view = Drequire("game.Spy.PlayerSearchView"):create(itemId)
        PopupViewController:addPopupView(view)
    end

    if itemId == 212162 or itemId == 212163 then --57189
        if  ActivityController.getInstance():isActivityOpen("57189") then 
            ActivityController.getInstance():openActUI("57189")
        else          
            CCCommonUtilsForLua:call("flyText",_lang("E100172"))
        end
    end

    if itemId == 36002439 then  --领主死斗
        if CCCommonUtilsForLua:isFunOpenByKey("player_battle") then
            require("game.fightDeath.FightDeathController").getInstance():openStartView()
        else
            CCCommonUtilsForLua:call("flyText",_lang("E100172"))
        end
        return
    elseif itemId == 36001877 then  --鹤嘴锄
        CCCommonUtilsForLua.jumpToTarget(7, "65")
        return
    end

    -- 试炼扫荡卷 打开英雄试炼
    if itemId == 213575 then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("HeroTowerHomeView"), "name")
        LuaController:call("openPopViewInLua", dict)
    end

    if itemType == 52 or itemType == 53 then
        local quickUpgradeConfirmView = Drequire("game.QuickUpgrade.QuickUpgradeConfirmView"):create(itemId, itemType)
        PopupViewController:addPopupView(quickUpgradeConfirmView)
    end

    if itemType == 60 then
        local itemShareView = Drequire("game.CommonPopup.ItemShareView"):create(itemId)
        PopupViewController:addPopupView(itemShareView)
    end

    if itemType == 79 then
        local OpenGranaryController = require("game.OpenGranary.OpenGranaryController") -- 开仓放粮
        OpenGranaryController:placeGranary(itemId)
    end

     if itemType == 77 then
        local view = Drequire("game.FestivalActivities.TreasureMap.TreasureMapActView"):create()
        if view then
           PopupViewController:addPopupInView(view)
        end
    end

    -- 新魔镜 & 限时魔镜
    if itemId == 36006207 or itemId == 36006366 then
        local MirroSelectManager = require("game.mirro.MirroSelectManager")
        if MirroSelectManager == nil then
            return
        end
    
        if MirroSelectManager.mirroFindCount >= MirroSelectManager.mirroMaxUseTime then
            CCCommonUtilsForLua:call("flyText", getLang("104745"))
            return
        end
    
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if mainCityLv < MirroSelectManager.getMinUnlockLevel() then
            CCCommonUtilsForLua:call("flyText", getLang("104744", tostring(MirroSelectManager.getMinUnlockLevel())))
            return
        end
    
        local view = Drequire("game.mirro.MirroSelectView"):create(true, itemId)
        PopupViewController:addPopupView(view)
        return
    end
    --天使羽毛
    if itemId == 36005606 then
        require("game.army.angel.AngelArmyController").getInstance():jumpView()
    end
     
    --魔宠石头
    if itemId >=36008823 and itemId<=36008826 then
        require("game.NightCity.nightPet.NCPetConTract.NCPetConTractCtl").getInstance():gotoConTractCallView(itemId)
    end

    -- 深渊币
    if itemId == 36013921 then
        AbyssWarController:getInstance():createShopView()
    end
   
end


return JumpPageController

