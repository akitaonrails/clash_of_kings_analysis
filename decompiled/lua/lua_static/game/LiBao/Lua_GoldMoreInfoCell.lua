-------------------------------------------- Lua_GoldMoreInfoCell Start --------------------------------------------
local Lua_GoldMoreInfoCell = class("Lua_GoldMoreInfoCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function Lua_GoldMoreInfoCell:create(idx)
    local ret = Lua_GoldMoreInfoCell.new()
    Drequire("game.LiBao.Lua_GoldMoreInfoCell_ui"):create(ret)
    ret.ui.m_spriteRedLine:setVisible(false)
    -- registerTouchHandler(ret)
    -- ret:setTouchEnabled(true)
    -- ret:setSwallowsTouches(false)
    return ret
end

function Lua_GoldMoreInfoCell:refreshCell(info , idx)
    self.m_info = info
    LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconNode, 58, self.ui.m_nameLabel, self.ui.m_numLabel, false, true, self.m_info.parent, self.ui.nodeccb)
end

function Lua_GoldMoreInfoCell:onEnter()
end

function Lua_GoldMoreInfoCell:onExit()
end

-- function Lua_GoldMoreInfoCell:onTouchBegan(x, y)
--     -- dump(" Lua_GoldMoreInfoCell:onTouchBegan ~~~~~ ")
--     self.touchMoved = true
--     if (not self.m_info.parent or touchInside(self.m_info.parent, x, y) )
--         and touchInside(self.ui.m_mainNode, x, y) 
--         then
--         self.touchX = x
--         self.touchY = y
--         self.touchMoved = false
--         return true
--     end

--     return false
-- end

-- function Lua_GoldMoreInfoCell:onTouchMoved(x, y)
--     if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
--         self.touchMoved = true
--     end
-- end

-- function Lua_GoldMoreInfoCell:onTouchEnded(x, y)
--     if self.touchMoved == false then
--         if self.m_info.type == 1 then
--             return
--         end
--         local flyStr = ""
--         if tonumber(self.m_info.itemId) < 10 then
--             flyStr = CCCommonUtilsForLua:call("getResourceNameByType", self.m_info.itemId)
--         else
--             local name = getLang(CCCommonUtilsForLua:call("getPropById", self.m_info.itemId, "name"))
--             local description = getLang(CCCommonUtilsForLua:call("getPropById", self.m_info.itemId, "description"))
--             flyStr = name.."\n"..description
--         end

--         LuaController:flyHint("", "", flyStr)
--     end
-- end



-------------------------------------------- Lua_GoldMoreInfoCell End --------------------------------------------

return Lua_GoldMoreInfoCell