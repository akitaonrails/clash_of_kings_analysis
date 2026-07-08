----------------------------
-- Author: Elex
-- Date: 2024-07-10 Wednesday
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
local SBFCampDetail_ui = class("SBFCampDetail_ui")

--#ui propertys


--#function
function SBFCampDetail_ui:create(owner, viewType, paramTable)
	local ret = SBFCampDetail_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFCampTaskDetail.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampDetail_ui:initLang()
end

function SBFCampDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampDetail_ui:onGetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetClick", pSender, event)
end

return SBFCampDetail_ui

