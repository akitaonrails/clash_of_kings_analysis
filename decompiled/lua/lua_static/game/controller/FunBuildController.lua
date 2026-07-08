-- @Author: yanwei
-- @Date: 2022-07-06 18:21:56
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-06 18:21:56
-- 承接c++功能
local BUILD_COUNT = 75

--判断地块是否解锁
function FunBuildController:isTileUnlock(pos)
    pos = tonumber(pos)
    local tileMap = FunBuildController:call('m_tileMap')
    local tile = tileMap[pos]
    if tile then
        return tile:getProperty('unlock') == 1
    end
    return false
end

--根据建筑id找可建造的位置
function FunBuildController:getPosByBuildid(buildid, isFindExist)
    buildid = tonumber(buildid)
    if(isFindExist) then
        local _buildKey = FunBuildController:call('getMaxLvBuildByType',buildid)
        if (_buildKey > 0) then
            local _buildInfo = FunBuildController:call('getFunbuildForLua', _buildKey)
            return _buildInfo:getProperty('pos')
        end
    end
    
    for i=0, BUILD_COUNT-1 do
        if(self:isTileUnlock(i)) then
            local buildings = FunBuildController:call('getBuildByPos',i)
            if (string.find(buildings, tostring(buildid))~=nil) then
                local id = FunBuildController:call('getBuildIdByPos',i)
                if(id == 0)then
                    return i
                end
            end
        end
    end
    return -1
end