local superClass = require("game.Vip.VipDetailCell")
local VipDetailHasDukeCell = class("VipDetailHasDukeCell",superClass)

function VipDetailHasDukeCell:ctor(params)
    local  proxy = cc.CCBProxy:create()

    local  node  = CCBReaderLoad("Lua_VipDetailHasDukeCell.ccbi", proxy, self)
    if(nil == node) then
        return
    end
    
    self:addChild(node)
    self.ccbNode = node
    self.index = params.index
    self.m_itemID = params.itemID
    self.key = params.key
    self:initData()
	return self
end

return VipDetailHasDukeCell