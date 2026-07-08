----------------------------
-- Author: Elex
-- Date: 2019-10-10 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local NationalWarFightOccupyRewardNew_ui = class("NationalWarFightOccupyRewardNew_ui")

--#ui propertys


--#function
function NationalWarFightOccupyRewardNew_ui:create(owner, viewType, paramTable)
	local ret = NationalWarFightOccupyRewardNew_ui.new()
	CustomUtility:LoadUi("NationalWarFightOccupyRewardNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NationalWarFightOccupyRewardNew_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel1, "9200943")
	LabelSmoker:setText(self.m_titleLabel2, "9200944")
	ButtonSmoker:setText(self.m_btnGetReward, "107516")
end

function NationalWarFightOccupyRewardNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarFightOccupyRewardNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarFightOccupyRewardNew_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

function NationalWarFightOccupyRewardNew_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function NationalWarFightOccupyRewardNew_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NationalWarFightOccupyRewardNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.crossThrone.CrossServerRewardCell", 1, 5, "CrossServerRewardCell")
	TableViewSmoker:createView(self, "m_buffTable", "game.NationalWar.NationalWarBuffCellNew", 1, 4, "NationalWarBuffCellNew")
end

function NationalWarFightOccupyRewardNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NationalWarFightOccupyRewardNew_ui

