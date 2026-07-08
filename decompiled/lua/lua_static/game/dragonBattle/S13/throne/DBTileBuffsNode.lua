-- 巨龙建筑/城堡-buffs
local DBTileBuffsNode = class("DBTileBuffsNode", cc.Node)
local DragonBattleS13BuffSmallItem = class("DragonBattleS13BuffSmallItem",function() 
    return cc.Node:create()
end)

function DBTileBuffsNode:create(param)
    local node = DBTileBuffsNode.new()
    node:initView(param)
    return node
end

function DBTileBuffsNode:initView(param)
    self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
    self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    self.param = param
    self.cityIndex = param.cityIndex
    self.showType = param.showType

    self:setEffectBuffs()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    return true
end

function DBTileBuffsNode:setEffectBuffs()
    local effectBuffInfo = self:getShowDataBuild()
    if self.showType ~= 1 then
        effectBuffInfo = self:getShowDataCityTile()
    end
    local node = self:getDBBuildBuffsNode(effectBuffInfo)
    self:addChild(node)
end

function DBTileBuffsNode:getShowDataBuild()
    local data = self.ctrl:getBuildingEffectBuffInfo(1, tostring(self.cityIndex), true)
    return data
end

function DBTileBuffsNode:getShowDataCityTile()
    local temp = {}
    local id = self.param.uid
    local allianceId = self.param.allianceId
    local effectBuffInfo = self.ctrl:getBuildingEffectBuffInfo(2, id, true)
    local allianceEffectBuffInfo = self.ctrl:getBuildingEffectBuffInfo(3, allianceId, true)
    table.append(temp,effectBuffInfo)
    table.append(temp,allianceEffectBuffInfo)
    return temp
end

function DBTileBuffsNode:getDBBuildBuffsNode(effectBuffInfo, maxRowCount)
    local configModel = self.dbs13ctrl:getConfigModel()
    local node = cc.Node:create()
	local _list = {}
	for key, value in pairs(effectBuffInfo) do
		table.insert(_list, value)
	end
    local configHeight = 0
    local _maxRowCount = maxRowCount or 4
    local showData = self.ctrl:getDealShowData(_list, _maxRowCount)
    local node = cc.Node:create()
    for rowIndex, rowValue in ipairs(showData) do
        local scaleNum = 1
        for index, value in ipairs(rowValue.list or {}) do
            local buffCfg = configModel:getDragonBuffCfgById(value.buffId)
            if buffCfg then
                local size = cc.size(55, 55)
                local itemNode = DragonBattleS13BuffSmallItem:create()
                itemNode:refreshCell(value, index, self.param)
            
                local startX = -size.width
                local posY = 0 -(rowIndex-1)*size.height*scaleNum-- -size.height*0.5
                local count = math.min(#rowValue.list, _maxRowCount)
                local posX = -(size.width*scaleNum*count*0.5) + (index-1)*size.width*scaleNum
                itemNode:setScale(scaleNum)
                itemNode:setPosition(ccp(posX,posY))
                node:addChild(itemNode)
            end
        end
    end
    return node
end

function DBTileBuffsNode:onEnter()
end

function DBTileBuffsNode:onExit()
end

------------------------- DragonBattleS13BuffSmallItem -------------------------
function DragonBattleS13BuffSmallItem:create()
    local cell = DragonBattleS13BuffSmallItem.new()
    cell:initCell()
    return cell
end

function DragonBattleS13BuffSmallItem:initCell()
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS13BuffIcon_face1")
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_science_face")--todomark test
    self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()

    self.m_effectEndTime = 0
    registerNodeEventHandler(self)
end

function DragonBattleS13BuffSmallItem:refreshCell(info, idx, param)
    self.m_buffInfo = info
	self.m_idx = idx
    self.param = param
    self.showType = self.param.showType
    local cfg = info.buffCfg or self.dbs13ctrl:getConfigModel():getDragonBuffCfgById(info.buffId)
    self.m_buffCfg = cfg
    if table.isNilOrEmpty(info) or table.isNilOrEmpty(self.m_buffCfg) then
        return
    end
    
    local size = cc.size(55, 55)
    local iconSpr = getSafeSprite(cfg.icon..".png", "db_bufficon_1.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 50, true)
    self:addChild(iconSpr, 1)
    local campType =self.dbs13ctrl:getCampTypeByAId(info.allianceId)
    if campType ~= -1 then
        local campPic = campType == 1 and "db_buff_kuang_lan" or "db_buff_kuang_hong"
        local campBg = CCLoadSprite:call('createSprite', campPic..".png")
        CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 50, true)
        self:addChild(campBg, 2)
    end
    self:setContentSize(size)

    local label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))        
    self:addChild(label, 3)
    self.m_lbCdTime = label

    if info.effectEndTime then
        self.m_effectEndTime = GlobalDataCtr.changeTime(atoi(info.effectEndTime)/1000)
    end
    self.m_lbCdTime:setVisible(false)
end

function DragonBattleS13BuffSmallItem:updateEffectTime()
    self.m_lbCdTime:setString("")
	if not self.m_buffInfo or not self.m_effectEndTime then return end
	local leftTime = self.m_effectEndTime - getWorldTime()
	if leftTime > 0 then
		self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
	end
end

function DragonBattleS13BuffSmallItem:updateStamp()
    local leftTime = self.m_effectEndTime - getWorldTime()
    if leftTime >= 0 then
        self.m_lbCdTime:setString(CC_SECTOA(leftTime))
    else
		self.m_lbCdTime:setString("")
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.m_buffInfo.buffId), "buffId")
        dict:setObject(CCString:create(self.m_buffCfg.skill_type), "skillType")
        if self.showType == 1 then
            dict:setObject(CCString:create(self.param.cityIndex), "cityIndex")
        elseif self.showType == 2 then
            dict:setObject(CCString:create(self.param.uid), "uid")
        end
        CCSafeNotificationCenter:postNotification("msg_DBBuff_effectEndTime_Small",dict)
        Dprint("msg_DBBuff_effectEndTime_Small:updateStamp msg_DBBuff_effectEndTime = " .. leftTime)
    end
end

function DragonBattleS13BuffSmallItem:onEnter()
    self:updateEffectTime()
end

function DragonBattleS13BuffSmallItem:onExit()
	if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

return DBTileBuffsNode