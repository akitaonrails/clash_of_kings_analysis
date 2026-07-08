----------------------------
-- Author: Elex
-- Date: 2021-02-01 Monday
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
local FTNewMergeView_ui = class("FTNewMergeView_ui")

--#ui propertys


--#function
function FTNewMergeView_ui:create(owner, viewType, paramTable)
	local ret = FTNewMergeView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewMergeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewMergeView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "119028")
	LabelSmoker:setText(self.m_pLabelTTF8, "9711880")
end

function FTNewMergeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewMergeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewMergeView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function FTNewMergeView_ui:onClickFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter", pSender, event)
end

return FTNewMergeView_ui

