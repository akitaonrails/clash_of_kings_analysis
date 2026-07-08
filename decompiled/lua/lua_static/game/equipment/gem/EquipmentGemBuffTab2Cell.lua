--[[ 
    宝石图鉴组加成单元格
    @author: Awen
    @date: 2020-08-18
 ]]
local EquipmentGemBuffTab2Cell = class("EquipmentGemBuffTab2Cell", function() return cc.Layer:create() end)

function EquipmentGemBuffTab2Cell:create()
    local view = EquipmentGemBuffTab2Cell.new()
    Drequire("game.equipment.gem.EquipmentGemBuffTab2Cell_ui"):create(view)
    return view
end

function EquipmentGemBuffTab2Cell:refreshCell(info, idx)
    -- 图标
    self.ui.m_nodeIcon:removeAllChildren()
    local iconName = string.format("gem_buff_icon%d.png", idx + 1)
    local iconSpr = CCLoadSprite:createSprite(iconName)
    self.ui.m_nodeIcon:addChild(iconSpr)

    -- 
    self.ui.m_labelDesc1:setString(getLang(info.desc1, info.points))
    if info.type == "1" then
        self.ui.m_labelDesc2:setString(getLang(info.desc2, string.format("%s%%", info.param)))
    else
        self.ui.m_labelDesc2:setString(getLang(info.desc2, info.param))
    end

    if info.activeCount >= info.points then
        CCCommonUtilsForLua:setSpriteGray(iconSpr, false)
        self.ui.m_labelState:setString(getLang("4514107")) -- 4514107=已激活
        self.ui.m_labelDesc1:setColor(ccc3(86,229,120))
        self.ui.m_labelDesc2:setColor(ccc3(86,229,120))
        self.ui.m_labelState:setColor(ccc3(86,229,120))
    else
        CCCommonUtilsForLua:setSpriteGray(iconSpr, true)
        self.ui.m_labelState:setString(getLang("111911", info.activeCount, info.points)) -- 111911={0}/{1}
        self.ui.m_labelDesc1:setColor(ccc3(222,222,222))
        self.ui.m_labelDesc2:setColor(ccc3(222,222,222))
        self.ui.m_labelState:setColor(ccc3(222,222,222))
    end
end

return EquipmentGemBuffTab2Cell