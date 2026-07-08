-- @Author: tangwen
-- @Desc:   钻石拼多多 插槽
-- @Note:   None
local LibaoGroupBuySlot = class("LibaoGroupBuySlot", cc.Node)

function LibaoGroupBuySlot:ctor()
	utils.loadCCB( self, "ccbi/LibaoGroupBuySlot.ccbi" )

end

function LibaoGroupBuySlot:onSlotClick( pSender )
	-- if not self.m_canJoin then
	-- 	return
	-- end

	-- if utils.delayClickBtn( pSender, 1 ) then
	-- 	return
	-- end
	
end

function LibaoGroupBuySlot:setData( t_data,canJoin )
	local has_icon = not not t_data
	self.m_canJoin = canJoin

	self.m_headRoot:setVisible( has_icon )
	self.m_addPic:setVisible( not has_icon )
	self.m_nameTxt:setString( '' )

	if not has_icon then
		return
	end

	local info_pic      = t_data.pic or ""
	local info_picVer   = tonumber(t_data.picVer)
	-- self.ui.m_playerName:setString(t_data.name or "")
	-- self.ui.m_allianceName:setString(t_data.abbr or "")
	local in_alli = not string.isNilOrEmpty(t_data.abbr)
	local info_uid      = ""
	local info_picfraId = t_data.picfraId or ""

    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 65)
    self.m_headRoot:removeAllChildren()
    self.m_headRoot:addChild(headIcon)

    self.m_nameTxt:setString( in_alli and string.format("%s: %s",t_data.abbr,t_data.name) or t_data.name )
end

function LibaoGroupBuySlot:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.LiBao.GroupBuy.LibaoGroupBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

return LibaoGroupBuySlot