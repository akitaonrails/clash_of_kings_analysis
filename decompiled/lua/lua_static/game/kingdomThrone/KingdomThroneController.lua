local KingdomThroneController = class("KingdomThroneController")
local _instance = nil
function KingdomThroneController.getInstance()
	if _instance == nil then
		_instance = KingdomThroneController.new()
	end
	return _instance
end

function KingdomThroneController:ctor()
    self.m_throneOccupyData = {}
end

function KingdomThroneController:reqKindomInfo(cityIndex)
    local cursId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
    local params = {{'serverId', CCInteger:create(cursId)},{'pointId', CCInteger:create(cityIndex)}}
    utils.requestServer('kingdom.throne.info', params, nil, function ( tbl,dict )
        self:parseThroneOccupyData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_KINGDOM_INFO_DATA", dict)
    end)
end

function KingdomThroneController:parseThroneOccupyData(tbl)
    local showData = {}
    local throneNewInfo = tbl.throneNewInfo or {}
    if table.isNilOrEmpty(throneNewInfo) then return end
    
    if throneNewInfo.currentOccupier then
        local tempCurrentOccupy = clone(throneNewInfo.currentOccupier or {})
        tempCurrentOccupy.showType = 1
        tempCurrentOccupy.subType = 1
        table.insert(showData,tempCurrentOccupy)
    end
    local _occupyRankList = throneNewInfo.topCharts or {}
    for i,v in ipairs(_occupyRankList) do
        local temp = clone(v or {})
        temp.showType = 2
        temp.subType = i==1 and 3 or 4
        if i == #_occupyRankList then
            temp.hideLine = true
        end
        table.insert(showData,temp)
    end
    self.m_throneOccupyData = showData
end

return KingdomThroneController