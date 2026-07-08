----------------------------
-- Author: Elex
-- Date: 2019-11-18 Monday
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
local PermitDisapprovalViewForEU_ui = class("PermitDisapprovalViewForEU_ui")

--#ui propertys


--#function
function PermitDisapprovalViewForEU_ui:create(owner, viewType, paramTable)
	local ret = PermitDisapprovalViewForEU_ui.new()
	CustomUtility:LoadUi("PermitDisapprovalViewForEU.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PermitDisapprovalViewForEU_ui:initLang()
end

function PermitDisapprovalViewForEU_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PermitDisapprovalViewForEU_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PermitDisapprovalViewForEU_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function PermitDisapprovalViewForEU_ui:onClickAck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAck", pSender, event)
end

function PermitDisapprovalViewForEU_ui:onClickCan(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCan", pSender, event)
end

return PermitDisapprovalViewForEU_ui

