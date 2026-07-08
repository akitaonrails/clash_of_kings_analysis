-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-04 21:22:06

--[[
    描述:资源未下载完打开界面时的应急提示,最大到到99%
]]

local resNotReadyNotice = class("resNotReadyNotice")
utils.resNotReadyNotice = resNotReadyNotice

function resNotReadyNotice:ctor( minNum,maxNum,dialogId,intervalTime )
    self:reset( minNum,maxNum,dialogId,intervalTime )
end

function resNotReadyNotice:showNotice( no_progress )
    local nexNum = math.numInRange(self.m_curNum + self:getIncDelta(),self.m_minNum,self.m_maxNum)
    self.m_curNum = nexNum
    CCCommonUtilsForLua:call("flyHint", "", "", getLang(self.m_dialogId,no_progress and '' or nexNum))
end

function resNotReadyNotice:getIncDelta(  )
    local timeNow = utils.timeNow()
    local lastTime = self.m_lastTime or timeNow - self.m_intervalTime - 0.1
    local dt = timeNow - lastTime
    local flag = dt > self.m_intervalTime
    
    if flag then
        self.m_lastTime = timeNow
    end

    local s1,s2
    if dt < 60 then
        s1,s2 = 1,5
    elseif dt < 2 * 60 then
        s1,s2 = 10,50
    elseif dt < 3 * 60 then
        s1,s2 = 40,80
    else
        s1,s2 = 50,90
    end

    return flag and math.random(s1,s2) or 0
end

function resNotReadyNotice:reset( minNum,maxNum,dialogId,intervalTime )
    minNum = minNum or math.random(10,30)
    maxNum = maxNum or 99
    dialogId = dialogId or "5530050"
    intervalTime = 6

    self.m_lastTime = nil
    self.m_curNum = minNum
    self.m_minNum = minNum
    self.m_maxNum = maxNum
    self.m_dialogId = dialogId
    self.m_intervalTime = intervalTime
end

return resNotReadyNotice