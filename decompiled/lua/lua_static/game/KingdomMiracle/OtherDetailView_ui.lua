----------------------------
-- Author: Elex
-- Date: 2019-01-16 Wednesday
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
local OtherDetailView_ui = class("OtherDetailView_ui")

--#ui propertys


--#function
function OtherDetailView_ui:create(owner, viewType, paramTable)
	local ret = OtherDetailView_ui.new()
	CustomUtility:LoadUi("OtherDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OtherDetailView_ui:initLang()
end

function OtherDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OtherDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OtherDetailView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return OtherDetailView_ui

