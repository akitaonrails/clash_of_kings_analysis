local NationalWarZoneLinkNode =
    class(
    "NationalWarZoneLinkNode",
    function()
        return cc.Layer:create()
    end
)

NationalWarZoneLinkNode.__index = NationalWarZoneLinkNode
function NationalWarZoneLinkNode:create(params)
    local ret = NationalWarZoneLinkNode.new()
    require("game.NationalWar.NationalWarZoneLinkNode_ui"):create(ret)
    if ret then
        ret:initView(params)
    end
    return ret
end

function NationalWarZoneLinkNode:initView(params)
    self.params = params
    if self.params.type == 2 then
        pic = "national_war_zone_link_1.png"
    elseif self.params.type == 3 then
        pic = "national_war_zone_link_1.png"
    else
    end
    self.ui.m_sprLinkBg:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
end

function NationalWarZoneLinkNode:updateData(data)
    self.data = nil
    if self.params.type == 2 then
        self.data = data.secondGroupData
    elseif self.params.type == 3 then
        self.data = data.centerGroupData
    else
    end
    if self.data ~= nil then
        local paramsCountry = {
            data = self.data,
            type = self.params.type
        }
        local centerPos = cc.p(50, 0)
        self:addNodeToCountryNode(1, centerPos, paramsCountry)
    end
end

function NationalWarZoneLinkNode:addNodeToCountryNode(idx, pos, paramsCountry)
    local countryNode = Drequire("game.NationalWar.NationalWarCountryTile"):create(paramsCountry)
    countryNode:setAnchorPoint(ccp(0, 0))
    countryNode:setPosition(pos)
    countryNode:setTag(3000 + idx)
    self:addChild(countryNode, 1)
end

function NationalWarZoneLinkNode:onEnterFrame()
end

function NationalWarZoneLinkNode:onEnter()
end

function NationalWarZoneLinkNode:onExit()
end

return NationalWarZoneLinkNode
