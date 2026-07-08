-- @Author: tangwen
-- @Desc:   元旦总管理类
-- @Note:   None

--[[
]]

local superClass = require("game.activity.BlackFriday2019.BlackFriday2019Mgr")
local NewYearDay2020Mgr = class("NewYearDay2020Mgr",superClass)

local SwitchIndex = utils.toNumberEnum({
    {"Libao",1},
    {"Nafu"},
    {"Shop"},
})

local _instance = nil
function NewYearDay2020Mgr.getInstance()
    if _instance == nil then
        _instance = NewYearDay2020Mgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewYearDay2020Mgr:showMainView(  )
    if not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", self:getDynRes()) then
            if CCCommonUtilsForLua:isFunOpenByKey("KPICenter") then
                local view = Drequire("game.KpiFestival2020.NewYearDay2020.NewYearDay2020ViewNew1"):create()
                PopupViewController:addPopupInView(view)
            else
                local view = Drequire("game.KpiFestival2020.NewYearDay2020.NewYearDay2020View"):create()
                PopupViewController:addPopupInView(view)
            end
        else
            self:getResNoticer():showNotice()
        end
    end
end

function NewYearDay2020Mgr:showMainViewNew(  )
    if not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", self:getDynRes()) then
            local view = Drequire("game.KpiFestival2020.NewYearDay2020.NewYearDay2020ViewNew2"):create()
                PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
    end
end

function NewYearDay2020Mgr:getBasinMgrIns(  )
    self.m_basinMgr = self.m_basinMgr or require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020BasinMgr").getInstance()
    return self.m_basinMgr
end

function NewYearDay2020Mgr:getShopMgrIns(  )
    self.m_shopMgrIns = self.m_shopMgrIns or require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020ShopMgr").getInstance()
    return self.m_shopMgrIns
end

function NewYearDay2020Mgr:getLogoPng(  )
    return "nyd_2020_02.png"
end

function NewYearDay2020Mgr:isIconOpen(  )
    -- local newMgrIns = require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance()

    -- cclog("NewYearDay2020Mgr:isIconOpen "..tostring(self:_isIconOpen()))
    -- cclog("NewYearDay2020Mgr:isIconOpen "..tostring(not self:tiemNotOpen()))
    -- cclog("NewYearDay2020Mgr:isIconOpen "..tostring(not newMgrIns:isIconOpen()))
    -- cclog("NewYearDay2020Mgr:isIconOpen "..tostring(not self:getHotMgrIns():isTimeEnd()))

    -- return  (self:_isIconOpen() and not self:tiemNotOpen()) or (not newMgrIns:isIconOpen() and not self:getHotMgrIns():isTimeEnd())

    if CCCommonUtilsForLua:isFunOpenByKey("KPICenter") then
        return not self:getHotMgrIns():isTimeEnd()
    end

    return (self:_isIconOpen() and not self:tiemNotOpen()) or (true and not self:getHotMgrIns():isTimeEnd())
end

function NewYearDay2020Mgr:tiemNotOpen(  )
	local actId = self:getActId()
	return not ActivityController.getInstance():isActivityOpenWithTime(actId)
end

function NewYearDay2020Mgr:getActId(  )
	return "57469"
end

function NewYearDay2020Mgr:_isIconOpen(  )
    return self:_isOpen("m_openFlag_gamble","discount_gamble") and 
     self:_isOpen("m_openFlag_mall","discount_mall")
end

function NewYearDay2020Mgr:getDynRes(  )
    return "NewYearDay2020_face"
end

function NewYearDay2020Mgr:getActId(  )
    return '57469'
end

function NewYearDay2020Mgr:purge(  )
    self.m_act_end_time = nil
    superClass.purge(self)
end

function NewYearDay2020Mgr:isActivityOpenWithTime(  )
    local act_end_time = self.m_act_end_time
    local act_open_flag = self.m_act_open_flag
    if act_end_time == nil then
        act_open_flag,act_end_time = ActivityController.getInstance():isActivityOpenWithTime(self:getActId())
        self.m_act_end_time = act_end_time
        self.m_act_open_flag = act_open_flag
    end
    return act_open_flag,act_end_time
end


return NewYearDay2020Mgr