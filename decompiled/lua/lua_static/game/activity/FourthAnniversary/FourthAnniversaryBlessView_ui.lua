----------------------------
-- Author: Elex
-- Date: 2018-09-03 Monday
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
local FourthAnniversaryBlessView_ui = class("FourthAnniversaryBlessView_ui")

--#ui propertys


--#function
function FourthAnniversaryBlessView_ui:create(owner, viewType, paramTable)
	local ret = FourthAnniversaryBlessView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FourthAnniversaryBlessView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FourthAnniversaryBlessView_ui:initLang()
end

function FourthAnniversaryBlessView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FourthAnniversaryBlessView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FourthAnniversaryBlessView_ui:onBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClick", pSender, event)
end

return FourthAnniversaryBlessView_ui

