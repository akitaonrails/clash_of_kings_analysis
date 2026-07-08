--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                 阿卡姆 资源箱子面板 箱子列表cell                                 *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamResourceCell = class("ArkhamResourceCell",
function()
    return cc.Layer:create()
end
)

--[[********************************************************************************************
* create -- 初始化试图                                                                          *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceCell:create()
    local cell = ArkhamResourceCell.new()
    Drequire("game.ArkhamFactory.ResourceView.ArkhamResourceCell_ui"):create(cell, 0)
    return cell
end

--[[********************************************************************************************
* refreshCell -- 刷新                                                                          *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceCell:refreshCell(data, idx)
    local itemId = tonumber(data.itemId)
    local toolInfo = ToolController:call("getToolInfoByIdForLua", itemId)
	local name = toolInfo:call("getName")
	local des = getLang(toolInfo:getProperty("des"))
	local cnt = toolInfo:call("getCNT")

    self.isJump = data.isJump
    self.cnt = cnt
    self.itemId = itemId

    self.ui.m_nameLabel:setString(name)
	self.ui.m_desLabel:setString(des)
	self.ui.m_numLabel:setString(tostring(cnt))

    CCCommonUtilsForLua:call("createGoodsIcon", itemId, self.ui.m_picNode, cc.size(98, 98))

    if (cnt > 0) then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("672464")) -- 672464=使用
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("672463")) -- 672463=获得
    end
end

--[[********************************************************************************************
* onClickUseBtn -- 点击使用                                                                     *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceCell:onClickUseBtn()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if (self.cnt > 0) then
        self:onUseTool()
    else
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
        PopupViewController:addPopupView(view)
    end
end

--[[********************************************************************************************
* onUseTool -- 使用道具                                                                        *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceCell:onUseTool()
    if (self.cnt == 1) then
        ToolController:call("useTool", self.itemId, 1, true)
    else
        local dict = CCDictionary:create()
		dict:setObject(CCString:create("ToolNumSelectView"), "name")
 		dict:setObject(CCString:create(tostring(self.itemId)), "itemId")
 		dict:setObject(CCString:create("0"), "opFrom")
 		dict:setObject(CCString:create(""), "targetId")
 		LuaController:call("openPopViewInLua", dict)
    end
end

return ArkhamResourceCell