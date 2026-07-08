----------------------------
-- Author: Elex
-- Date: 2019-10-28 Monday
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
local NationalWarExploreTaskCell_ui = class("NationalWarExploreTaskCell_ui")

--#ui propertys


--#function
function NationalWarExploreTaskCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarExploreTaskCell_ui.new()
	CustomUtility:LoadUi("NationalWarExploreTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarExploreTaskCell_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel2, "160022")
	LabelSmoker:setText(self.m_titleLabel4, "164236")
end

function NationalWarExploreTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarExploreTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarExploreTaskCell_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function NationalWarExploreTaskCell_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

return NationalWarExploreTaskCell_ui

