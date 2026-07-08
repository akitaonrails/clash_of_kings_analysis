--[[ 
    军团降临限时活动-排行页单元格
	2019.1.11	Awen
 ]]
 local TrainingTroopsRankCell = class("TrainingTroopsRankCell",
	function() 
		return cc.Layer:create()
	end
)
local TrainingTroopsCtl = require('game.Training.troops.TrainingTroopsController').getInstance()

function TrainingTroopsRankCell:create(idx)
	local view = TrainingTroopsRankCell.new()
	Drequire("game.Training.troops.TrainingTroopsRankCell_ui"):create(view, 0)
	return view
end

function TrainingTroopsRankCell:refreshCell(info, idx)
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
		self.ui.m_numLabel:setString(TrainingTroopsCtl:getFormatNum(info.val))

		-- 玩家是否隐藏名字
		if info.hideKing == "1" then
			self.ui.m_pNameLabel:setString(getLang("140473")) -- 140473=领主ID已隐藏
		else
			local str = info.name
			if info.allianceShortName and info.allianceShortName ~= "" then
				str = "(" .. info.allianceShortName .. ") " .. str
			end
			self.ui.m_pNameLabel:setString(str)
		end

		local str = nil

		if info.hideKing == "1" then

		else
			str = getLang("138027") .. ": " -- 138027=王国
			if info.serverId and info.serverId ~= "" then
				str = str .. info.serverId
			end

			local allianceName = ""
			if info.allianceName and info.allianceName ~= "" then
				allianceName = info.allianceName
			elseif info.allianceShortName and info.allianceShortName ~= "" then
				allianceName = info.allianceShortName
			end
			if allianceName ~= "" then
				str = str .. "\n" .. getLang("102161") .. ": " .. allianceName -- 102161=联盟
			end
		end

		if str then
			self.ui.m_sNumLabel:setString(str)
		end

		self.ui.m_headNode:removeAllChildren()

		local pic = info.pic
		if not pic or pic == "0" then
			pic = "g044.png"
		else
			pic = pic .. ".png"
		end

		local head = CCLoadSprite:call("createSprite", pic)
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

function TrainingTroopsRankCell:onClickSearchBtn(pSender, event)
	if self.m_info.showSearch and self.m_info.searchCallback then
		self.m_info.searchCallback(tonumber(self.m_info.rank))
	end
end

function TrainingTroopsRankCell:onClickPicBtn(pSender, event)
	if self.m_info.uid then
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("GeneralsPopupView"), "name")
		dict:setObject(CCString:create(self.m_info.uid), "uid")
		LuaController:call("openPopViewInLua", dict)
	end
end

function TrainingTroopsRankCell:onRewardButtonClick(pSender, event)
	if self.m_info.callback and self.m_info.rank then
		self.m_info.callback(tonumber(self.m_info.rank))
	end
end

function TrainingTroopsRankCell:onMoreButtonClick(pSender, event)
	if self.m_info.getMoreRank then
		self.m_info.getMoreRank()
	end
end

return TrainingTroopsRankCell