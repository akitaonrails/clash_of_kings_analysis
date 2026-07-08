----------------------------
-- Author: Elex
-- Date: 2017-12-09 Saturday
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
local CivFortressUpgradeView_ui = class("CivFortressUpgradeView_ui")

--#ui propertys


--#function
function CivFortressUpgradeView_ui:create(owner, viewType)
	local ret = CivFortressUpgradeView_ui.new()
	CustomUtility:LoadUi("CivFortressUpgradeView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivFortressUpgradeView_ui:initLang()
end

function CivFortressUpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortressUpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivFortressUpgradeView_ui:onLvUpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLvUpButtonClick", pSender, event)
end

return CivFortressUpgradeView_ui

