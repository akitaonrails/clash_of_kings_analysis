--[[ 
    任务控制类
    2019.8.5   Awen
 ]]
local integrateTaskController = class("integrateTaskController")
integrateTaskController.__index = integrateTaskController

function integrateTaskController:ctor()
    return self
end

function integrateTaskController:getViewKey()
    return "integrateTask"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateTaskController:checkOpen()
    local open = CCCommonUtilsForLua:isFunOpenByKey("quest_group_mode")
    open  = open and (not CCCommonUtilsForLua:isFunOpenByKey("old_task_manager"))

    local AchievementTaskController = require("game.WelfareIntegrate.AchievementTask2026.AchievementTaskController")
    local open1 = AchievementTaskController:getInstance():getActOpenStatus()
    if open1 then return false end -- 成就任务开启，领主任务就关闭
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateTaskController:getTipsCount()
    return QuestController:call("getInstance"):call("getCompleteQuestNum")
end

-- 必须实现的函数，创建对应页面
function integrateTaskController:createView(viewSize)
    local view = Drequire("game.quest.QuestMainLayer"):create(cc.size(viewSize.width, viewSize.height + 80), true)
    return view
end

-- 必须实现的函数
function integrateTaskController:getObjName()
    return getLang("182250")  --182250=领主任务
end

-- 必须实现的函数
function integrateTaskController:getObjIcon()
    CCLoadSprite:call("doResourceByCommonIndex", 2, true)
    local pic = "feedback_wsj.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isDef then
        spr:setScale(0.9)
        spr:setPosition(-5,0)
    end
    return spr
end

return integrateTaskController

