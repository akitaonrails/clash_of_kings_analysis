local TutorialBossModel = class('TutorialBossModel')

function TutorialBossModel:init( control )
	self.control = control
	self.m_bossData = nil
	self.m_loadData = false
end

function TutorialBossModel:parse( tbl )
	self.m_loadData = true
	self.m_bossData = tbl
end

function TutorialBossModel:getBossData()
	return self.m_bossData
end

function TutorialBossModel:getBossDataByKey(key)
	-- 取bossdata中的字段
	local bossData = self.m_bossData or {}
	return bossData[key]
end

function TutorialBossModel:isLoadData( ... )
	--是否加载完数据
	return self.m_loadData
end

function TutorialBossModel:parsePushBossData(data)
	--推送数据
	if not self.m_loadData then
		return
	end
	data = data or {}
	for k,v in pairs(data) do
		self.m_bossData[k] = v
	end
end

function TutorialBossModel:getBoxList()
	-- 宝箱列表
	local subPointList = self.m_bossData.subPointList or {}
	return subPointList
end

function TutorialBossModel:getResourceList()
	-- 矿山列表
	local subPointList = self.m_bossData.subPointList or {}
	return subPointList
end

function TutorialBossModel:getCurMarchViewPoint()
	local data = self.m_bossData
    if table.isNilOrEmpty(data) then
        return false
    end
    
    local now = WorldController:call("getTime")
    local startTime = tonumber(data.bornTime or 0)
    local allTime = tonumber(data.pathNeedTime or 0)
	local t = (now - startTime) / allTime--行走的百分比
    if t>1 then
        return false
    end
    t = math.min(t, 1)
    t = math.max(t, 0)
    local startTileP = WorldController:call("getPointByIndex", tonumber(data.bornPoint or 0))
    local endTileP = WorldController:call("getPointByIndex", tonumber(data.deadPoint or 0))
    local endPointMap = WorldController:call("getViewPointByTilePoint", endTileP)
    local startPointMap = WorldController:call("getViewPointByTilePoint", startTileP)
    local xMove = (endPointMap.x - startPointMap.x) * t
    local yMove = (endPointMap.y - startPointMap.y) * t
    local posX = startPointMap.x + xMove
    local posY = startPointMap.y + yMove
    
    local point  = WorldController:call("getTilePointByViewPoint", ccp(posX, posY))
    local curIndex = WorldController:call("getIndexByPoint", point)
	-- local curViewPoint = WorldController:call("getViewPointByTilePoint", point)
	local curViewPoint = cc.p(posX, posY)
	return curIndex,curViewPoint
end

return TutorialBossModel