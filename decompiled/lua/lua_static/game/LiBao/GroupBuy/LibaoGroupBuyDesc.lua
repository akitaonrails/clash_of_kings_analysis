-- @Author: tangwen
-- @Desc:   钻石拼多多 插槽
-- @Note:   None
local LibaoGroupBuyDesc = class("LibaoGroupBuyDesc", cc.Node)

function LibaoGroupBuyDesc:ctor()
	utils.loadCCB( self, "ccbi/LibaoGroupBuyDesc.ccbi" )
	
end

function LibaoGroupBuyDesc:setData( t_data,canJoin )
end

function LibaoGroupBuyDesc:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.LiBao.GroupBuy.LibaoGroupBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function LibaoGroupBuyDesc:setTitle( title )
	self.m_descTittle:setString(title)
end

return LibaoGroupBuyDesc