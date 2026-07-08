-- @Author: tangwen
-- @Desc:   钻石拼多多 拼团成功结点
-- @Note:   None
local LibaoGroupSuccess = class("LibaoGroupSuccess", cc.Node)

function LibaoGroupSuccess:ctor()
    utils.loadCCB( self, "ccbi/LibaoGroupSuccess.ccbi" )
    local tClass = Drequire("game.LiBao.GroupBuy.LibaoGroupBuySlot")
    self.m_slotArr = {}
	for i=1,3 do
		local tn = tClass:create()
		self["m_slot"..i]:addChild(tn)
		tn.m_index = i
		table.insert(self.m_slotArr,tn)
    end
    
    local buttonTextArr = {
		{self.m_inviteFriButton,"9700357"},
		{self.m_allianceChatButton,"9900336"},
		{self.m_worldButton,"9900337"},
	}

	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

	self.m_inviteFriButton:setVisible(false)
end

function LibaoGroupSuccess:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.LiBao.GroupBuy.LibaoGroupBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function LibaoGroupSuccess:setData( info )
	self.m_info = info
	self.m_isChatEnable = true
    local membersArray = info.membersArray
    for i,v in ipairs(self.m_slotArr) do
		v:setData(membersArray[i],canJoin)
	end
	
	local group_ok = #membersArray == 3
	if group_ok then
		local cdComp = self.m_cdComp
		if cdComp then
			cdComp:stop()
		end
		self.m_leftTime:setString(getLang('9900338'))
	else
		self:getCdComp():reset(self:getMgrIns():getEndTime())
	end
end

function LibaoGroupSuccess:getCdComp(  )
	local cdComp = self.m_cdComp
	if not cdComp then
	    cdComp = utils.attachCDForLabel( self.m_leftTime, 0xffff, {{func=handler(self,self.onLeftTimeEnd)}}, nil, nil, '9900332' )
	    self.m_cdComp = cdComp
	end
	return cdComp
end

function LibaoGroupSuccess:onLeftTimeEnd(  )
	
end

function LibaoGroupSuccess:onInviteFriClick( pSender )
end

function LibaoGroupSuccess:onAllianceClick( pSender )
	if not self.m_isChatEnable then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("160656"))
		return
	end
	self:getMgrIns():sendToChat(self.m_info.itemId,"alliance")
end

function LibaoGroupSuccess:onWorldClick( pSender )
	if not self.m_isChatEnable then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("160656"))
		return
	end
	self:getMgrIns():sendToChat(self.m_info.itemId,"world")
end

function LibaoGroupSuccess:setChatEnable( isEnable )
	self.m_isChatEnable = isEnable
	self.m_allianceChatButton:setEnabled(isEnable)
	self.m_worldButton:setEnabled(isEnable)
end

return LibaoGroupSuccess