----------------------------
-- Author: Elex
-- Date: 2017-08-21 Monday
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
local ProtectionSpyView_ui = class("ProtectionSpyView_ui")

--#ui propertys


--#function
function ProtectionSpyView_ui:create(owner, viewType)
	local ret = ProtectionSpyView_ui.new()
	CustomUtility:LoadUi("ProtectionSpyView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ProtectionSpyView_ui:initLang()
end

function ProtectionSpyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ProtectionSpyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ProtectionSpyView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return ProtectionSpyView_ui

