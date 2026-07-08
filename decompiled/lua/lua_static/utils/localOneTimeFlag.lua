-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-28 14:39:24

--[[
    描述:设置一个一段 duration 之内用一次的flag
    默认返回false
    只有一次设置为true 的机会
    之后只能设置为false
    设置为flase后 duration 之内不能再设置为true
    duration 默认1天
]]

local localOneTimeFlag = class("localOneTimeFlag")
utils.localOneTimeFlag = localOneTimeFlag

function localOneTimeFlag:ctor(key,duration)
    self.m_key = key
    self.m_duration = duration or 86400
end

function localOneTimeFlag:canSetOneDayFlagTrue( )
    local key = self.m_key
    local saveTime = utils.accessLocal(key,nil,'')
    if string.isNilOrEmpty(saveTime) then
        return true
    end

    local timeArr = string.split(saveTime,";")
    if #timeArr == 3 then
        local st = tonumber(timeArr[2])
        local chFlag = timeArr[3] == '1'

        if utils.timeNow() > st then
            return true
        end

        return not chFlag
    end
    return false
end

function localOneTimeFlag:getFlag( )
    local key = self.m_key
    local saveTime = utils.accessLocal(key,nil,"")

    if string.isNilOrEmpty(saveTime) then
        return false
    else
        local timeArr = string.split(saveTime,";")
        if #timeArr == 3 then
            local st = tonumber(timeArr[2])
            if utils.timeNow() > st then
                return false
            end

            return timeArr[1] == '1'
        end

        return false
    end
end

function localOneTimeFlag:setFlagTrue(  )
    local key = self.m_key
    local saveTime = utils.accessLocal(key,nil,"")

    local timeNow = utils.timeNow()
    local timeEnd = utils.trimTimeStampToZero(timeNow) + self.m_duration
    if string.isNilOrEmpty(saveTime) then
        utils.accessLocal(key,string.format("1;%s;1",timeEnd))
    else
        if self:canSetOneDayFlagTrue() then
            utils.accessLocal(key,string.format("1;%s;1",timeEnd))
        end
    end
end

function localOneTimeFlag:setFlagFalse(  )
    local key = self.m_key
    local saveTime = utils.accessLocal(key,nil,"")
    if not string.isNilOrEmpty(saveTime) then
        local timeArr = string.split(saveTime,";")
        if #timeArr == 3 then
            utils.accessLocal(key,string.format("0;%s;1",timeArr[2]))
        end
    else
        utils.accessLocal(key,string.format("0;%s;1",utils.trimTimeStampToZero(utils.timeNow()) + self.m_duration))
    end
end

function localOneTimeFlag:setFlag( isTrue )
    if isTrue then
        self:setFlagTrue()
    else
        self:setFlagFalse()
    end
end

function localOneTimeFlag:getSavedStr(  )
    return utils.accessLocal(self.m_key)
end

function localOneTimeFlag:reset(  )
    utils.accessLocal(self.m_key,"")
end

return localOneTimeFlag