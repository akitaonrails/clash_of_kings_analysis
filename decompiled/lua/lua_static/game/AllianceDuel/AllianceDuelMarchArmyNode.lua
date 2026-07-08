local AllianceDuelMarchArmyNode = class("AllianceDuelMarchArmyNode",cc.Node)

local MarchLineTag = 6868

function AllianceDuelMarchArmyNode:create(param)
    local view = AllianceDuelMarchArmyNode.new()
    if view:initView(param) then return view end
end

function AllianceDuelMarchArmyNode:onEnter()
    local function callback(params)
        local tbl = dictToLuaTable(params)

        -- self:showAttackAnima(tbl.speed)
        self:showAttackAnimaNew(tbl.speed)
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MsgAllianceDuelSpeedUp")
end

function AllianceDuelMarchArmyNode:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgAllianceDuelSpeedUp")
end

function AllianceDuelMarchArmyNode:resetParam( param )
	assert(param.startPos)
	assert(param.endPos)

	self.m_param = param
    self.m_startPos = param.startPos
    self.m_marchPosArr = param.marchPosArr

    -- dump(self.m_marchPosArr, "self.m_marchPosArrself.m_marchPosArr", 10)
    self.m_endPos = param.endPos
    self.m_marchTime = param.marchTime
    self.m_attTime = param.attTime
    self.m_defaultSpeed = param.speed or 1
    self.m_repeatWinTimes = param.repeatWinTimes 

	local t_angle = cc.pGetAngleNormalVector(param.startPos, self.m_endPos)
    self.m_angle = math.radian2angle(t_angle )
end

function AllianceDuelMarchArmyNode:initView(param)
    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
    self:registerScriptHandler(onNodeEvent)
    self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.soldireNode = cc.Node:create()
	self:addChild(self.soldireNode)
    self.m_createTime = WorldController:call("getInstance"):call("getTime")
    self:resetParam(param)
    self.soldireNode:setPosition(self.m_startPos)
    return true
end

-- 创建行军线
function AllianceDuelMarchArmyNode:createAllMarchLine()
    self:removeChildByTag(MarchLineTag)
    local startPos = self.m_startPos
    local endPos = self.m_endPos
    local marchTime = 2

    local lineNode = cc.Node:create()
    for i=1, #self.m_marchPosArr-1 do
        startPos = self.m_marchPosArr[i].pos
        endPos = self.m_marchPosArr[i+1].pos
        marchTime = tonumber(self.m_marchPosArr[i+1].time)/1000

        local src = startPos
        local dst = endPos
        local color = self.m_param.color or cc.c3b(83, 151, 33)
        local lineRes = self.m_param.lineRes or "foot64_ob.png"
        local lineWidth = self.m_param.lineWidth or 20
        local marchSpeed = ccpDistance(src, dst) / (marchTime or 2)

        local marchLine = CCLineBatchedSprite:call("createForLua", lineRes, src, dst, lineWidth, marchSpeed, true)
        lineNode:setTag(MarchLineTag)
        marchLine:setColor(color)
        lineNode:addChild(marchLine) 
    end
    self:addChild(lineNode)
end

-- 变长行军时间动画
function AllianceDuelMarchArmyNode:showAttackAnimaNew(speed_param)
    local speed = speed_param or self.m_defaultSpeed

	self.soldireNode:stopAllActions()
    self.soldireNode:removeAllChildren()

    self:createAllMarchLine()
    
    local function createSoldire()
        self.soldireNode:removeAllChildren()
        local dir = "N_"
        local rota = self.m_angle --0
        local flipX = false

        if self.m_startPos.y - self.m_endPos.y > 0 then
            dir = "S_"
        end

        local armyList = FictitiousMarchArmy:call("create",false,false,dir,flipX, 0.3, 0.5)   
        if self.adCtrl:useNewTroopsAni() then
            local typeTable = {"a010_0_", "a010_0_", "a010_0_", "a010_0_"}
            armyList:call("updateArmyType", typeTable)
        end            
        tolua.cast(armyList, "cc.Node")
        armyList:setScale(0.6)
        armyList:setTag(25)
        -- armyList:setRotation(rota)               
        self.soldireNode:addChild(armyList)

        if self.m_repeatWinTimes > 0 then
            local attenuation = math.min( 100, self.adCtrl:getAttackAttenuation() * self.m_repeatWinTimes)
            local str = "-" .. attenuation .. "%"
            local bmLabel = cc.LabelBMFont:create(str, "pve_fnt_title.fnt")
            bmLabel:setColor(cc.c3b(255,255,255))
            bmLabel:setPositionY(100)
            bmLabel:setScale(1)
            armyList:addChild(bmLabel)
        end
    end

    local delay_time_1 = (self.m_param.startDelay or 1) / self.m_defaultSpeed
    local delay1 = cc.DelayTime:create(delay_time_1)
    local func1 = cc.CallFunc:create(createSoldire)
    
    -- 加速事件
    if self.m_defaultSpeed ~= speed then
        self.soldireNode:stopAllActions()
        self.m_startIndex = self.m_startIndex + 1 -- 继续向前
        self.soldireNode:runAction(cc.Sequence:create(func1, cc.CallFunc:create(
            function()
                self:createNextMove()
            end
        )))  
        self.m_defaultSpeed = speed
    else
        if self.m_marchPosArr ~= nil then -- 
            self.m_startIndex = 2
            local seq1 = cc.Sequence:create(delay1,func1)
            self.soldireNode:runAction(cc.Sequence:create(seq1, cc.CallFunc:create(
                function()
                    self:createNextMove()
                end
            )))  
        end
    end
end

-- 变长行军时间行军
function AllianceDuelMarchArmyNode:createNextMove()
    self.soldireNode:stopAllActions()
    local seq = nil
    if self.m_startIndex > #self.m_marchPosArr then
        local function soldireAttack()
            --删除线
            self:removeChildByTag(MarchLineTag)
    
            local soldire = self.soldireNode:getChildByTag(25)                
            if soldire then
                -- tolua.cast(soldire, "cc.Node")            
                -- local rota = self.pos_dir == 0 and 75 or 0
                -- soldire:setRotation(rota)
                tolua.cast(soldire, "FictitiousMarchArmy")
                if self.m_attTime and self.m_attTime > 0 then
                    soldire:call("armyAttackAndDisappear", self.m_attTime)
                else
                    soldire:call("removeNodeAfterTime", 0)
                end
            end
        end

        local delay_time_2 = (self.m_param.endDelay or 2) / self.m_defaultSpeed
        local delay2 = cc.DelayTime:create(delay_time_2)
        local func2 = cc.CallFunc:create(soldireAttack)
        local func3 = cc.CallFunc:create(function() 
            if self.m_param.cb1 then
                self.m_param.cb1()
            end
        end)
        local func4 = cc.CallFunc:create(function() 
            if self.m_param.cb2 then
                self.m_param.cb2()
                self:removeFromParent()
            end
        end)

        seq = cc.Sequence:create(func2,func3,delay2,func4)
    else
        local endPos = self.m_endPos
        local marchTime = 1
        if self.m_startIndex <= # self.m_marchPosArr then
            local timeConfig = 2
            if self.m_startPos.y - self.m_endPos.y > 0 then -- 从下向上
                timeConfig = tonumber(self.m_marchPosArr[self.m_startIndex-1]["time"])
            else -- 从上到下
                timeConfig = tonumber(self.m_marchPosArr[self.m_startIndex]["time"])
            end
            marchTime = timeConfig/(1000*self.m_defaultSpeed)
            endPos = self.m_marchPosArr[self.m_startIndex].pos
        end
        local move_to = cc.MoveTo:create(marchTime, endPos)
        seq = cc.Sequence:create(move_to, cc.CallFunc:create(function() 
            if self.m_startIndex <= # self.m_marchPosArr then
                self.m_startIndex = self.m_startIndex + 1
                self:createNextMove()
            end
        end))
    end
    
    self.soldireNode:runAction(seq)  
end

-- 定长行军时间动画
function AllianceDuelMarchArmyNode:showAttackAnima(speed_param)
    local speed = speed_param or 1

	self.soldireNode:stopAllActions()
    self.soldireNode:removeAllChildren()
    
    local function createMarchLine(  )
        --删除线
        self:removeChildByTag(MarchLineTag)
    	local src = self.m_startPos
        local dst = self.m_endPos
        local color = self.m_param.color or cc.c3b(83, 151, 33)

    	local lineRes = self.m_param.lineRes or "foot64_ob.png"
        local lineWidth = self.m_param.lineWidth or 20
    	local marchSpeed = ccpDistance(src, dst) / (self.m_marchTime or 2)

    	local marchLine = CCLineBatchedSprite:call("createForLua", lineRes, src, dst, lineWidth, marchSpeed, true)
        marchLine:setTag(MarchLineTag)
        marchLine:setColor(color)
        self:addChild(marchLine)
    end

    local function createSoldire()
        self.soldireNode:removeAllChildren()
        local dir = "N_"
        local rota = self.m_angle --0
        local flipX = false

        if self.m_startPos.y - self.m_endPos.y > 0 then
            dir = "S_"
        end

        local armyList = FictitiousMarchArmy:call("create",false,false,dir,flipX, 0.3, 0.5)  
        if self.adCtrl:useNewTroopsAni() then
            local typeTable = {"a010_0_", "a010_0_", "a010_0_", "a010_0_"}
            armyList:call("updateArmyType", typeTable)
        end             
        tolua.cast(armyList, "cc.Node")
        armyList:setScale(0.6)
        armyList:setTag(25)
        -- armyList:setRotation(rota)               
        self.soldireNode:addChild(armyList)
    end
    
    local function soldireAttack()
        --删除线
        self:removeChildByTag(MarchLineTag)

        local soldire = self.soldireNode:getChildByTag(25)                
        if soldire then
            -- tolua.cast(soldire, "cc.Node")            
            -- local rota = self.pos_dir == 0 and 75 or 0
            -- soldire:setRotation(rota)
            tolua.cast(soldire, "FictitiousMarchArmy")
            if self.m_attTime and self.m_attTime > 0 then
                soldire:call("armyAttackAndDisappear", self.m_attTime)
            else
                soldire:call("removeNodeAfterTime", 0)
            end
        end
    end

    local endPos = self.m_endPos --cc.p(300,300)
    local func0 = cc.CallFunc:create(createMarchLine)
    local func1 = cc.CallFunc:create(createSoldire)
    local func2 = cc.CallFunc:create(soldireAttack)
    local func3 = cc.CallFunc:create(function() 
        if self.m_param.cb1 then
            self.m_param.cb1()
        end
    end)
    local func4 = cc.CallFunc:create(function() 
        if self.m_param.cb2 then
            self.m_param.cb2()
            self:removeFromParent()
        end
    end)

    local move_time = (self.m_marchTime or 2) / self.m_defaultSpeed
    local delay_time_1 = (self.m_param.startDelay or 1) / self.m_defaultSpeed
    local delay_time_2 = (self.m_param.endDelay or 2) / self.m_defaultSpeed
    local move_to = cc.MoveTo:create(move_time, endPos)
    local delay1 = cc.DelayTime:create(delay_time_1)
    local delay2 = cc.DelayTime:create(delay_time_2)
    local seq = cc.Sequence:create(delay1,func0,func1,move_to,func2,func3,delay2,func4)

    if self.m_defaultSpeed ~= speed then
        local now = WorldController:call("getInstance"):call("getTime")
        local left = (now - self.m_createTime) / 1000
        if left > self.m_marchTime and left < self.m_marchTime + self.m_param.endDelay then -- 过了出征期
            self.soldireNode:stopAllActions()
            delay2 = cc.DelayTime:create(self.m_param.endDelay/speed)
            seq = cc.Sequence:create(func3,delay2,func4)
        elseif left > 1 and left < self.m_marchTime then -- 在出征期中
            self.soldireNode:stopAllActions()
            move_to = cc.MoveTo:create((self.m_marchTime - left)/speed, endPos)
            delay2 = cc.DelayTime:create(self.m_param.endDelay/speed)
            seq = cc.Sequence:create(func0,func1,move_to,func2,func3,delay2,func4)
        end
        self.m_defaultSpeed = speed
    end
    
    self.soldireNode:runAction(seq)  
end

return AllianceDuelMarchArmyNode

