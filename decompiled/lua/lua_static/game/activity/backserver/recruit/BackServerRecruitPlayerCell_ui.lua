----------------------------
-- Author: Elex
-- Date: 2023-05-26 Friday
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
local BackServerRecruitPlayerCell_ui = class("BackServerRecruitPlayerCell_ui")

--#ui propertys


--#function
function BackServerRecruitPlayerCell_ui:create(owner, viewType, paramTable)
	local ret = BackServerRecruitPlayerCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BackServerRecruitPlayerCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BackServerRecruitPlayerCell_ui:initLang()
end

function BackServerRecruitPlayerCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerRecruitPlayerCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerRecruitPlayerCell_ui:onRewardOpenClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardOpenClick", pSender, event)
end

function BackServerRecruitPlayerCell_ui:onDeleteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDeleteClick", pSender, event)
end

return BackServerRecruitPlayerCell_ui

