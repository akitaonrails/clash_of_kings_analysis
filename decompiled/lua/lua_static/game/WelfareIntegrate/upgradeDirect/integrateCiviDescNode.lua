local integrateCiviDescNode = class('integrateCiviDescNode', cc.Layer)

function integrateCiviDescNode:ctor(size, _, mgr)
    self.size = size
    self.mgr = mgr
    self:initDesc()
end

function integrateCiviDescNode:initDesc()
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "scienceUI")

    CCLoadSprite:doResourceByCommonIndex(8, true)
    CCLoadSprite:doResourceByCommonIndex(502, true)
    CCLoadSprite:doResourceByCommonIndex(105, true)
    CCLoadSprite:doResourceByCommonIndex(4, true)
	CCLoadSprite:doResourceByCommonIndex(5, true)


    Drequire("game.WelfareIntegrate.upgradeDirect.integrateCiviDescNode_ui"):create(self, 0, self.size)

    for index = 1, 5 do 
        local funKey = string.format("onBtn%dClick", index)
        self[funKey] = function()
            self:showDetail(index)
        end
    end

    self:initSourceData()
end

function integrateCiviDescNode:initSourceData()
    local desConfig = self.mgr:getDesConfig()

    local hashmap = {}
    for _, data in ipairs4ScatteredT(desConfig) do
        local raceType = data.scienceRaceType
        hashmap[raceType] = hashmap[raceType] or {}
        
        if not hashmap[raceType].raceType then
            hashmap[raceType].raceType = raceType
            hashmap[raceType].sciences = {}
        end

        local typeId = data.scienceRaceTypeId
        hashmap[raceType].sciences[typeId] = hashmap[raceType].sciences[typeId] or {}

        table.insert(hashmap[raceType].sciences[typeId], data)        
    end

    self.tableSource = hashmap
end

function integrateCiviDescNode:showDetail(index)
    self:setVisible(false)

    local sData = self.tableSource[tostring(index)]
    local nKey = string.format("m_name%dLabel", index)
    local title = self.ui[nKey]:getString()

    local node = Drequire("game.WelfareIntegrate.upgradeDirect.integrateCiviDetailNode").new(self.size, title, sData)
    node.onExit = function() self:setVisible(true) end
    self:getParent():addChild(node) 
end

return integrateCiviDescNode