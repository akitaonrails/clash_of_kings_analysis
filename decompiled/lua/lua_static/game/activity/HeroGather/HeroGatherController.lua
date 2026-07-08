local HeroGatherController =class("HeroGatherController")

local HeroGatherInstance =nil 

function HeroGatherController:getInstance()
    if HeroGatherInstance ==nil then
        HeroGatherInstance =HeroGatherController.new()
        guiCommonGlobal.controllerAutoPurge(HeroGatherInstance)
    end
    return HeroGatherInstance
end

function HeroGatherController:ctor()
    self.alreadyReward =false
end

function HeroGatherController:handlePushedMsg(tbl)
    GlobalData:call("shared"):setProperty("generalChoiceOpenKey", tonumber(tbl.generalChoiceOpenKey))
    self:tryCreateIcon()
    self:tryShowIcon()
end

function HeroGatherController:isCanOpenView()
    local openKey =GlobalData:call("shared"):getProperty("generalChoiceOpenKey")
    --活动开启条件：1、主堡达到四级 2、开关开启 3、新玩家
    return CCCommonUtilsForLua:isFunOpenByKey("general_choice_open") and openKey==1 and not isCrossServerNow()
end

function HeroGatherController:getIconConfig()
    return {iconName ="game.activity.HeroGather.HeroGatherIcon", iconType = 6, order = 3}
end

function HeroGatherController:tryCreateIcon()
    if not self:isCanOpenView() then
        return
    end
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType ="create"})
end

function HeroGatherController:tryShowIcon( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType ="visibility",visible =isShow})
end

function HeroGatherController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"})
end

function HeroGatherController:showView()
    if not self:isCanOpenView() then
        return 
    end
    local view =Drequire("game.activity.HeroGather.HeroGatherView"):create()
    PopupViewController:addPopupView(view)
end

function HeroGatherController:reqData()
    utils.requestServer("general_choice.data",nil,nil,function ( tbl )
        self:parseData(tbl)
    end)
end
function HeroGatherController:parseData(tbl)
    if tbl.time then
        self.m_time =tonumber(tbl.time)
    end
    if tbl.rewardId then
        self.m_rewardId = tbl.rewardId
    end
    self.m_HeroId =tbl.dataList
    CCSafeNotificationCenter:call("postNotification", "HeroGather_refreshUI")
end

function HeroGatherController:reqChoiceData(generalId)
    utils.requestServer("general_choice.choice",{{"generalId",CCString:create(generalId)}},nil,function ( tbl )
        self:parseChoiceData(tbl)
    end)
end
function HeroGatherController:parseChoiceData(tbl)
    if tbl.time then
        self.m_choiceTime =tbl.time
    end
    self.HeroId =tbl.dataList
    self:reqData()
end

function HeroGatherController:reqReceiveData()
    utils.requestServer("general_choice.receive",nil,nil,function ( tbl )
        self:parseReceiveData(tbl)
    end)
end
function HeroGatherController:parseReceiveData(tbl)
    createTableFlyReward(tbl.rewards)
end

return HeroGatherController