-- @Author: yanwei
-- @Date: 2022-11-02 10:24:28
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-11-02 10:24:28
-- 部队详情
local TroopInformationView = class("TroopInformationView", PopupBaseView)
local MarchDetailInfo = Drequire('game.WorldMapView.MarchDetailInfo')
local Utils = Drequire('game.formationTrain.utils.Utils')
local TroopInformationCell = class('TroopInformationCell', CCTableViewCell)

function TroopInformationView:create(marchId, pointId, uuid)
    CCLoadSprite:doResourceByCommonIndex(204, true)
    CCLoadSprite:doResourceByCommonIndex(502, true)
    CCLoadSprite:call('loadDynamicResourceByName', 'dragonCave')
    CCLoadSprite:call('loadDynamicResourceByName', 'newHero')
    local view = TroopInformationView.new()
    CCBLoadFile('TroopInformationView', view)
    if view:initView(marchId, pointId, uuid) then
        return view
    end
end

function TroopInformationView:initView(marchId, pointId, uuid)
    if not self:init(true, 1) then
        return false
    end
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self.m_marchId = marchId or ''
    self.m_marchInfo = WorldController:call("getWorldMarchInfoByUuid", self.m_marchId)
    self.m_pointId = pointId or -1
    self.m_uuid = uuid or ''
    self.m_marchDetailInfo = MarchDetailInfo.new()
    self.m_listData = {}

    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})

    self.m_title:setString(getLang('108585'))
    self:call('setModelLayerOpacity', 0)
    return true
end

function TroopInformationView:updateView()
    self.m_listData = self.m_marchDetailInfo:getTroopInformation()
    self.m_tableView:reloadData()
end

function TroopInformationView:sendRequest()

    if self.m_marchId == '' and self.m_pointId == -1 then
        return
    end
    local isHeiqishi = false
    if WorldController:call("getInstance"):call("MarchIsHeiqishi", self.m_marchId) then
        isHeiqishi = true
    end
    if self.m_pointId ~= -1 then
        -- 防守
        local params = {{"pointId", CCInteger:create(self.m_pointId)}}
        utils.requestServer("world.get.occupied.troops",params,nil,function ( tbl )
            self:onMarchDetail(tbl)
        end)
    else
        local params = {{"uuid", CCString:create(self.m_marchId)}}
        if isHeiqishi then
            table.insert(params, {"msFlag", CCInteger:create(1)})
        end
        if self.m_uuid ~= '' then
            table.insert(params, {'uid', CCString:create(self.m_uuid)})
        end
        utils.requestServer("world.get.march",params,nil,function ( tbl )
            self:onMarchDetail(tbl)
        end)
    end
end

function TroopInformationView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = TroopInformationCell:create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function TroopInformationView:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function TroopInformationView:cellSizeForTable(tab, idx)
    local data = self.m_listData[idx+1]
    if data.first then
        return 580, 140+44
    end
    return 580, 140
end

function TroopInformationView:onMarchDetail(tbl)
    -- 部队详情
    self.m_marchDetailInfo:setMarchData(tbl)
    self:updateView()
end

function TroopInformationView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.m_tileBg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function TroopInformationView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call('closeSelf')
end

function TroopInformationView:onEnter()
    -- body
    self:sendRequest()
end

function TroopInformationView:onExit()
    -- body
end


function TroopInformationCell:create()
    local view = TroopInformationCell.new()
    CCBLoadFile('TroopInformationCell', view)
    view:initCell()
    return view
end

function TroopInformationCell:initCell()
    
end

function TroopInformationCell:refreshCell(info, index)
    local first = info.first
    self.m_nodeTitle:setVisible(first)
    if first then
        self.m_nodeCaptain:setVisible(info.leader == '1')
        self.m_lblName:setString(info.name or '')
        self.m_lblNumber:setString(getLang('108638')..':'..CC_CMDITOA(info.totalTroops))
    end
    local data = info.data
    for i = 1, 2 do
        self['m_nodeItem'..i]:removeAllChildren()
        if data[i] then
            local dict = luaToDict(data[i])
	    	local cell = ResourceTroopInfo:call("create", dict)
            self['m_nodeItem'..i]:addChild(cell)
        end
    end
end

return TroopInformationView