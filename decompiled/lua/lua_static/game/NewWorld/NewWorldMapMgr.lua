-- @Author:fenghaibin 
-- @Date: 2022-03-10
-- @Description: 新世界地图 信息管理类

local NewWorldMapMgr = class("NewWorldMapMgr")
local _NewWorldMapMgr = _NewWorldMapMgr or nil

local red = 1
local yellow = 2
local cyan = 3
local blue = 4
local purple = 5
local orange = 6

--保护色
local protect = 7
local myColorGreen = 8
local grey = 9

local tile_count_x = 1201
local function getIndexByPoint(x, y)
    return x + y * tile_count_x + 1
end

function NewWorldMapMgr.getInstance()
    if not _NewWorldMapMgr then 
        _NewWorldMapMgr = NewWorldMapMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_NewWorldMapMgr)
    end
    return _NewWorldMapMgr
end

function NewWorldMapMgr:ctor()
    self.groupId = "0"
    self.serverMapData = {}
    self.idx2Server = {}
    self.serverData = {}
    self.m_onDataBackKey = "on_newworld_server_data_back"
end

function NewWorldMapMgr:purge()
    self.serverMapData = {}
    self.idx2Server = {}
end

-- 服务器下发的state含义
-- public enum ClashServerState {
--     LEADER,     //统领
--     SUBJECTION, //隶属
--     REBEL,      //反叛
--     BRIDGE,     //桥梁(被合服王国)
--     IDLE,       //空闲(本次赛事不参与)
-- }
function NewWorldMapMgr:reqData( )
    utils.requestServer("get.clash.server.list", nil, nil, function ( tbl )

        self.serverData = {}
        self.groupId =  tbl.groupId or "0"
        for  _,v in ipairs(tbl.clashServerList or {}) do  --这里要先分组

            if  not self.serverData[v.groupId] then 

                self.serverData[v.groupId] = {}
            end 

            self.serverData[v.groupId][#self.serverData[v.groupId] + 1] = v
        end 
          
        self.block = {}
        self.blockAABB = {}
        for k, v in pairs(self.serverData) do 
            self:parseServerMap(k,v)
        end 
        
		gNotifierCenter:trigger(self.m_onDataBackKey)
    end)
end

function NewWorldMapMgr:parseServerMap(groupId,serverData)
    local maxX = 0
    local maxY = 0

    self.block[groupId] = {}
    self.blockAABB[groupId] = {}

    for _, serverInfo in ipairs(serverData) do
        local absX = math.abs(atoi(serverInfo.x))
        local absY = math.abs(atoi(serverInfo.y))
        if absX > maxX then maxX = absX end
        if absY > maxY then maxY = absY end
    end

    local crossFightSrcServerId = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    local srcServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
    if crossFightSrcServerId > 0 then srcServerId = crossFightSrcServerId end
    self.master = srcServerId

    for _, serverInfo in ipairs(serverData) do
        serverInfo.showX = atoi(serverInfo.x) + maxX
        serverInfo.showY = atoi(serverInfo.y) + maxY
        serverInfo.serverId = atoi(serverInfo.serverId)

        local index = getIndexByPoint(serverInfo.showX, serverInfo.showY)

        if not  self.idx2Server[groupId]  then 
            self.idx2Server[groupId] = {}
        end 
        self.idx2Server[groupId][index] = serverInfo
         
        if  not self.serverMapData[groupId] then 
            self.serverMapData[groupId] = {}
        end 
        self.serverMapData[groupId][serverInfo.serverId] = serverInfo

        local belong = atoi(serverInfo.belong)
        if not self.block[groupId][belong] then
            self.block[groupId][belong] = {}
            self.blockAABB[groupId][belong] = 
            {
                minY = tile_count_x,
                minX = tile_count_x,
                maxX = 0,
                maxY = 0,
            }
        end

        table.insert(self.block[groupId][belong], serverInfo.serverId)

        if serverInfo.serverId == srcServerId then self.master = belong end

        if self.blockAABB[groupId][belong].minX > serverInfo.showX then
            self.blockAABB[groupId][belong].minX = serverInfo.showX
        end

        if self.blockAABB[groupId][belong].minY > serverInfo.showY then
            self.blockAABB[groupId][belong].minY = serverInfo.showY
        end

        if self.blockAABB[groupId][belong].maxX < serverInfo.showX then
            self.blockAABB[groupId][belong].maxX = serverInfo.showX
        end

        if self.blockAABB[groupId][belong].maxY < serverInfo.showY then
            self.blockAABB[groupId][belong].maxY = serverInfo.showY
        end
    end 
end

function NewWorldMapMgr:getGrey(sererId,baseColor)

end 
function NewWorldMapMgr:assignColor(groupId)
    --区域颜色
    self.blockColor = {}
    --独立国
    self.independents = {}
    --可能相交的区域
    self.blockMayClose = {}

    for master, slaves in pairs(self.block[groupId]) do
        if master ~= self.master and #slaves == 1 then
            self.block[groupId][master] = nil
            table.insert(self.independents, slaves[1])
        end
        self.blockColor[master] = blue
    end

    --自己默认是红色

    self.blockColor[self.master] = myColorGreen
    
    local srcServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
    
    if  self.master == srcServerId then  --本服是独立服
         
        local serverInfo = self.serverMapData[groupId][srcServerId]

        if serverInfo then  
            if serverInfo.state == '3' or serverInfo.state == '4' then 
                self.blockColor[self.master] = protect
            end 
        end
       

    end 
 
    --区域检测 是否可能相交|相邻 因为用的矩形检测 所以是可能 
    --判断远离取反即可 
    --加减0.5是为了从点到面
    local function mayClose(a, b)
        return not (a.minX - 0.5 > b.maxX + 0.5 or a.maxX + 0.5 < b.minX - 0.5
            or a.minY - 0.5 > b.maxY + 0.5 or a.maxY + 0.5 < b.minY - 0.5)
    end


    for master1, slaves in pairs(self.block[groupId] ) do
        for master2, slaves in pairs(self.block[groupId] ) do 
            if master1 ~= master2 and mayClose(self.blockAABB[groupId][master1], self.blockAABB[groupId][master2]) then
                if not self.blockMayClose[master1] then
                    self.blockMayClose[master1] = {}
                end

                table.insert(self.blockMayClose[master1], master2)
            end
        end
    end

    --上下左右颜色块不能一样
    local function getUnconflictColor(closes, origin)
        local colorSet = {red, yellow, cyan, blue, purple, orange}
        for _, master in ipairs(closes) do
            local color = self.blockColor[master]
            colorSet[color] = nil
        end

        if colorSet[origin] then
            return colorSet[origin]
        else
            for _, color in pairs(colorSet) do
                return color
            end

            return protect
        end
    end

    -- dump(self.blockMayClose, "self.blockMayClose")
    for master, closes in pairs(self.blockMayClose) do
        if master ~= self.master and #closes > 0 then
            local origin = self.blockColor[master]
            self.blockColor[master] = getUnconflictColor(closes, origin)
        end
    end

    --给统治国&奴隶国上色
    for master, slaves in pairs(self.block[groupId]) do
        for _, slave in ipairs(slaves) do
            local serverInfo = self.serverMapData[groupId][slave]
            if serverInfo then  
                if serverInfo.state == '3' or serverInfo.state == '4' then 
                    serverInfo.color = protect
                else 
                    serverInfo.color = self.blockColor[master]
                end 
            end
           
        end
    end

    --上下左右颜色块不能一样
    local function getColorByClose(closeColors, origin)
        local colorSet = {red, yellow, cyan, blue, purple, orange}
        for _, color in ipairs(closeColors) do
            colorSet[color] = nil
        end

        if colorSet[origin] then
            return colorSet[origin]
        else
            for _, color in pairs(colorSet) do
                return color
            end

            return protect
        end
    end

    --颜色递增 提升颜色多样性
    local origin = red
    --给独立国上色
    for _, serverId in ipairs(self.independents) do
        local serverInfo = self.serverMapData[groupId][serverId]
        if serverInfo.state == '3' or serverInfo.state == '4' then
            serverInfo.color = protect
        else
            local upIdx = getIndexByPoint(serverInfo.showX, serverInfo.showY + 1)
            local rightIdx = getIndexByPoint(serverInfo.showX + 1, serverInfo.showY)
            local leftIdx = getIndexByPoint(serverInfo.showX - 1, serverInfo.showY)
            local bottomIdx = getIndexByPoint(serverInfo.showX, serverInfo.showY - 1)
    
            local closeColors = {}
            if self.idx2Server[groupId][upIdx] then table.insert(closeColors, self.idx2Server[groupId][upIdx].color) end
            if self.idx2Server[groupId][rightIdx] then table.insert(closeColors, self.idx2Server[groupId][rightIdx].color) end
            if self.idx2Server[groupId][leftIdx] then table.insert(closeColors, self.idx2Server[groupId][leftIdx].color) end
            if self.idx2Server[groupId][bottomIdx] then table.insert(closeColors, self.idx2Server[groupId][bottomIdx].color) end
    
            origin = origin < purple and origin + 1 or red
    
            serverInfo.color = getColorByClose(closeColors, origin)
        end
    end
end

function NewWorldMapMgr:getColorC4b(color)
    --60%透明度
    if color == red then
        return cc.c4b(204, 87, 87, 153)
    elseif color == yellow then
        return cc.c4b(255, 255, 0, 153)
    elseif color == cyan then
        return cc.c4b(87, 172, 204, 153)
    elseif color == blue then
        return cc.c4b(87, 98, 204, 153)
    elseif color == purple then
        return cc.c4b(252, 64, 236, 153)
    elseif color == orange then
        return cc.c4b(208, 125, 68, 153)
    elseif color == myColorGreen then
        return cc.c4b(150, 204, 87, 153)
    elseif color == grey then
        return cc.c4b(150, 128, 128, 128)
    elseif color == protect then
        return cc.c4b(150, 128, 128, 128)
    else
        return cc.c4b(136, 136, 136, 153)
    end
end

function NewWorldMapMgr:showNewWorld(view_type)
    local view = Drequire("game.NewWorld.NewWorldView"):create(view_type)
	PopupViewController:addPopupInView(view)
end

function NewWorldMapMgr:getServerData(groupId)
    return self.serverMapData[groupId]
end


function NewWorldMapMgr:getServerList()
    return self.serverMapData
end

function NewWorldMapMgr:checkOpen()
    if self:isFunOpen() and self:isResReady() then
        return true
    end

    return false
end


function NewWorldMapMgr:doAfterInit()
    
    if not self:isFunOpen() then
        return
    end
	self:reqData()
end


function NewWorldMapMgr:isFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('clash_kingdom_world_map')
end

function NewWorldMapMgr:isResReady()
    return DynamicResourceController2:call("checkDynamicResource", "NewWorld_face")
end

return NewWorldMapMgr