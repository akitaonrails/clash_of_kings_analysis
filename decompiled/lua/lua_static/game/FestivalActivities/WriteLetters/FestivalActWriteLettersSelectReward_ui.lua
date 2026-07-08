----------------------------
-- Author: Elex
-- Date: 2019-11-29 Friday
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
local FestivalActWriteLettersSelectReward_ui = class("FestivalActWriteLettersSelectReward_ui")

--#ui propertys


--#function
function FestivalActWriteLettersSelectReward_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWriteLettersSelectReward_ui.new()
	CustomUtility:LoadUi("FestivalActWriteLettersSelectReward.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActWriteLettersSelectReward_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "681383")
	ButtonSmoker:setText(self.m_sendBtn, "190015")
end

function FestivalActWriteLettersSelectReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWriteLettersSelectReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWriteLettersSelectReward_ui:onClickSave(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSave", pSender, event)
end

function FestivalActWriteLettersSelectReward_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.WriteLetters.FestivalActWriteLettersSelectRewardCell", 1, 10, "FestivalActWriteLettersSelectRewardCell")
end

function FestivalActWriteLettersSelectReward_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActWriteLettersSelectReward_ui

