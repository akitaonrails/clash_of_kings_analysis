---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE装备展示属性node
---------------------------------------------------------------------------------------------
local PveEquipmentInfoNode = class("PveEquipmentInfoNode", cc.Layer)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEquipmentInfoNode:ctor(params)
    CCLoadSprite:call("doResourceByCommonIndex", 3, true)
    utils.getExtendClass( "Template_ui" ):create(self,"PveEquipmentInfoNode.ccbi",0,nil,true)
    self.m_equipQuery = PveEquipmentMgr.getInstance():getEquipQuery()
    self:initNode(params)
end
---------------------------------------------------------------------------------------------
-- initNode -- 初始化node
---------------------------------------------------------------------------------------------
function PveEquipmentInfoNode:initNode(params)
    self.m_data = params
    local attriName = self.m_equipQuery:getAttributeName(params[1])
    self.ui.m_attriName:setString(getLang(attriName))
    self.ui.m_attriNum:setString("+" .. params[2] .. "%")
end
---------------------------------------------------------------------------------------------
-- setCompareInfo -- 设置对比数据
---------------------------------------------------------------------------------------------
function PveEquipmentInfoNode:setCompareInfo(compare_num)
    if string.isNilOrEmpty(compare_num) then
        local picName = "EquipPVE_icon_01.png"
        local spr = utils.getSafeSprite(picName, picName)
        self.ui.m_compareBase:addChild(spr)
        return
    end
    local leftNum = atoi(self.m_data[2])
    local rightNum = atoi(compare_num)
    if leftNum > rightNum then
        local picName = "EquipPVE_icon_01.png"
        local spr = utils.getSafeSprite(picName, picName)
        self.ui.m_compareBase:addChild(spr)
    elseif rightNum > leftNum then
        local picName = "EquipPVE_icon_02.png"
        local spr = utils.getSafeSprite(picName, picName)
        self.ui.m_compareBase:addChild(spr)
    end
end
return PveEquipmentInfoNode