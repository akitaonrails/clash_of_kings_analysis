--pve集结角色详情浮窗
local PVERoleDescNode = class("PVERoleDescNode",cc.Node)
local HP_BAR_WIDTH = 250
function PVERoleDescNode:create(data)
    local view = PVERoleDescNode.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PVERoleDescNode.ccbi",0,nil,true,{})
    if view:initView(data) then
        return view
    end
end
function PVERoleDescNode:initView(data)
    tolua.cast(self.ui.m_clipRed, "cc.ClippingRectangleNode")
    tolua.cast(self.ui.m_clipGreen, "cc.ClippingRectangleNode")
    self:refreshUI(data)
    return true
end
function PVERoleDescNode:refreshUI(data)
    --兵种图标
    local picSpr = PVEDataCtl:getArmyTagIconById(data.armyId or "")
    local sf1 = utils.getSafeSpriteFrame(picSpr, "blankFrame.png")
    self.ui.m_sprArmy:setSpriteFrame(sf1)
    self.ui.m_sprArmy:setScale(30 / self.ui.m_sprArmy:getContentSize().width)
    if atoi(data.clonePlayerIndex) > 0 then
        local cloneStr = getLang("52631206") .. data.clonePlayerIndex
        local nameStr = string.format("%s(%s) Lv.%s", data.name, cloneStr, data.level)
        self.ui.m_lbName:setString(nameStr)
    else
        self.ui.m_lbName:setString(data.name.." Lv."..data.level)
    end
     --hp
    self:setHPBar(atoi(data.curToops), atoi(data.hurtToops), PVEDataCtl:getMaxToops())
    self:addEquip(data.equip)
    --战力
    self.ui.m_lbZhanli:setString(getLang("45000233",CC_CMDITOA(data.power)))
end

--血条
function PVERoleDescNode:setHPBar(curToops, hurtToops, maxToops)
    local greenPro = curToops / maxToops
    local redPro = (curToops + hurtToops) / maxToops
    local bloodStr = ""
    if curToops == maxToops then
        bloodStr = curToops
    elseif hurtToops == maxToops then
        bloodStr = hurtToops
    else
        bloodStr = curToops.."/"..hurtToops
    end
    --self.ui.m_lbBlood:setString(bloodStr)
    self:setHpBarPro(self.ui.m_clipGreen,greenPro)
    self:setHpBarPro(self.ui.m_clipRed,redPro)
end

function PVERoleDescNode:setHpBarPro(bar,pro)
    local rect = bar:getClippingRegion()
    rect.width = HP_BAR_WIDTH * pro
    bar:setClippingRegion(rect)
end
function PVERoleDescNode:addEquip(equip)
    self.ui.m_nodeEquip:removeAllChildren()
    local posX = 0
    local EquipUitls = PveEquipmentMgr.getInstance():getEquipUtils()
    for k, v in ipairs(equip.wornEquipArr) do
        local icon = EquipUitls.createPveEquipIcon(v.configId, 40,v.useTimes)
        self.ui.m_nodeEquip:addChild(icon)
        icon:setPositionX(posX)
        posX = posX + 60
    end
end
function PVERoleDescNode:onEnter()
end

function PVERoleDescNode:onExit()
end
return PVERoleDescNode
