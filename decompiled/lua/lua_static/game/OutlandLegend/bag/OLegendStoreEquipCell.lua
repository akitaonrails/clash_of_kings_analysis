local OLegendStoreEquipCell = class("OLegendStoreEquipCell",
    function()
        return cc.Layer:create()
    end
)
OLegendStoreEquipCell.__index = OLegendStoreEquipCell
local OLegendBattleEffectCell = require("game.OutlandLegend.battle.OLegendBattleEffectCell")

function OLegendStoreEquipCell:create()
    local ret = OLegendStoreEquipCell.new()
	utils.getExtendClass( "Template_ui" ):create(ret,"OLegendStoreEquipCell.ccbi",0,nil,true,{})
	if ret:initView() then
		return ret
    end
    return nil
end

function OLegendStoreEquipCell:initView()
	registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function OLegendStoreEquipCell:refreshCell(data, idx)
	self.m_data = data
    self.m_index = idx
	if data then
		local tbl = {itemId = data.info.itemId, type = 47, num = data.info.count}
		LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_iconNode, 80, nil, self.ui.m_numLabel1, nil, true)
		self.ui.m_nameLabel:setString(getLang(data.config.name))
	end
	self:refreshEffect()
end

function OLegendStoreEquipCell:useToolRefresh(tbl)
	if tbl and tbl.itemId == self.m_data.info.itemId then
		local item = OLegendItemController:getInstance():getItemModle():getItemById(self.m_data.info.itemId)
		if item then
			local tbl = {itemId = self.m_data.info.itemId, type = 47, num = item.info.count}
			LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_iconNode, 80, nil, self.ui.m_numLabel1, nil, true)
		end
	end
end

function OLegendStoreEquipCell:refreshEffect()
	local tbl = OLegendItemController:getInstance():getEffectList(self.m_data.info.itemId)
    for idx = 1, 4 do
        self.ui["m_pNodeEffect"..idx]:removeAllChildren()

        if tbl[idx] then
            local effectNode = OLegendBattleEffectCell:create(tbl[idx])
            effectNode:setPosition(ccp(-60,-66))
            self.ui["m_pNodeEffect"..idx]:addChild(effectNode)
        end
    end
end 

function OLegendStoreEquipCell:onEnter()
	gNotifierCenter:listen("USE_TOOL_CALLBACK", self.useToolRefresh, self)
end

function OLegendStoreEquipCell:onExit()
	gNotifierCenter:ignore("USE_TOOL_CALLBACK", self.useToolRefresh, self)
end

function OLegendStoreEquipCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	return true
end

function OLegendStoreEquipCell:onTouchMoved(x, y)
	
end

function OLegendStoreEquipCell:onTouchEnded(x, y)
	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 10) then return end
	if isTouchInside(self.ui.m_openNode, x, y) then
		gNotifierCenter:trigger("outlandLegend_storeOpenEquip", self.m_data)
	end
end

return OLegendStoreEquipCell
