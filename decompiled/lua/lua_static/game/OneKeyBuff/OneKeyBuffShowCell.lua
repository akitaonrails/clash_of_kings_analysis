local OneKeyBuffManager = require("game.OneKeyBuff.OneKeyBuffManager")
local OneKeyBuffShowCell = class("OneKeyBuffShowCell", function()
    return cc.Layer:create()
end)

local touchDelta = 100

function OneKeyBuffShowCell:create(idx)
    local ret = OneKeyBuffShowCell.new()
    Drequire("game.OneKeyBuff.OneKeyBuffShowCell_ui"):create(ret)
    
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret:setTouchEnabled(true)
    ret:registerScriptTouchHandler(onTouch)
    ret:setSwallowsTouches(false)

    return ret
end

function OneKeyBuffShowCell:refreshCell(info , idx)
    if nil == info or not info.itemId then 
        return
    end
    self.m_info = info
    self.m_index = idx
-- -     "color"     = "4"
-- -     "endTime"   = 0
-- -     "icon"      = "item500"
-- -     "itemId"    = "200412"
-- -     "startTime" = 0
    dump(info, "infoinfoinfo")
    --itemId num
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.m_info.itemId), self.ui.m_picNode1, CCSizeMake(100, 100))

    self.ui.m_limitL_count3:setString(self.m_info.num)

    local type2 = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(self.m_info.itemId), "type2")
    if type2 then
        self.m_info.statusType = type2
        if OneKeyBuffManager.m_statusTimeTbl[type2] then
            self.m_info.startTime = OneKeyBuffManager.m_statusTimeTbl[type2].startTime
            self.m_info.endTime = OneKeyBuffManager.m_statusTimeTbl[type2].endTime
        end
    end
    
    -- dump(self.m_info, "OneKeyBuffShowCell:refreshCell")
    --upadte time
    if self.m_cdScheduleId then
        self:getScheduler():unscheduleScriptEntry(self.m_cdScheduleId)
    end
    local startTime = tonumber(self.m_info.startTime)
    local endTime = tonumber(self.m_info.endTime)
    if startTime and endTime and startTime > 0 and endTime > 0 and (endTime - startTime) > 0 then
        local now = GlobalData:call("getTimeStamp")
        self.m_countLeftTime = endTime / 1000 - now 
        self:updateLeftTime()
        self.m_cdScheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateLeftTime() end, 1, false)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_picNode1:getChildByTag(GOODS_ICON_TAG), false)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_picNode1:getChildByTag(GOODS_BG_TAG), false)
    else
        --非使用状态，并且数量为0
        if tonumber(self.m_info.num) <= 0  then
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_picNode1:getChildByTag(GOODS_ICON_TAG), true)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_picNode1:getChildByTag(GOODS_BG_TAG), true)
        else
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_picNode1:getChildByTag(GOODS_ICON_TAG), false)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_picNode1:getChildByTag(GOODS_BG_TAG), false)
        end
    end
end

function OneKeyBuffShowCell:updateLeftTime(  )
    if self.m_countLeftTime > 0 then
        self.m_countLeftTime = self.m_countLeftTime - 1
        local finalStr = CC_SECTOA(self.m_countLeftTime)
        self.ui.m_limitL_count3:setString(finalStr)
    else
        if self.m_cdScheduleId then
            self:getScheduler():unscheduleScriptEntry(self.m_cdScheduleId)
        end
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_info.itemId))
        if tinfo == nil then
            return
        end

        local count = tinfo:call("getCNT")
        self.ui.m_limitL_count3:setString(count)
    end 
end

function OneKeyBuffShowCell:onExit(  )
    if self.m_cdScheduleId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_cdScheduleId)
    end 
end

function OneKeyBuffShowCell:onEnter()
end

function OneKeyBuffShowCell:onTouchBegan(x, y)
    self.m_touchType = 1
    self.m_startTouchPt = cc.p(x, y)
    return true
end

function OneKeyBuffShowCell:onTouchMoved(x, y)
    if self.m_touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > touchDelta then
            self.m_touchType = 0
        end
    end
end

function OneKeyBuffShowCell:onTouchEnded(x, y)
    if 1 == self.m_touchType and isTouchInside(self.ui.m_picBG1, x, y) then
        Dprint("OneKeyBuffShowCell:onTouchEnded")

    end
end

return OneKeyBuffShowCell