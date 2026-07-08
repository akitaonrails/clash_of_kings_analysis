-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-19 15:37:36

-- 红点管理基类

local RedDotMgr = class("RedDotMgr")

function RedDotMgr:ctor(redDotGroup)
    self.m_redDotGroup = redDotGroup

    self.m_onRedDotChangeEvent =      utils.getEventClass():new()
    self:reset()
end

function RedDotMgr:getOneDayFlag( dot_key )
    self.m_oneDayFlags = self.m_oneDayFlags or {}
    if not self.m_oneDayFlags[dot_key] then
        self.m_oneDayFlags[dot_key] = utils.getExtendClass("localOneTimeFlag"):create(string.format("%s_1dk_%s",self.m_redDotGroup,dot_key))
    end
    return self.m_oneDayFlags[dot_key]
end

function RedDotMgr:getRedDotChangeEvent(  )
    return self.m_onRedDotChangeEvent
end

function RedDotMgr:reset(  )
    self.m_redDotArr = {}
end

function RedDotMgr:purge()
    self:reset()
end

function RedDotMgr:getRedDotGroup(  )
    return self.m_redDotGroup
end

function RedDotMgr:addDot( dot_key, force_add )
    if not table.findVar(self.m_redDotArr,dot_key) then
        if force_add then
            table.insert(self.m_redDotArr,dot_key)
            self.m_onRedDotChangeEvent:emit({redDotGroup = self.m_redDotGroup, totalCount = #self.m_redDotArr, modType = 'add', modKey = dot_key})
        else
            local tf = self:getOneDayFlag(dot_key)
            if tf and (tf:getFlag() or (not tf:getFlag() and tf:canSetOneDayFlagTrue())) then
                tf:setFlag(true)
                table.insert(self.m_redDotArr,dot_key)
                self.m_onRedDotChangeEvent:emit({redDotGroup = self.m_redDotGroup, totalCount = #self.m_redDotArr, modType = 'add', modKey = dot_key})
            end
        end
    end
end

function RedDotMgr:removeDot( dot_key,force_remove )
    local idx = table.findVar(self.m_redDotArr,dot_key)
    local rmv = idx and table.remove(self.m_redDotArr,idx)
    if rmv or force_remove then
        local tf = self:getOneDayFlag(dot_key)
        if tf then
            tf:setFlag(false)
        end
    end

    if rmv then
        self.m_onRedDotChangeEvent:emit({redDotGroup = self.m_redDotGroup,totalCount = #self.m_redDotArr, modType = 'rm', modKey = dot_key})
    end
end

function RedDotMgr:hasDot( dot_key )
    local flag = not string.isNilOrEmpty(dot_key) and table.contains(self.m_redDotArr,dot_key)
    return flag,flag and 1
end

function RedDotMgr:debugReset( dot_key )
    local tf = self:getOneDayFlag(dot_key)
    tf:reset()
end

return RedDotMgr