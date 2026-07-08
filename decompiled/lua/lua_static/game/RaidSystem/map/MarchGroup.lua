


local MarchGroup = class("MarchGroup")

function MarchGroup:ctor()
    self.marchData = {}
    self.marchs = {}
    self.armyMarchs = {}
    self.armyMarchsStartPos = {}
    self.marchPosData = {}
end

function MarchGroup:setPointFunc(func)
    self.pointFunc = func
end


function MarchGroup:setTagOccupyNumFunc(func)
    self.tagOccupyNumFunc = func
end

function MarchGroup:setKeyFunc(func)
    self.getKey = func
end

function MarchGroup:setNode(node)
    self.node = node
end

function MarchGroup:setArmyNode(node)
    self.armyNode = node
end

function MarchGroup:setImage(img)
    self.img = img
end

function MarchGroup:setSize(w,h )
    self.w = w 
    self.h = h
end

function MarchGroup:setColor(color)
    self.color = color
end

function MarchGroup:setStatusRemove(use)
    self.useStatusRemove = use
end

function MarchGroup:getMarchWithTag(tag)
    return self.marchs[tag]
end

function MarchGroup:updateMarch(data,endPos)
    local mData =  self.marchData[self.getKey(data)]
    mData.targetPointX = endPos.x
    mData.marchData = endPos.y
end   

function MarchGroup:addMarch(data)
    if data.marchTime ~= nil then 
        data.endTimeStamp = self:msTos(data.marchTime) + getTimeStamp() --计算出当前队列的结束时间戳
    end
    self.marchData[self.getKey(data)] = data
    
    if   self.tagOccupyNumFunc then  --这里主要解决四格也怪行军线问题
         
       
        if data.startPointY and data.startPointX then
            data.startONum =  self.tagOccupyNumFunc(data.startPointX,data.startPointY)
        else 
            data.startONum =  self.tagOccupyNumFunc(data.x,data.y)
        end 

        if data.targetPointX and data.startPointX then
            data.targetONum =  self.tagOccupyNumFunc(data.targetPointX,data.targetPointY)
        end 
    end 
   
    if self.useStatusRemove then 
        local info_uid = PlayerInfoController:getUid()
        if data.uid == info_uid then 
            self.attackCdEndTime = self:msTos(data.startTime) + self:msTos(data.marchTime)
        end
    end
end

function MarchGroup:rmMarch(data)
    local key = self.getKey(data)
    local n = self:getMarchWithTag(key)
    if n ~=nil then 
        n:removeFromParent() 
    end
    local army = self.armyMarchs[key]
    if army ~= nil then 
        tolua.cast(army, "cc.Node")
        army:stopAllActions()
        army:removeFromParent() 
    end
    self.marchs[key] = nil
    self.armyMarchs[key] = nil
    self.marchData[key] = nil
    --self.marchPosData[key] = nil 
    if self.useStatusRemove then 
        local info_uid = PlayerInfoController:getUid()
        if data.uid == info_uid then 
            self.attackCdEndTime = nil
        end
    end
end

function MarchGroup:rmMarchData(data)
    self:rmMarch(self.getKey(data))
end

function MarchGroup:rmMarchWithUid(uid)
    for _, v in pairs(self.marchData) do
        if v.uid == uid then 
            self:rmMarchData( v )
            return
        end
    end
end

--刷新所有队列
-- // 空闲0 （回到家）
--     free,
--     // 出征1 （出发还没打）
--     march,
--     // 攻打2 （到了开打）
--     fight,
--     // 回家3 （回家 还没到）
--     go_home,
function MarchGroup:refresh()
    self:checkAndRemove()
    for baseKey, v in pairs(self.marchData) do
        -- --------dump(  v )
        local key = self.getKey(v)
        local marchLine = self:getMarchWithTag(key)
        if v.startPointX == nil then 
            v.startPointX = v.x
            v.startPointY = v.y
        end

        local src = self.pointFunc(v.startPointX, v.startPointY,v.startONum)
        local dst = self.pointFunc(v.targetPointX, v.targetPointY,v.targetONum)

        if marchLine == nil then 
            marchLine = CCLineBatchedSprite:call("createForLua", self.img, src, dst, self.w, self.h, true)
            if self.color then 
                if v.uid == PlayerInfoController:getUid() then 
                    marchLine:setColor(cc.c3b(0, 255, 0))
                else 
                    marchLine:setColor(self.color)
                end 
               
             end
            self.node:addChild(marchLine)
            self.marchs[key] = marchLine
            self.armyMarchs[key] = self:addMarchArmy(key, src, dst, v)
        else
            marchLine:call("updateStartAndEnd", src, dst)
            self:changeDirMarchArmy( key, src, dst, v)
        end
    end
    self:schedule()

    --下面这段代码修改起因发生于2022年12月8日，这里有一个略显无奈并带有一丝丝伤感的故事。起初我们仅仅是要体验一下副本的游戏效果。
    --可是由于策划的疏忽，导致大家无法成功击败boss。无奈我们结束了快乐而短暂的体验环节，当我们在体验之后，时任服务器开发的李辉同志
    --查询了当次战斗的日志记录。机缘巧合下发现一场仅20分钟的战斗下来，竟产生了660次/每分钟的数据请求。在多次讨论和权衡下，我们不得不对
    --队列的消息进行舍弃。这是一个令人有些难过的决定，因为“辉辉丫注释代码就可以了！！而我则需要添加大量逻辑”。
    local curTimeStamp = getTimeStamp()
    --遍历所有的 marchData ,查一下 endTimeStamp 是否 <= 当前时间戳，如果到时间了，根据其 status 来判断是否修改其状态
    local tempDatas = {}
    for _, v in pairs(self.marchData) do
        if v.endTimeStamp~=nil and tonumber(v.endTimeStamp) <= tonumber(curTimeStamp) then 
            if v.status == "3" then --回家途中，发现到家了，设置为free，接下来就该删除了
                v.status = "0"
            elseif v.status == "2" or v.status== "1" then --去攻打的路上，或者攻打中，改回家了
                v.status = "3"
                --修改状态的同时，别忘了将xy互相交换
                local tempx = v.startPointX
                local tempy = v.startPointY
                local Onum = v.startONum
                v.startPointX = v.targetPointX
                v.startPointY = v.targetPointY
                v.startONum = v.targetONum
                v.targetPointX = tempx
                v.targetPointY = tempy
                v.targetONum = Onum
                v.startTime = tonumber(curTimeStamp)*1000 --这个值只有uid为玩家自己的时候才有意义，用来计算行军cd
            end
            table.insert(tempDatas, v)
        end
    end
    for _, v in pairs( tempDatas ) do
        self:addMarch( v )
    end
end

function MarchGroup:changeDirMarchArmy(key, src, dst, data)
    if data.startTime == nil or data.marchTime == nil then return end
    if self.armyMarchs[key] == nil or self.armyMarchsStartPos[key] == nil then return end
    if self.armyMarchsStartPos[key].x == src.x and self.armyMarchsStartPos[key].y == src.y then return end
    self.armyMarchsStartPos[key] = src
    local spine = self.armyMarchs[key]
    if spine ~= nil then 
        tolua.cast(spine, "cc.Node")
        spine:stopAllActions()
        spine:removeFromParent()
    end
    self.armyMarchs[key] = self:addMarchArmy(key, src, dst, data)
end

function MarchGroup:addMarchArmy(key, startPos, endPos, data)
    if data.startTime == nil or data.marchTime == nil then return end
    self.armyMarchsStartPos[key] = startPos
    local go_direction, go_flipX = utils.getSoldierDirectionByPos(startPos, endPos)
    local armyList = FictitiousMarchArmy:call("create",false,false,go_direction.."_", go_flipX)         
    tolua.cast(armyList, "cc.Node")
    armyList:setScale(0.75)
    armyList:setPosition(startPos)
    self.armyNode:addChild(armyList)
    local move_to = cc.MoveTo:create(tonumber(data.marchTime)/1000,endPos)
    armyList:runAction(cc.Sequence:create(move_to))
    return armyList
end

function MarchGroup:checkAndRemove()
    if self.useStatusRemove then
        local needremovekey = {}
        local info_uid = PlayerInfoController:getUid()
        for key, v in pairs(self.marchData) do
            -- --------dump(v)
            if v.status == "0" then -- 空闲0 （回到家)
                self:rmMarch(v)
                table.insert(needremovekey, key)
                if v.uid == info_uid then 
                    self.attackCdEndTime = nil
                end
            end
        end
        for _, v in pairs(needremovekey) do
            self.marchData[v] = nil
          --  self.marchPosData[v] = nil 
        end
    end
end

function MarchGroup:msTos(t)
    return tonumber(t)/1000
end


function MarchGroup:schedule()
    if self.entry ~= nil then return end
    local function updatef(dt) self:update(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatef, 0.1, false)
end

function MarchGroup:unSchedule()
    if self.entry == nil then return end
    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(tonumber(self.entry))
    self.entry = nil
end

function MarchGroup:update(dt)
    self:refresh()
end

return MarchGroup