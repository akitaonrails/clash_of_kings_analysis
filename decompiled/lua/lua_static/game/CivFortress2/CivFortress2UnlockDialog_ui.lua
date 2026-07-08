----------------------------
-- Author: Elex
-- Date: 2018-11-21 Wednesday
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
local CivFortress2UnlockDialog_ui = class("CivFortress2UnlockDialog_ui")

--#ui propertys


--#function
function CivFortress2UnlockDialog_ui:create(owner, viewType, paramTable)
	local ret = CivFortress2UnlockDialog_ui.new()
	CustomUtility:LoadUi("CivFortress2UnlockDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivFortress2UnlockDialog_ui:initLang()
end

function CivFortress2UnlockDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortress2UnlockDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivFortress2UnlockDialog_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function CivFortress2UnlockDialog_ui:onClickBtnUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUnlock", pSender, event)
end

return CivFortress2UnlockDialog_ui

