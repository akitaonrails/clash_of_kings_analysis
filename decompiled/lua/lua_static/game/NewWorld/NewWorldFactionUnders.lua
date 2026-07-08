local NewWorldFactionUnders = class('NewWorldFactionUnders', cc.Layer)

function NewWorldFactionUnders:create(cityInfo, index)
    CCLoadSprite:call("loadDynamicResourceByName", "DarkCivilization_face")
    local view = NewWorldFactionUnders.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NewWorldFactionUnders.ccbi", 0, nil, true)
    if view:initNode(cityInfo, index) then 
        return view 
    end
end

function NewWorldFactionUnders:initNode( cityInfo, index )
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    self.cityIndex = index
    -- 0-关闭 1-争夺中、2-争夺结束 三个阶段
    self.luaMap.state = tonumber(self.luaMap.state) or 0
    self.luaMap.endTime = (tonumber(self.luaMap.endTime) or 0) / 1000 
    self.luaMap.maxDefence = tonumber(self.luaMap.maxDefence) or 0
    self.luaMap.curDefence = tonumber(self.luaMap.curDefence) or 0
    self.luaMap.clashIndex = tonumber(self.luaMap.clashIndex) or 1
    self.luaMap.crashEndTime = atoi(self.luaMap.crashEndTime) / 1000
    self.luaMap.nextFightTime = (tonumber(self.luaMap.nextFightTime) or 0) / 1000 
    -- self.luaMap.occupyFaction = tonumber(self.luaMap.occupyFaction)      --占领势力(驻扎)
    -- self.luaMap.faction = tonumber(self.luaMap.faction)      --归属势力
    self.luaMap.recoverDefence = tonumber(self.luaMap.recoverDefence) or 0
    self:initCity()
    self:initState()
    return true
end

function NewWorldFactionUnders:initCity(  )
    --从配置中取
    local skin = self.m_ctrl:getSkinByIndex(self.luaMap.clashIndex)
    if skin then
        self.ui.m_nodeCity:removeAllChildren()
        self.ui.m_nodeCity:addChild(skin)
    end

    --name
    local nameStr = self.m_ctrl:getNameByIndex(self.luaMap.clashIndex)
    self.ui.m_lblCityName:setString(nameStr)
    -- 修改层级
    local pos = self.cityInfo:call("GetPositionInMap")    
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        self.ui.m_nodeOther:retain()
        self.ui.m_nodeOther:removeFromParent()
        labelBatch:addChild(self.ui.m_nodeOther, self.cityIndex)
        local nodePosX,nodePosY = self.ui.m_nodeOther:getPosition()
        self.ui.m_nodeOther:setPosition(pos.x+nodePosX, pos.y+nodePosY)
        self.ui.m_nodeOther:release()
    end 
end

function NewWorldFactionUnders:initState( ... )
    -- 根据状态初始化 0-关闭 1-争夺中、2-争夺结束 三个阶段
    if self.luaMap.occupyFaction == "" then
        self.ui.m_lblDesc:setString(getLang("671952") .. self.luaMap.faction)
    else
        self.ui.m_lblDesc:setString(getLang("671952") .. self.luaMap.occupyFaction)
    end   
    local callBackParam = {{func=function (  )
        self:initState()
    end}}
    local curTime = getTimeStamp()
    local curFactionState = self.m_ctrl:getFactionState()
    local kingdomInfo = self.m_ctrl:getFactionKingdomInfoData()
    self.ui.m_progressNode:setVisible(false)
    self.ui.m_sprProtec:setVisible(true)
    self.ui.m_openClose:setVisible(false)
    if curFactionState == FACTION_STATE.WAITING_STATE
    or curFactionState == FACTION_STATE.MATCHING_STATE
    or curFactionState == FACTION_STATE.ANNOUNCING_STATE then
        if self.luaMap.nextFightTime > 0 then
            self.ui.m_openClose:setVisible(true)
            -- 671950=距离纷争阶段开始还有：
            utils.attachCDForLabel( self.ui.m_lblTime, self.luaMap.nextFightTime,nil,nil,nil,'671950' )
        end
    elseif curFactionState == FACTION_STATE.FIGHTING_STATE then
        self.ui.m_sprProtec:setVisible(not self.luaMap.state == CLASH_CIVI_STATE.FIGH_STATE)
        self.ui.m_openClose:setVisible(true)
        self.ui.m_progressNode:setVisible(true)
        local scale = self.luaMap.curDefence / self.luaMap.maxDefence
        self.ui.m_progress:setScaleX(scale)
        local rMaxNum = self.luaMap.maxDefence - self.luaMap.curDefence
        local recoverDefence = self.luaMap.recoverDefence
        recoverDefence = math.min(rMaxNum, recoverDefence)
        local progressStr = tostring(self.luaMap.curDefence) .." / "..tostring(self.luaMap.maxDefence)
        local showrRecoverDef = self.luaMap.curDefence ~= self.luaMap.maxDefence and recoverDefence>0
        local recoverDefStr = showrRecoverDef and ("+"..recoverDefence) or ""
        progressStr = string.format("%s%s/%s",tostring(self.luaMap.curDefence), recoverDefStr, tostring(self.luaMap.maxDefence))
        self.ui.m_progressLbl:setString(progressStr)
        self.ui.m_progressRecover:setVisible(showrRecoverDef)
        if showrRecoverDef then
            local size = self.ui.m_progress:getContentSize()
            local addScale = recoverDefence / self.luaMap.maxDefence
            self.ui.m_progressRecover:setScaleX(addScale)
            local startPosX = self.ui.m_progress:getPositionX()
            local posX = scale * size.width
            self.ui.m_progressRecover:setPositionX(posX+startPosX)
        end
        if self.luaMap.curDefence == 0 then
            self.ui.m_sprProtec:setVisible(true)
        end
        if self.luaMap.crashEndTime > curTime then
            -- 671951=距离所有权变更还有：
            utils.attachCDForLabel( self.ui.m_lblTime, self.luaMap.crashEndTime,callBackParam,nil,nil,'671951' )
        elseif self.luaMap.endTime > 0 then
            -- 671949=距离纷争结束还有：
            utils.attachCDForLabel( self.ui.m_lblTime, self.luaMap.endTime,nil,nil,nil,'671949' )
        end
    elseif curFactionState == FACTION_STATE.AWARD_STATE then
        local endTime = atoi(kingdomInfo.endTime) / 1000
        if endTime > 0 then
            self.ui.m_openClose:setVisible(true)
            -- 52248094=距离结算阶段结束还有：\n{0}
            utils.attachCDForLabel( self.ui.m_lblTime,endTime,callBackParam,nil,nil,'52248094' )
        end
    elseif curFactionState == FACTION_STATE.FINAL_RANK_STATE then
        local endTime = atoi(kingdomInfo.endTime) / 1000
        if endTime > 0 then
            self.ui.m_openClose:setVisible(true)
            -- 52248095=距离冲刺阶段结束还有：\n{0}
            utils.attachCDForLabel( self.ui.m_lblTime,endTime,callBackParam,nil,nil,'52248095' )
        end
    end
end

function NewWorldFactionUnders:onEnter( ... )
    gNotifierCenter:listen(self.m_ctrl.m_refreshClashDataKey, self.refreshPointData, self)
    gNotifierCenter:listen("faction_flyRecoverDefence", self.flyRecoverDefence, self)
end

function NewWorldFactionUnders:onExit( ... )
    gNotifierCenter:ignoreScope(self)
end

function NewWorldFactionUnders:refreshPointData(tbl)
    self:initState()
end

function NewWorldFactionUnders:flyRecoverDefence(tbl)
    if tonumber(tbl.clashIndex) ~= self.luaMap.clashIndex then 
        return 
    end
    self:initState()
    local pos1 = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
    local pos = WorldController:call("getViewPointByTilePoint", pos1)
    local flyStr = "+"..tbl.addDefence
    self.m_ctrl:flyTipAtBuild(flyStr,pos,cc.c3b(0,255,0)) 
end

function NewWorldFactionUnders.addNewWorldFactionUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
	    return nil
	end
    if cityInfo:getProperty("luaType") ~= WorldCityType.WORLD_CUP_CLASH_CIVILIZATION then
        return nil
    end
    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local under = NewWorldFactionUnders:create(cityInfo, index)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    if under.ui.m_nodeOther then
        ret:addObject(under.ui.m_nodeOther)
    end
    world:call("getCityBatchNode"):addChild(under, index)    
    return ret
end

return NewWorldFactionUnders
