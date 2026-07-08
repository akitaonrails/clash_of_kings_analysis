----------------------------
-- Author: Elex
-- Date: 2020-06-01 Monday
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
local SearchTeamView_ui = class("SearchTeamView_ui")

--#ui propertys


--#function
function SearchTeamView_ui:create(owner, viewType, paramTable)
	local ret = SearchTeamView_ui.new()
	CustomUtility:LoadUi("WorldCraftSearchTeamView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SearchTeamView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "45000324")
	ButtonSmoker:setText(self.m_searchBtn, "113232")
end

function SearchTeamView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SearchTeamView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SearchTeamView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

return SearchTeamView_ui

