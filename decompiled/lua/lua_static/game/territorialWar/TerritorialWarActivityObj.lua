--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         活动入口卡片数据                                       *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarActivityObj = class("TerritorialWarActivityObj", function ()
    return ActivityEventObjForLua:call("create")
end)


function TerritorialWarActivityObj.create( params )
    local ret = TerritorialWarActivityObj.new()
    if ret:init(params) == false then
        ret = nil
    end
    return ret
end

-- 可重载
function TerritorialWarActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
    self.openActivityId = params:valueForKey("openActivityId"):getCString()
end

function TerritorialWarActivityObj:getGameTickStr( )
    require("game.territorialWar.TerritorialWarController")
    local state = TerritorialWarController.getInstance():getMenuCurState()
    local str   = "52525438"

    if state == 0 then 
        str = "52525438" --52525438=休息阶段：{0}\n下一阶段：报名
    end
    if state == 1 then 
        str = "52525439" --52525439=报名阶段：{0}\n下一阶段：匹配
    end
    if state == 2 then 
        str = "52525440" --52525440=匹配阶段：{0}\n下一阶段：战斗
    end
    if state == 3 then 
        str = "52525441" --52525441=战斗阶段：{0}\n下一阶段：发奖
    end
    if state == 4 then 
        str = "52525442" --52525442=发奖阶段：{0}\n下一阶段：休息
    end
    
    local t = TerritorialWarController.getInstance():getCurStateEndTime()
    if t == nil then 
        return ""
    end
    local endTime = CC_SECTOA(t)
    return getLang(str, endTime)
end

function TerritorialWarActivityObj:getCurActivityStageAndLeftTime( )
    -- return self:getNormalCurActivityStageAndLeftTime()
    return ActivityStage.ActivityStage_Running, -1
end

-- function TerritorialWarActivityObj:getGameTickStr()
--     return self:getNormalGameTickStr()
-- end

function TerritorialWarActivityObj:requestActivityDetail(  )
    require("game.territorialWar.TerritorialWarController")
    TerritorialWarController.getInstance():requestActivityDetail()
end


function TerritorialWarActivityObj:isRelatedSwitchOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("territorial_war") 
    and FunOpenController:isShow("act_57685") and isCrossServerNow()==false then 
        return true
    end
    return false
end

function TerritorialWarActivityObj:getIconFrame()
	CCLoadSprite:call("doResourceByCommonIndex", 500, true)
	return utils.getSafeSpriteFrame( "Ativity_iconLogo_29.png", "Ativity_iconLogo_1.png")
end

return TerritorialWarActivityObj