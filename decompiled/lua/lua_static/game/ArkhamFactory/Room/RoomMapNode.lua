--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        房间 地图 节点                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local RoomMapNode = class("RoomMapNode", cc.Node)

--[[********************************************************************************************
 * createView -- 设置房间地图 视图                                                                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       enterRoomId : 进入的房间id，该id将作为第一个房间进行计算                                    *
 *       netData     : 房间的网络数据                                                            *
 *                                                                                             *
 *=============================================================================================]]
function RoomMapNode:createView(enterRoomId, roomArr)
    self.rooms     = {}
    self.links     = {}
    self.roomArr   = roomArr
    self.posTop    = 0
    self.posBottom = 0
    self.posLeft   = 0
    self.posRight  = 0

    local curPosX  = 0
    local curPosY  = 0

    self.roomNode     = cc.Node:create()
    self.roomLinkNode = cc.Node:create()
    self.roomIconNode = cc.Node:create()
    self.roomLockNode = cc.Node:create()
    self.roomTestNode = cc.Node:create()
    self:addChild( self.roomNode     )
    self:addChild( self.roomLinkNode )
    self:addChild( self.roomIconNode )
    self:addChild( self.roomLockNode )
    self:addChild( self.roomTestNode )

    self.recordPrepareUnlockList = {}
    self.allRecordPrepareUnlockList = {}
    
    self:createRoom(enterRoomId, curPosX, curPosY, self:getRoomIsLockById(enterRoomId), true, self:getRoomCanUpdate(enterRoomId))

    self:unLockPrepareUnlockList()

    gNotifierCenter:listen(Events.OnFacilityUpdateStatusChange, self.OnFacilityUpdateStatusChange, self)
    gNotifierCenter:listen(Events.OnRoomLevelMax, self.OnRoomLevelMax, self)
end

function RoomMapNode:OnFacilityUpdateStatusChange(roomId, canUpdate)
    if self.rooms == nil then return end
    for _, v in pairs(self.roomArr) do
        if v.roomId == roomId then 
            if canUpdate then 
                v.canUpdate = "1"
            else
                v.canUpdate = "0"
            end
        end
    end
end

function RoomMapNode:OnRoomLevelMax(roomId, level)
    if self.rooms == nil then return end
    for _, v in pairs(self.roomArr) do
        if v.roomId == roomId then 
            v.level = tostring(level)
        end
    end
end

function RoomMapNode:onCleanup()
    gNotifierCenter:ignore(Events.OnFacilityUpdateStatusChange, self.OnFacilityUpdateStatusChange, self)
    gNotifierCenter:ignore(Events.OnRoomLevelMax, self.OnRoomLevelMax, self)
end

function RoomMapNode:getLevelById(id)
    if not self.roomArr then
        return 0
    end
    for _, v in pairs(self.roomArr) do
        if v.roomId == id then 
            return atoi(v.level)
        end
    end
    return 0
end

--[[********************************************************************************************
 * getRoomIsLockById -- 根据房间id ，获取房间是否已锁                                              *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       roomId : 房间id                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function RoomMapNode:getRoomIsLockById(roomId)
    --根据 self.netData 中数据得到真实值
    for _, v in pairs(self.roomArr) do
        if v.roomId == roomId and v.unlocked == "1" then 
            return false
        end
    end
    return true
end

function RoomMapNode:getRoomCanUpdate(roomId)
    for _, v in pairs(self.roomArr) do
        if v.roomId == roomId and v.canUpdate == "1" then 
            return true
        end
    end
    return false
end

--[[********************************************************************************************
 * getMapWidth -- 获取整个房间地图的宽度                                                           *
 *                                                                                             *
 *=============================================================================================]]
function RoomMapNode:getMapWidth()
    return self.posRight - self.posLeft + ArkhamFactoryController:getRoomWidth()
end

--[[********************************************************************************************
 * getMapHeight -- 获取整个房间地图的高度                                                          *
 *                                                                                             *
 *=============================================================================================]]
function RoomMapNode:getMapHeight()
    return self.posTop - self.posBottom + ArkhamFactoryController:getRoomHeight()
end

--[[********************************************************************************************
 * createRoom -- 根据房间id ，创建对应的房间视图 节点 roomNode                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       roomId : 房间id                                                                        *
 *       posX : 房间x坐标                                                                        *
 *       posY : 房间y坐标                                                                        *
 *       lock : 房间是否上锁, 上锁为当前房间自身状态                                                 *
 *       show : 房间是否显示，如果房间解锁，必定显示。如果房间上锁，且相邻的房间解锁，则显示。其他情况下不显示 *
 *                                                                                             *
 *=============================================================================================]]
function RoomMapNode:createRoom(roomId, posX, posY, lock, show, canUpdate)
    --dump(roomId.. "_"..posX .. "_" .. posY, "进入的房间")
    --dump(lock , "房间是否上锁" )
    --dump(show , "房间是否显示" )
    local config = ArkhamFactoryController:findRoomConfigById(roomId)
    if config == nil then return end
    --绘图
    local room = Drequire("game.ArkhamFactory.Room.RoomNode").new()
    room:setPositionX(posX)
    room:setPositionY(posY)
    room:initView(config, lock, show, self.roomIconNode, self.roomLockNode, self.roomTestNode, self)
    room:setUpdateFlag(canUpdate)
    self.roomNode:addChild(room)
    self.rooms[config.id] = room

    --处理布局尺寸
    if posX < self.posLeft then 
        self.posLeft = posX
    end
    if posX > self.posRight then 
        self.posRight = posX
    end
    if posY < self.posBottom then 
        self.posBottom = posY
    end
    if posY > self.posTop then 
        self.posTop = posY
    end

    --处理连接关系
    local linkConfig = ArkhamFactoryController:findRoomLinkConfigById(config.id)
    if linkConfig == nil then 
        return
    end

    -- todo 我觉的下面的代码可以简化一下，但现在能用
    if linkConfig.up ~= nil then 
        local linkKey = roomId.."_"..linkConfig.up
        if self.links[linkKey] == nil then 
            local link = Drequire("game.ArkhamFactory.Room.RoomLinkNode").new()
            local y = posY + ArkhamFactoryController:getRoomVerticalSpacing()/2 + ArkhamFactoryController:getRoomHeight()/2
            link:initView(posX , y, not lock, 1, ArkhamFactoryController:getRoomVerticalSpacing())
            self.roomLinkNode:addChild(link)
            self.links[linkKey] = link
            self.links[linkConfig.up.."_"..roomId] = link
        end
        if not self.links[linkKey]:isVisible() then
            self.links[linkKey]:setShow(not lock)
        end
        
        if self.rooms[linkConfig.up] == nil then 
            local nextRoomX = posX
            local nextRoomY = posY + ArkhamFactoryController:getRoomVerticalSpacing() + ArkhamFactoryController:getRoomHeight()
            self:createRoom(linkConfig.up, nextRoomX, nextRoomY, self:getRoomIsLockById(linkConfig.up), not lock, self:getRoomCanUpdate(linkConfig.up))
        end

        if not self.rooms[linkConfig.up]:isVisible() then
            self.rooms[linkConfig.up]:setShow(not lock)
        end

        self:recordNeedNotUnLockNode( lock, self.rooms[linkConfig.up] )
    end

    if linkConfig.down ~= nil then 
        local linkKey = roomId.."_"..linkConfig.down
        if self.links[linkKey] == nil then 
            local link = Drequire("game.ArkhamFactory.Room.RoomLinkNode").new()
            local y = posY - ArkhamFactoryController:getRoomVerticalSpacing()/2 - ArkhamFactoryController:getRoomHeight()/2
            link:initView(posX , y, not lock, 1, ArkhamFactoryController:getRoomVerticalSpacing())
            self.roomLinkNode:addChild(link)
            self.links[linkKey] = link
            self.links[linkConfig.down.."_"..roomId] = link
        end
        if not self.links[linkKey]:isVisible() then
            self.links[linkKey]:setShow(not lock)
        end

        if self.rooms[linkConfig.down] == nil then 
            local nextRoomX = posX
            local nextRoomY = posY - ArkhamFactoryController:getRoomVerticalSpacing() - ArkhamFactoryController:getRoomHeight()
            self:createRoom(linkConfig.down, nextRoomX, nextRoomY, self:getRoomIsLockById(linkConfig.down), not lock, self:getRoomCanUpdate(linkConfig.down))
        end

        if not self.rooms[linkConfig.down]:isVisible() then
            self.rooms[linkConfig.down]:setShow(not lock)
        end

        self:recordNeedNotUnLockNode( lock, self.rooms[linkConfig.down] )
    end

    if linkConfig.left ~= nil then 
        local linkKey = roomId.."_"..linkConfig.left
        if self.links[linkKey] == nil then 
            local link = Drequire("game.ArkhamFactory.Room.RoomLinkNode").new()
            local x = posX - ArkhamFactoryController:getRoomHorizontalSpacing()/2 - ArkhamFactoryController:getRoomWidth()/2
            link:initView(x , posY, not lock, 2, ArkhamFactoryController:getRoomHorizontalSpacing())
            self.roomLinkNode:addChild(link)
            self.links[linkKey] = link
            self.links[linkConfig.left.."_"..roomId] = link
        end
        if not self.links[linkKey]:isVisible() then
            self.links[linkKey]:setShow(not lock)
        end

        if self.rooms[linkConfig.left] == nil then 
            local nextRoomX = posX - ArkhamFactoryController:getRoomHorizontalSpacing() - ArkhamFactoryController:getRoomWidth()
            local nextRoomY = posY 
            self:createRoom(linkConfig.left, nextRoomX, nextRoomY, self:getRoomIsLockById(linkConfig.left), not lock, self:getRoomCanUpdate(linkConfig.left))
        end

        if not self.rooms[linkConfig.left]:isVisible() then
            self.rooms[linkConfig.left]:setShow(not lock)
        end

        self:recordNeedNotUnLockNode( lock, self.rooms[linkConfig.left] )
    end

    if linkConfig.right ~= nil then 
        local linkKey = roomId.."_"..linkConfig.right
        if self.links[linkKey] == nil then 
            local link = Drequire("game.ArkhamFactory.Room.RoomLinkNode").new()
            local x = posX + ArkhamFactoryController:getRoomHorizontalSpacing()/2 + ArkhamFactoryController:getRoomWidth()/2
            link:initView(x , posY, not lock, 2, ArkhamFactoryController:getRoomHorizontalSpacing())
            self.roomLinkNode:addChild(link)
            self.links[linkKey] = link
            self.links[linkConfig.right.."_"..roomId] = link
        end
        if not self.links[linkKey]:isVisible() then
            self.links[linkKey]:setShow(not lock)
        end

        if self.rooms[linkConfig.right] == nil then 
            local nextRoomX = posX + ArkhamFactoryController:getRoomHorizontalSpacing() + ArkhamFactoryController:getRoomWidth()
            local nextRoomY = posY
            self:createRoom(linkConfig.right, nextRoomX, nextRoomY, self:getRoomIsLockById(linkConfig.right), not lock, self:getRoomCanUpdate(linkConfig.right))
        end

        if not self.rooms[linkConfig.right]:isVisible() then
            self.rooms[linkConfig.right]:setShow(not lock)
        end

        self:recordNeedNotUnLockNode( lock, self.rooms[linkConfig.right] )
    end
end

--[[********************************************************************************************
 * reDraw -- 更具当前数据状态重绘视图                                                              *
 *                                                                                             *
 *=============================================================================================]]
function RoomMapNode:reDraw()
    for k, v in pairs(self.rooms) do
        v:reDraw()
        v:setUpdateFlag( self:getRoomCanUpdate(k) )
    end
    for _, v in pairs(self.links) do
        v:reDraw()
    end
end

--[[********************************************************************************************
 * onRoomUnLock -- 当房间解锁消息 OnRoomUnLock 发送时，触发此函数                                   *
 *                                                                                             *
 *=============================================================================================]]
 function RoomMapNode:onRoomUnLock(roomId)
    self.recordPrepareUnlockList = {}
    --先将目标房间视图解锁
    self.rooms[roomId]:setShow(true)
    self.rooms[roomId]:unLock()

    --处理目标房间关联的房间显示状态
    local linkConfig = ArkhamFactoryController:findRoomLinkConfigById(roomId)
    if linkConfig == nil then 
        return
    end

    --当前状态下，应该整个地图都被创建完成了，只要找到对应数据，以此修改显示规则即可
    if linkConfig.up ~= nil then 
        local linkKey = roomId.."_"..linkConfig.up
        if self.links[linkKey] ~= nil then 
            self.links[linkKey]:setShow(true)
        end
        
        if self.rooms[linkConfig.up] ~= nil then 
            self.rooms[linkConfig.up]:setShow(true)
        end

        self:recordNeedNotUnLockNode( false, self.rooms[linkConfig.up] )
    end

    if linkConfig.down ~= nil then 
        local linkKey = roomId.."_"..linkConfig.down
        if self.links[linkKey] ~= nil then 
            self.links[linkKey]:setShow(true)
        end
        
        if self.rooms[linkConfig.down] ~= nil then 
            self.rooms[linkConfig.down]:setShow(true)
        end

        self:recordNeedNotUnLockNode( false, self.rooms[linkConfig.down] )
    end

    if linkConfig.left ~= nil then 
        local linkKey = roomId.."_"..linkConfig.left
        if self.links[linkKey] ~= nil then 
            self.links[linkKey]:setShow(true)
        end
        
        if self.rooms[linkConfig.left] ~= nil then 
            self.rooms[linkConfig.left]:setShow(true)
        end
        
        self:recordNeedNotUnLockNode( false, self.rooms[linkConfig.left] )
    end

    if linkConfig.right ~= nil then 
        local linkKey = roomId.."_"..linkConfig.right
        if self.links[linkKey] ~= nil then 
            self.links[linkKey]:setShow(true)
        end
        
        if self.rooms[linkConfig.right] ~= nil then 
            self.rooms[linkConfig.right]:setShow(true)
        end
        
        self:recordNeedNotUnLockNode( false, self.rooms[linkConfig.right] )
    end
    
    self:unLockPrepareUnlockList()
end

--[[********************************************************************************************
 * recordNeedNotUnLockNode -- 记录当前房间的周边房间是否 是默认解锁类型                               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       parentNodeLock : 当前房间父节点是否上锁                                                   *
 *       childRoomNode  : 相邻房间的 roomNode 结构数据                                            *
 *                                                                                             *
 *=============================================================================================]]
function RoomMapNode:recordNeedNotUnLockNode(parentNodeLock, childRoomNode)
    if self.recordPrepareUnlockList ~= nil 
        and not parentNodeLock 
        and not childRoomNode.locker:needLock() 
        and self:getRoomIsLockById(childRoomNode.config.id) then 
        --dump(childRoomNode.config.id, "添加了需要解锁的数据")
        if self.allRecordPrepareUnlockList[childRoomNode.config.id] == nil then 
            self.allRecordPrepareUnlockList[childRoomNode.config.id] = true
            table.insert(self.recordPrepareUnlockList, childRoomNode.config.id)
        end
    end
end

--[[********************************************************************************************
 * unLockPrepareUnlockList -- 解锁当前记录中的所有无需解锁房间                                      *
 *                            此操作会循环发送网络请求                                             *
 *                                                                                             *
 *                            当玩家进入到一个roomMap时，创建room的过程中                           *
 *                            检查并记录是否有 解锁类型为无须解锁 同时相邻房间已经解锁的情况             *
 *                                                                                             *
 *                            当玩家操作某一个房间解锁后，检查相邻的房间是否为 无须解锁类型              *
 *                                                                                             *
 *                            以上2中操作的时候，都会记录下来，然后统一发送解锁请求                     *
 *                                                                                             *
 *  ！！！需求修改，无须解锁类型 不自动解锁，通过玩家手动解锁                                            *
 *                                                                                             *
 *=============================================================================================]]
function RoomMapNode:unLockPrepareUnlockList()
    -- if self.recordPrepareUnlockList == nil then return end
    -- for _, v in pairs(self.recordPrepareUnlockList) do
    --     ArkhamFactoryController:reqRoomUnLock(v)
    -- end
    self.recordPrepareUnlockList = nil
end

return RoomMapNode