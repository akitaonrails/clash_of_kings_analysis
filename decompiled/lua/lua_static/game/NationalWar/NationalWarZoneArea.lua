local NationalWarZoneArea =
    class(
    "NationalWarZoneArea",
    function()
        return cc.Layer:create()
    end
)

NationalWarZoneArea.__index = NationalWarZoneArea
function NationalWarZoneArea:create(params)
    local ret = NationalWarZoneArea.new()
    require("game.NationalWar.NationalWarZoneArea_ui"):create(ret)
    if ret then
        ret:initView(params)
    end
    return ret
end

function NationalWarZoneArea:initView(params)
    -- 背景图
    self.ui.m_sprBg:setSpriteFrame(CCLoadSprite:call("loadResource", "national_war_zone_bg.png"))
    self.isCreateCountryTile = false
end

function NationalWarZoneArea:updateData(data)
    self.m_serverDataArr = data.serverDataArr
    self.firstGroupData = data.firstGroupData
end

function NationalWarZoneArea:createCountryTile()
    if self.isCreateCountryTile == true or self.m_serverDataArr == nil or self.firstGroupData == nil then
        return
    end

    local posArr = {
        cc.p(180, 699),
        cc.p(363, 715),
        cc.p(600, 800),
        cc.p(158, 421),
        -- cc.p(448, 507),
        cc.p(690, 590),
        cc.p(320, 300),
        cc.p(357, 110),
        cc.p(550, 155)
    }

    local centerPos = cc.p(448, 507)

    if #self.m_serverDataArr > 0 then
        self.ui.m_nodeCountry:removeAllChildren()
        -- 生成战区国家
        for idx = 1, #self.m_serverDataArr do
            local serverData = self.m_serverDataArr[idx]
            local params = {
                data = serverData,
                type = 0
            }
            local pos = posArr[serverData.location + 1]
            self:addNodeToCountryNode(idx, pos, params)
        end
    end

    dump(self.firstGroupData, "self.firstGroupData", 10)
    if self.firstGroupData ~= nil and self.firstGroupData.groupId ~= nil  then
        local params = {
            data = self.firstGroupData,
            type = 1
        }
        self:addNodeToCountryNode(1, centerPos, params)
    end

    self.isCreateCountryTile = true
end

function NationalWarZoneArea:addNodeToCountryNode(idx, pos, params)
    local countryNode = Drequire("game.NationalWar.NationalWarCountryTile"):create(params)
    countryNode:setAnchorPoint(ccp(0, 0))
    countryNode:setPosition(pos)
    if params.type == 0 then -- 普通主城
        countryNode:setTag(1000 + idx)
    else -- 一级战区城堡
        countryNode:setTag(2000 + idx)
    end
    self.ui.m_nodeCountry:addChild(countryNode, 1)
end

function NationalWarZoneArea:onEnterFrame()
end

function NationalWarZoneArea:onEnter()
end

function NationalWarZoneArea:onExit()
end

return NationalWarZoneArea
