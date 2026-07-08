local RechargeLegendRankCell = class("RechargeLegendRankCell",
	function() 
		return cc.Layer:create()
	end
)

function RechargeLegendRankCell:create(idx)
	local view = RechargeLegendRankCell.new()
	Drequire("game.RechargeLegend.RechargeLegendRankCell_ui"):create(view, 0)
	return view
end

function RechargeLegendRankCell:refreshCell(info, idx)
	self.m_info = info
	self.ui.m_rankNode:setVisible(false)
	self.ui.m_moreNode:setVisible(false)
	if self.m_info.dataType == 0 then
		self.ui.m_rankNode:setVisible(true)

		if not self.m_info.showSearch then
			self.ui.m_rankLabel:setPositionY(0)
			self.ui.m_searchBtn:setVisible(false)
		end

		self.ui.m_rankLabel:setString(info.rank)
		if info.maxRank and tonumber(info.rank) > tonumber(info.maxRank) then
			self.ui.m_rankLabel:setString(info.maxRank .. "+")
		end
		self.ui.m_numLabel:setString(CC_CMDITOA(info.val))
		self.ui.m_pNameLabel:setString(info.abbr)
		self.ui.m_sNumLabel:setString(getLang("138027") .. ": " .. info.sid)

		self.ui.m_headNode:removeAllChildren()
		local icon = info.icon
		if not icon or icon == "" then
			icon = "Allance_flay.png"
		else
			icon = icon .. ".png"
		end

		local head = CCLoadSprite:call("createSprite", icon)
		head:setScale(0.5)
		self.ui.m_headNode:addChild(head)
	else
		self.ui.m_moreNode:setVisible(true)
		if self.m_info.dataType == 1 then
			self.ui.m_moreTxt:setString(getLang("221126"))
		else -- if self.m_info.dataType == 2 then
			self.ui.m_moreTxt:setString(getLang("221127"))
		end
	end

end

function RechargeLegendRankCell:onClickSearchBtn(pSender, event)
	if self.m_info.showSearch and self.m_info.searchCallback then
		self.m_info.searchCallback(tonumber(self.m_info.rank))
	end
end

function RechargeLegendRankCell:onClickPicBtn(pSender, event)
	if self.m_info.name then
		local callback = function (data)	
			local dicAllianceTable = data
			local dicAlliance = luaToDict(dicAllianceTable)
			local alliance = AllianceInfo:call("create")
			alliance:call("updateAllianceInfo", dicAlliance)
			if (alliance:getProperty("name") == self.m_info.name) then
				local dict = CCDictionary:create()
				dict:setObject(CCString:create("CheckAllianceInfoView"), "name")
				dict:setObject(alliance, "AllianceInfo")
				LuaController:call("openPopViewInLua", dict)
			end
		end
		local cmd = Drequire("game.RechargeLegend.AllianceRechargeGetAllianceInfoCmd").new(self.m_info.sid, self.m_info.aid, callback)
		cmd:send()
	end
end

function RechargeLegendRankCell:onRewardButtonClick(pSender, event)
	if self.m_info.callback and self.m_info.rank then
		self.m_info.callback(tonumber(self.m_info.rank))
	end
end

function RechargeLegendRankCell:onMoreButtonClick(pSender, event)
	if self.m_info.getMoreRank then
		self.m_info.getMoreRank()
	end
end

return RechargeLegendRankCell