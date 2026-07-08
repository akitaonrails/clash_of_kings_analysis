----------------------------
-- Author: Elex
-- Date: 2019-07-15 Monday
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
local NationalWarFightOccupyReward_ui = class("NationalWarFightOccupyReward_ui")

--#ui propertys


--#function
function NationalWarFightOccupyReward_ui:create(owner, viewType, paramTable)
	local ret = NationalWarFightOccupyReward_ui.new()
	CustomUtility:LoadUi("NationalWarFightOccupyReward.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NationalWarFightOccupyReward_ui:initLang()
end

function NationalWarFightOccupyReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarFightOccupyReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarFightOccupyReward_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NationalWarFightOccupyReward_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.crossThrone.CrossServerRewardCell", 1, 5, "CrossServerRewardCell")
	TableViewSmoker:createView(self, "m_buffTable", "game.NationalWar.NationalWarBuffCell", 0, 4, "NationalWarBuffCell")
end

function NationalWarFightOccupyReward_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NationalWarFightOccupyReward_ui

