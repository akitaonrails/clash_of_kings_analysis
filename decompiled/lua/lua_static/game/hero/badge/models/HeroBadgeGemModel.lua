-- @Author: yanwei
-- @Date: 2021-03-30 16:16:51
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-30 16:16:51
-- 英雄信物的Model
local BaseModel = Drequire('game.formationTrain.models.BaseModel')
local HeroBadgeGemModel = class('HeroBadgeGemModel', BaseModel)

function HeroBadgeGemModel:init(  )
	self.control = HeroBadgeController:getInstance()
	self.m_loadData = false
	-- self._data 信物之魂背包
end

function HeroBadgeGemModel:parse( tbl )
	self.super.parse(self, tbl)
	self:initBaseConfig()
	self.m_loadData = true
end

function HeroBadgeGemModel:initBaseConfig()
	-- 初始化基础信息
	local newList = {}
	for k, v in ipairs(badgeList) do
		newList[v.uuid] = v
	end
	self._data.allHeroBadgeGem = newList
end

function HeroBadgeGemModel:getHeroBadgeGemList()
    -- 信物之魂列表
    return self._data.allHeroBadgeGem or {}
end

function HeroBadgeGemModel:getStoventId()
    -- 炉子里的信物之魂Id
    return self._data.stovent_id
end

function HeroBadgeGemModel:dealAddStove(tbl)
    -- 加入炉子
    local uuid = tbl.uuid
    self._data.stovent_id = uuid
end

function HeroBadgeGemModel:dealRefine(tbl)
    -- 淬炼 结果类型 0摧毁1孵化2晋升3蜕变
    local tpe = tonumber(tbl.type)
    local uuid = tbl.uuid
    local badgeGemList = self:getHeroBadgeGemList()
    if tpe == 0 then
        self._data.stovent_id = ''
        badgeGemList[uuid] = nil
    elseif tpe == 1 then
    elseif tpe == 2 or tpe == 3 then
    end
    -- 合并
    local changeInfo = tbl.changeInfo or {}
    for i,v in ipairs(changeInfo) do
        badgeGemList[v.uuid] = v
    end
end

function HeroBadgeGemModel:dealBack(tbl)
    -- 退阶
    local uuid = tbl.uuid
    local badgeGemList = self:getHeroBadgeGemList()
    badgeGemList[uuid] = nil
    local newHeroBadgeGem = tbl.newHeroBadgeGem or {}
    for i,v in ipairs(newHeroBadgeGem) do
        badgeGemList[v.uuid] = v
    end
    self._data.stovent_id = ''
end

return HeroBadgeGemModel