local PaoKuMultiSprite = Drequire("game.paoku.CommonCom.PaoKuMultiSprite")
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuBarrelType = class("PaoKuBarrelType", PaoKuMultiSprite)
PaoKuBarrelType.key_name = "PaoKuBarrelType"

function PaoKuBarrelType:create(obj, param)
    local com = PaoKuBarrelType.new()
    com:init(obj, param)
    return com
end

function PaoKuBarrelType:initMultiSprite(param)
    if not self.m_node then
        self.m_node = cc.Node:create()
        self.m_param.parentNode:addChild(self.m_node)
    end
    if not self.m_spriteTypes then
        self.m_spriteTypes = {}
    end

    local number = 1
    if param.barrelType == PaoKuCommon.BarrelType.People and tonumber(param.soldierNumber) > 1 then
        number = tonumber(param.soldierNumber)
    end
    if #self.m_spriteTypes < number then
        for i=#self.m_spriteTypes+1,number do
            self:addSprite()
        end
    end

    for index, value in ipairs(self.m_spriteTypes) do
        if index <= number then
            value:setVisible(true)
            value:setScale(param.typeScale)
            value:setSpriteFrame(CCLoadSprite:call("loadResource", self:getSpriteName(param)))
            value:setPosition(param.typePosOffset)
        else
            value:setVisible(false)
        end
    end

    -- todo: 处理People类型的特殊情况
    if param.barrelType == PaoKuCommon.BarrelType.People then
        if tonumber(param.soldierNumber) == 2 then
            local x = self.m_spriteTypes[1]:getContentSize().width / 2
            self.m_spriteTypes[1]:setPosition(ccpAdd(param.typePosOffset, cc.p(-x, 0)))
            self.m_spriteTypes[2]:setPosition(ccpAdd(param.typePosOffset, cc.p(x, 0)))
        end
    end
end

function PaoKuBarrelType:addSprite()
    local spriteType = CCLoadSprite:createSprite("")
    table.insert(self.m_spriteTypes, spriteType)
    self.m_node:addChild(spriteType)
end

function PaoKuBarrelType:getSpriteName(param)
    local name = ""
    if tonumber(param.barrelType) == PaoKuCommon.BarrelType.People then
        name = "man_mutong.png"
    elseif tonumber(param.barrelType) == PaoKuCommon.BarrelType.Weapon then
        name = "xiaoyouxi_wuqi"..tostring(param.weaponLevel)..".png"
    end
    return name
end

return PaoKuBarrelType