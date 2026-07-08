----------------------------
-- Author: Elex
-- Date: 2018-02-22 Thursday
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
local KingReturnCopyKeyView_ui = class("KingReturnCopyKeyView_ui")

--#ui propertys


--#function
function KingReturnCopyKeyView_ui:create(owner, viewType)
	local ret = KingReturnCopyKeyView_ui.new()
	CustomUtility:LoadUi("KingReturnCopyKeyView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnCopyKeyView_ui:initLang()
end

function KingReturnCopyKeyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnCopyKeyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnCopyKeyView_ui:onCopyBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCopyBtnClick", pSender, event)
end

function KingReturnCopyKeyView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return KingReturnCopyKeyView_ui

