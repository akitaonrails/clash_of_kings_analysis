----------------------------
-- Author: Elex
-- Date: 2018-06-07 Thursday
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
local FlopCardShowView_ui = class("FlopCardShowView_ui")

--#ui propertys


--#function
function FlopCardShowView_ui:create(owner, viewType, paramTable)
	local ret = FlopCardShowView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("FlopCardShowView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlopCardShowView_ui:initLang()
end

function FlopCardShowView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlopCardShowView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlopCardShowView_ui:onShareBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShareBtnClick", pSender, event)
end

return FlopCardShowView_ui

